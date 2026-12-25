import UIKit
import SQLite3
struct BItm {
    let url: URL
    let dir: Bool
    let size: Int64
    let date: Date
    var name: String { url.lastPathComponent }
}
enum BKnd { case txt, plst, json, img, sql, bin, dir }
enum BPrv {
    case text(String)
    case img(UIImage)
}
final class FBrws {
    static let sh = FBrws()
    private let fm = FileManager.default
    func rts() -> [(String, String, URL)] {
        let h = NSHomeDirectory()
        func u(_ p: String) -> URL { URL(fileURLWithPath: p) }
        let doc = fm.urls(for: .documentDirectory, in: .userDomainMask).first?.path ?? h + "/Documents"
        let lib = fm.urls(for: .libraryDirectory, in: .userDomainMask).first?.path ?? h + "/Library"
        return [
            ("Bundle", "app.badge", u(Bundle.main.bundlePath)),
            ("Documents", "doc", u(doc)),
            ("Library", "books.vertical", u(lib)),
            ("tmp", "clock", u(NSTemporaryDirectory())),
            ("Container", "shippingbox", u(h)),
            ("Root /", "externaldrive", u("/"))
        ].map { ($0.0, $0.1, $0.2) }
    }
    func list(_ d: URL) -> [BItm] {
        let ks: [URLResourceKey] = [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey]
        let us = (try? fm.contentsOfDirectory(at: d, includingPropertiesForKeys: ks, options: [])) ?? []
        return us.map(item).sorted { $0.dir != $1.dir ? $0.dir : $0.name.lowercased() < $1.name.lowercased() }
    }
    func item(_ u: URL) -> BItm {
        let v = try? u.resourceValues(forKeys: [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey])
        return BItm(url: u, dir: v?.isDirectory ?? false, size: Int64(v?.fileSize ?? 0), date: v?.contentModificationDate ?? .distantPast)
    }
    func find(_ d: URL, _ q: String, cap: Int = 500) -> [BItm] {
        var o = [BItm]()
        let ql = q.lowercased()
        guard let e = fm.enumerator(at: d, includingPropertiesForKeys: [.isDirectoryKey, .fileSizeKey, .contentModificationDateKey], options: []) else { return o }
        var seen = 0
        for case let u as URL in e {
            seen += 1
            if seen > 60000 || o.count >= cap { break }
            if u.lastPathComponent.lowercased().contains(ql) { o.append(item(u)) }
        }
        return o
    }
    func kind(_ u: URL, _ dir: Bool = false) -> BKnd {
        if dir { return .dir }
        switch u.pathExtension.lowercased() {
        case "txt", "md", "log", "xml", "html", "htm", "css", "js", "strings", "csv", "h", "m", "swift", "c", "cpp", "yaml", "yml", "ini", "conf", "sh", "entitlements", "xcconfig", "tbd", "modulemap", "pem", "cer": return .txt
        case "plist": return .plst
        case "json": return .json
        case "png", "jpg", "jpeg", "gif", "heic", "webp", "bmp", "tiff", "ico": return .img
        case "sqlite", "sqlite3", "db", "sqlitedb", "store": return .sql
        default:
            guard let h = try? FileHandle(forReadingFrom: u) else { return .bin }
            defer { try? h.close() }
            let d = h.readData(ofLength: 512)
            if d.starts(with: Data("SQLite format 3".utf8)) { return .sql }
            if d.starts(with: Data("bplist".utf8)) { return .plst }
            if !d.isEmpty && !d.contains(0) && String(data: d, encoding: .utf8) != nil { return .txt }
            return .bin
        }
    }
    func sym(_ i: BItm) -> String {
        switch kind(i.url, i.dir) {
        case .dir: return "folder.fill"
        case .txt: return "doc.text"
        case .plst: return "list.bullet.rectangle"
        case .json: return "curlybraces"
        case .img: return "photo"
        case .sql: return "cylinder"
        case .bin: return "doc"
        }
    }
    func edt(_ u: URL) -> Bool {
        let k = kind(u)
        return k == .txt || k == .plst || k == .json
    }
    func head(_ u: URL, _ n: Int) -> Data {
        guard let h = try? FileHandle(forReadingFrom: u) else { return Data() }
        defer { try? h.close() }
        return h.readData(ofLength: n)
    }
    func prev(_ u: URL, edit: Bool = false) -> BPrv {
        switch kind(u) {
        case .img:
            if let i = UIImage(contentsOfFile: u.path) { return .img(i) }
            return .text("Unable to decode image.")
        case .plst:
            guard let d = try? Data(contentsOf: u), let o = try? PropertyListSerialization.propertyList(from: d, options: [], format: nil) else { return .text("Unable to parse plist.") }
            if edit, let x = try? PropertyListSerialization.data(fromPropertyList: o, format: .xml, options: 0) { return .text(String(decoding: x, as: UTF8.self)) }
            return .text(pp(o))
        case .json:
            guard let d = try? Data(contentsOf: u) else { return .text("Unable to read file.") }
            if let o = try? JSONSerialization.jsonObject(with: d, options: [.fragmentsAllowed]),
               let p = try? JSONSerialization.data(withJSONObject: o, options: [.prettyPrinted, .withoutEscapingSlashes, .fragmentsAllowed]) {
                return .text(String(decoding: p, as: UTF8.self))
            }
            return .text(String(decoding: d, as: UTF8.self))
        case .sql: return .text(sql(u))
        case .txt:
            let lim = 400_000
            let d = head(u, lim)
            var s = String(decoding: d, as: UTF8.self)
            let tot = (try? fm.attributesOfItem(atPath: u.path)[.size] as? Int64) ?? 0
            if Int64(d.count) < tot && !edit { s += "\n\n... truncated (\(tot) bytes total)" }
            return .text(s)
        case .bin: return .text(hex(head(u, 1024)))
        case .dir: return .text("")
        }
    }
    func pp(_ o: Any, _ d: Int = 0) -> String {
        let pad = String(repeating: "  ", count: d)
        if let a = o as? [Any] { return a.enumerated().map { "\(pad)[\($0.offset)] " + ($0.element is [Any] || $0.element is [String: Any] ? "\n" : "") + pp($0.element, d + 1) }.joined(separator: "\n") }
        if let m = o as? [String: Any] { return m.keys.sorted().map { k in "\(pad)\(k): " + (m[k] is [Any] || m[k] is [String: Any] ? "\n" : "") + pp(m[k]!, d + 1) }.joined(separator: "\n") }
        if let x = o as? Data { return "<\(x.count) bytes>" }
        return "\(o)"
    }
    func hex(_ d: Data) -> String {
        var s = ""
        let b = [UInt8](d)
        for i in stride(from: 0, to: b.count, by: 16) {
            let ch = b[i..<min(i + 16, b.count)]
            let h = ch.map { String(format: "%02x", $0) }.joined(separator: " ")
            let a = String(ch.map { $0 >= 32 && $0 < 127 ? Character(UnicodeScalar($0)) : "." })
            s += String(format: "%06x  ", i) + h.padding(toLength: 47, withPad: " ", startingAt: 0) + "  " + a + "\n"
        }
        return s.isEmpty ? "Empty file." : s
    }
    func sql(_ u: URL) -> String {
        var db: OpaquePointer?
        guard sqlite3_open_v2(u.path, &db, SQLITE_OPEN_READONLY, nil) == SQLITE_OK else { sqlite3_close(db); return "Unable to open database." }
        defer { sqlite3_close(db) }
        func q(_ s: String, _ f: (OpaquePointer) -> Void) {
            var st: OpaquePointer?
            if sqlite3_prepare_v2(db, s, -1, &st, nil) == SQLITE_OK, let st = st {
                while sqlite3_step(st) == SQLITE_ROW { f(st) }
            }
            sqlite3_finalize(st)
        }
        var t = [String]()
        q("SELECT name, type FROM sqlite_master WHERE type IN ('table','view') ORDER BY name") { st in
            t.append(String(cString: sqlite3_column_text(st, 0)))
        }
        var o = "SQLite: \(t.count) tables\n\n"
        for n in t {
            var c = -1
            q("SELECT COUNT(*) FROM \"\(n.replacingOccurrences(of: "\"", with: "\"\""))\"") { c = Int(sqlite3_column_int64($0, 0)) }
            var cols = [String]()
            q("PRAGMA table_info(\"\(n.replacingOccurrences(of: "\"", with: "\"\""))\")") { cols.append(String(cString: sqlite3_column_text($0, 1))) }
            o += "\(n)  rows: \(c < 0 ? "?" : "\(c)")\n  " + cols.joined(separator: ", ") + "\n\n"
        }
        return o
    }
    func info(_ u: URL) -> String {
        let a = (try? fm.attributesOfItem(atPath: u.path)) ?? [:]
        let sz = (a[.size] as? Int64) ?? 0
        let f = DateFormatter(); f.dateStyle = .medium; f.timeStyle = .medium
        let p = (a[.posixPermissions] as? Int).map { String($0, radix: 8) } ?? "?"
        return "Path: \(u.path)\nSize: \(ByteCountFormatter.string(fromByteCount: sz, countStyle: .file)) (\(sz) bytes)\nCreated: \((a[.creationDate] as? Date).map(f.string) ?? "?")\nModified: \((a[.modificationDate] as? Date).map(f.string) ?? "?")\nPermissions: \(p)\nOwner: \((a[.ownerAccountName] as? String) ?? "?")\nType: \((a[.type] as? FileAttributeType)?.rawValue ?? "?")\nWritable: \(fm.isWritableFile(atPath: u.path))"
    }
    @discardableResult
    func wrt(_ u: URL, _ s: String) -> Bool {
        if kind(u) == .plst {
            guard let d = s.data(using: .utf8), let o = try? PropertyListSerialization.propertyList(from: d, options: [], format: nil),
                  let x = try? PropertyListSerialization.data(fromPropertyList: o, format: .xml, options: 0) else { return false }
            return (try? x.write(to: u, options: .atomic)) != nil
        }
        if kind(u) == .json, let d = s.data(using: .utf8), (try? JSONSerialization.jsonObject(with: d, options: [.fragmentsAllowed])) == nil { return false }
        return (try? s.write(to: u, atomically: true, encoding: .utf8)) != nil
    }
    func del(_ u: URL) -> Bool { (try? fm.removeItem(at: u)) != nil }
    func mk(_ d: URL, _ n: String, dir: Bool) -> Bool {
        let u = d.appendingPathComponent(n)
        if dir { return (try? fm.createDirectory(at: u, withIntermediateDirectories: true)) != nil }
        return fm.createFile(atPath: u.path, contents: Data())
    }
    func imp(_ s: URL, _ d: URL) -> Bool {
        let t = d.appendingPathComponent(s.lastPathComponent)
        try? fm.removeItem(at: t)
        return (try? fm.copyItem(at: s, to: t)) != nil
    }
    func mv(_ s: URL, _ n: String) -> Bool {
        (try? fm.moveItem(at: s, to: s.deletingLastPathComponent().appendingPathComponent(n))) != nil
    }
}
