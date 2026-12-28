import UIKit
struct DFil {
    let url: URL
    let size: Int64
    let date: Date
}
final class FlMg {
    static let sh = FlMg()
    var dir: URL {
        let docs = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let dir = docs.appendingPathComponent("HexiarDumps", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        return dir
    }
    @discardableResult
    func save(pfx: String, cont: String, ext: String) -> URL? {
        let url = dir.appendingPathComponent("\(pfx)_\(Ut.stp()).\(ext)")
        do {
            try cont.write(to: url, atomically: true, encoding: .utf8)
            return url
        } catch {
            return nil
        }
    }
    func list() -> [DFil] {
        let keys: [URLResourceKey] = [.fileSizeKey, .contentModificationDateKey]
        let urls = (try? FileManager.default.contentsOfDirectory(at: dir, includingPropertiesForKeys: keys)) ?? []
        return urls.compactMap { u in
            let v = try? u.resourceValues(forKeys: Set(keys))
            return DFil(url: u, size: Int64(v?.fileSize ?? 0), date: v?.contentModificationDate ?? .distantPast)
        }.sorted { $0.date > $1.date }
    }
    func all(_ l: [URL], _ done: @escaping (URL?) -> Void) {
        Xp.beg("Exporting \(l.count) files")
        DispatchQueue.global(qos: .userInitiated).async {
            let z = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("hexiar_all_\(Ut.stp()).zip")
            for u in (try? FileManager.default.contentsOfDirectory(at: z.deletingLastPathComponent(), includingPropertiesForKeys: nil)) ?? [] where u.lastPathComponent.hasPrefix("hexiar_all_") { try? FileManager.default.removeItem(at: u) }
            let ok = Zp.mk(l.map { ($0.lastPathComponent, $0) }, to: z) { Xp.set($0) }
            Xp.end(ok ? "\(l.count) files exported" : "Export failed", ok)
            DispatchQueue.main.async { done(ok ? z : nil) }
        }
    }
    func dlt(_ url: URL) { try? FileManager.default.removeItem(at: url) }
    func prev(_ url: URL, mx: Int = 200_000) -> String {
        if url.pathExtension == "zip" {
            let l = Zp.ls(url)
            return "Zip archive with \(l.count) files. Share it to open the files.\n\n" + l.map { "\($0.0)  \(ByteCountFormatter.string(fromByteCount: Int64($0.1), countStyle: .file))" }.joined(separator: "\n")
        }
        guard let h = try? FileHandle(forReadingFrom: url) else { return "Unable to open file." }
        defer { try? h.close() }
        let data = h.readData(ofLength: mx * 2)
        var s = String(decoding: data, as: UTF8.self)
        if s.count > mx { s = String(s.prefix(mx)) }
        let tot = (try? FileManager.default.attributesOfItem(atPath: url.path)[.size] as? Int64) ?? 0
        if Int64(data.count) < tot { s += "\n\n... preview truncated (\(tot) bytes total). Use Share to export the full file." }
        return s
    }
    func shre(_ url: URL, from src: UIView? = nil) {
        DispatchQueue.main.async {
            let vc = UIActivityViewController(activityItems: [url], applicationActivities: nil)
            OvMg.sh.prst(vc, sourceView: src)
        }
    }
}
