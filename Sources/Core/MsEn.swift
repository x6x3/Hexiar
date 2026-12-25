import Foundation
import MachO
enum SrTp: Int, CaseIterable {
    case aut = 0, f32, f64, i8, i16, i32, i64, dbl, str, byt
    var nam: String {
        switch self {
        case .aut: return "Auto"
        case .f32: return "Float 32"
        case .f64: return "Float 64"
        case .i8: return "Int 8"
        case .i16: return "Int 16"
        case .i32: return "Int 32"
        case .i64: return "Int 64"
        case .dbl: return "Double"
        case .str: return "UTF-8 String"
        case .byt: return "Byte Pattern"
        }
    }
    var sht: String {
        switch self {
        case .aut: return "auto"
        case .f32: return "f32"
        case .f64: return "f64"
        case .i8: return "i8"
        case .i16: return "i16"
        case .i32: return "i32"
        case .i64: return "i64"
        case .dbl: return "dbl"
        case .str: return "str"
        case .byt: return "byt"
        }
    }
    var eff: SrTp { self == .dbl ? .f64 : self }
    var num: Bool { self != .str && self != .byt }
}
enum SrMd { case ext, nby }
struct SrRes {
    var adr: UInt64
    var typ: SrTp
    var val: String
}
extension Notification.Name {
    static let frz = Notification.Name("Hexiar.frzCh")
}
private struct Fz {
    let typ: SrTp
    let dat: [UInt8]
    let exp: Date
    var bad = 0
}
final class MsEn {
    static let sh = MsEn()
    static let ttl: TimeInterval = 300
    static let mxf = 256
    private let fl = NSLock()
    private var fz = [UInt64: Fz]()
    private var tm: DispatchSourceTimer?
    private let fq = DispatchQueue(label: "hx.frz", qos: .userInitiated)
    private let el = NSLock()
    private var er = ""
    var err: String {
        get { el.lock(); defer { el.unlock() }; return er }
        set { el.lock(); er = newValue; el.unlock() }
    }
    var cnt: UInt64 { mse_cnt() }
    var busy: Bool { mse_bsy() != 0 }
    var trc: Int { Int(mse_trc()) }
    var has: Bool { mse_sty() >= 0 && mse_cnt() > 0 }
    var fzc: Int { fl.lock(); defer { fl.unlock() }; return fz.count }
    private func msg() -> String { String(cString: mse_err()) }
    func prg() -> (Double, Int, Int, UInt64) {
        var a: UInt32 = 0, b: UInt32 = 0, f: UInt64 = 0
        let p = mse_prg(&a, &b, &f)
        return (p.isFinite ? min(max(p, 0), 1) : 0, Int(a), Int(b), f)
    }
    func stp() { mse_stp() }
    func clr() { mse_clr() }
    @discardableResult
    func scn(val: String, typ: SrTp, mod: SrMd) -> [SrRes] {
        let r = val.withCString { mse_scn($0, Int32(typ.rawValue), mod == .nby ? 1 : 0) }
        err = r == 0 ? "" : msg()
        return r == 0 ? pag(0, 100) : []
    }
    @discardableResult
    func ref(val: String, mod: SrMd = .ext) -> [SrRes] {
        let r = val.withCString { mse_ref($0, mod == .nby ? 1 : 0) }
        err = r == 0 ? "" : msg()
        return pag(0, 100)
    }
    func wal(_ val: String) -> UInt64 {
        let n = val.withCString { mse_wal($0) }
        if n == 0 { err = msg() }
        return n
    }
    func pag(_ from: Int, _ n: Int) -> [SrRes] {
        guard n > 0, from >= 0 else { return [] }
        var a = [UInt64](repeating: 0, count: n)
        var t = [UInt8](repeating: 0, count: n)
        let k = Int(mse_pag(UInt64(from), Int32(n), &a, &t))
        var o = [SrRes]()
        o.reserveCapacity(k)
        for i in 0..<k {
            let ty = SrTp(rawValue: Int(t[i])) ?? .i32
            o.append(SrRes(adr: a[i], typ: ty, val: rd(a[i], ty)))
        }
        return o
    }
    func len(_ ty: SrTp) -> Int {
        if ty == .str || ty == .byt { return max(1, min(Int(mse_len()), 64)) }
        return Int(mse_sz(Int32(ty.eff.rawValue)))
    }
    func raw(_ adr: UInt64, _ ty: SrTp, _ ln: Int? = nil) -> [UInt8]? {
        let n = ln ?? len(ty)
        guard n > 0, n <= 256 else { return nil }
        var b = [UInt8](repeating: 0, count: n)
        return mse_rd(adr, &b, Int32(n)) != 0 ? b : nil
    }
    func rd(_ adr: UInt64, _ ty: SrTp, _ ln: Int? = nil) -> String {
        guard let b = raw(adr, ty, ln) else { return "?" }
        return MsEn.fmt(b, ty)
    }
    static func fmt(_ b: [UInt8], _ ty: SrTp) -> String {
        func ld<T>(_ t: T.Type) -> T? {
            guard b.count >= MemoryLayout<T>.size else { return nil }
            return b.withUnsafeBytes { $0.loadUnaligned(as: T.self) }
        }
        switch ty.eff {
        case .f32:
            guard let v = ld(Float.self) else { return "?" }
            return v.isFinite ? "\(v)" : (v.isNaN ? "nan" : (v < 0 ? "-inf" : "inf"))
        case .f64:
            guard let v = ld(Double.self) else { return "?" }
            return v.isFinite ? "\(v)" : (v.isNaN ? "nan" : (v < 0 ? "-inf" : "inf"))
        case .i8: return ld(Int8.self).map { String($0) } ?? "?"
        case .i16: return ld(Int16.self).map { String($0) } ?? "?"
        case .i32: return ld(Int32.self).map { String($0) } ?? "?"
        case .i64: return ld(Int64.self).map { String($0) } ?? "?"
        case .str:
            let s = b.map { $0 >= 32 && $0 < 127 ? Character(UnicodeScalar($0)) : "." }
            return String(s)
        default:
            return b.map { String(format: "%02X", $0) }.joined(separator: " ")
        }
    }
    func enc(_ val: String, _ ty: SrTp) -> [UInt8]? {
        var o = [UInt8](repeating: 0, count: 256)
        let n = val.withCString { mse_enc(Int32(ty.eff.rawValue), $0, &o, 256) }
        if n <= 0 { err = msg(); return nil }
        return Array(o.prefix(Int(n)))
    }
    @discardableResult
    func wr(addr: UInt64, val: String, typ: SrTp) -> Bool {
        guard let b = enc(val, typ) else { return false }
        let ok = mse_wr(addr, b, Int32(b.count)) != 0
        if !ok { err = "Write failed" }
        return ok
    }
    @discardableResult
    func frz(addr: UInt64, val: String, typ: SrTp) -> Bool {
        guard let b = enc(val, typ) else { return false }
        fl.lock()
        if fz.count >= MsEn.mxf && fz[addr] == nil { fl.unlock(); err = "Freeze limit \(MsEn.mxf) reached"; return false }
        fz[addr] = Fz(typ: typ, dat: b, exp: Date().addingTimeInterval(MsEn.ttl))
        fl.unlock()
        _ = mse_wr(addr, b, Int32(b.count))
        tmr()
        NotificationCenter.default.post(name: .frz, object: nil)
        return true
    }
    func frzCur(addr: UInt64, typ: SrTp, ln: Int? = nil) -> Bool {
        guard let b = raw(addr, typ, ln) else { err = "Unreadable"; return false }
        fl.lock()
        if fz.count >= MsEn.mxf && fz[addr] == nil { fl.unlock(); err = "Freeze limit \(MsEn.mxf) reached"; return false }
        fz[addr] = Fz(typ: typ, dat: b, exp: Date().addingTimeInterval(MsEn.ttl))
        fl.unlock()
        tmr()
        NotificationCenter.default.post(name: .frz, object: nil)
        return true
    }
    func ufrz(addr: UInt64) {
        fl.lock()
        fz.removeValue(forKey: addr)
        let e = fz.isEmpty
        fl.unlock()
        if e { stpT() }
        NotificationCenter.default.post(name: .frz, object: nil)
    }
    func ufrzAll() {
        fl.lock()
        let had = !fz.isEmpty
        fz.removeAll()
        fl.unlock()
        stpT()
        if had { NotificationCenter.default.post(name: .frz, object: nil) }
    }
    func isFz(_ a: UInt64) -> Bool { fl.lock(); defer { fl.unlock() }; return fz[a] != nil }
    func left(_ a: UInt64) -> Int {
        fl.lock(); defer { fl.unlock() }
        guard let e = fz[a] else { return 0 }
        return max(0, Int(e.exp.timeIntervalSinceNow))
    }
    private func stpT() {
        fl.lock()
        let t = tm
        tm = nil
        fl.unlock()
        t?.cancel()
    }
    private func tmr() {
        fl.lock()
        if tm != nil { fl.unlock(); return }
        let t = DispatchSource.makeTimerSource(queue: fq)
        t.schedule(deadline: .now() + .milliseconds(10), repeating: .milliseconds(10), leeway: .milliseconds(2))
        t.setEventHandler { [weak self] in self?.tck() }
        tm = t
        fl.unlock()
        t.resume()
    }
    private func tck() {
        fl.lock()
        let s = fz
        fl.unlock()
        if s.isEmpty { stpT(); return }
        let now = Date()
        var drop = [UInt64]()
        var bad = [UInt64: Int]()
        var cur = [UInt8](repeating: 0, count: 256)
        for (a, e) in s {
            if e.exp < now { drop.append(a); continue }
            let n = e.dat.count
            var same = false
            if mse_rd(a, &cur, Int32(n)) != 0 { same = memcmp(cur, e.dat, n) == 0 }
            if same { continue }
            let ok = e.dat.withUnsafeBytes { mse_wr(a, $0.baseAddress, Int32(n)) != 0 }
            if !ok { bad[a] = e.bad + 1 }
        }
        if drop.isEmpty && bad.isEmpty { return }
        fl.lock()
        for a in drop { fz.removeValue(forKey: a) }
        for (a, c) in bad {
            if c >= 5 { fz.removeValue(forKey: a) } else if var e = fz[a] { e.bad = c; fz[a] = e }
        }
        let empty = fz.isEmpty
        fl.unlock()
        if empty { stpT() }
        NotificationCenter.default.post(name: .frz, object: nil)
    }
    func frzAll(_ rows: [SrRes]) -> Int {
        var n = 0
        for r in rows where frzCur(addr: r.adr, typ: r.typ) { n += 1 }
        return n
    }
    func frzRes(max k: Int) -> Int {
        var n = 0, f = 0
        while f < Int(cnt) && n < k {
            let p = pag(f, 512)
            if p.isEmpty { break }
            for r in p {
                if n >= k { break }
                if frzCur(addr: r.adr, typ: r.typ) { n += 1 } else { return n }
            }
            f += p.count
        }
        return n
    }
    static func loc(_ a: UInt64) -> (String, UInt64)? {
        var i = Dl_info()
        guard a != 0, dladdr(UnsafeRawPointer(bitPattern: UInt(a)), &i) != 0, let b = i.dli_fbase, let n = i.dli_fname else { return nil }
        return (String(cString: n), UInt64(a) - UInt64(UInt(bitPattern: b)))
    }
    static func res(_ img: String, _ off: UInt64) -> UInt64? {
        for i in 0..<_dyld_image_count() {
            guard let n = _dyld_get_image_name(i), String(cString: n) == img, let h = _dyld_get_image_header(i) else { continue }
            return UInt64(UInt(bitPattern: h)) &+ off
        }
        return nil
    }
    static func hex(_ a: UInt64) -> String { "0x" + String(a, radix: 16, uppercase: true) }
}
struct SrBk: Codable {
    var adr: UInt64
    var typ: Int
    var lbl: String
    var img: String?
    var off: UInt64?
    var len: Int?
    var ty: SrTp { SrTp(rawValue: typ) ?? .i32 }
}
final class SrBS {
    static let sh = SrBS()
    private let lk = NSLock()
    private var a = [SrBk]()
    private let key = "Hexiar.searchBookmarks"
    private init() {
        if let d = UserDefaults.standard.data(forKey: key), let l = try? JSONDecoder().decode([SrBk].self, from: d) { a = l }
        a = a.map { b in
            var x = b
            if let i = b.img, let o = b.off, let r = MsEn.res(i, o) { x.adr = r }
            return x
        }
    }
    var all: [SrBk] { lk.lock(); defer { lk.unlock() }; return a }
    private func sv() {
        if let d = try? JSONEncoder().encode(a) { UserDefaults.standard.set(d, forKey: key) }
    }
    func has(_ adr: UInt64) -> Bool { lk.lock(); defer { lk.unlock() }; return a.contains { $0.adr == adr } }
    func add(_ adr: UInt64, _ ty: SrTp, _ lbl: String? = nil) {
        lk.lock()
        defer { lk.unlock() }
        if a.contains(where: { $0.adr == adr }) { return }
        let l = MsEn.loc(adr)
        let nm = lbl ?? "Value \(a.count + 1)"
        let n = (ty == .str || ty == .byt) ? max(1, min(Int(mse_len()), 64)) : nil
        a.append(SrBk(adr: adr, typ: ty.rawValue, lbl: nm, img: l?.0, off: l?.1, len: n))
        if a.count > 500 { a.removeFirst() }
        sv()
    }
    func del(_ adr: UInt64) {
        lk.lock()
        a.removeAll { $0.adr == adr }
        sv()
        lk.unlock()
    }
    func ren(_ adr: UInt64, _ s: String) {
        lk.lock()
        if let i = a.firstIndex(where: { $0.adr == adr }) { a[i].lbl = s; sv() }
        lk.unlock()
    }
    func rem(_ i: Int) {
        lk.lock()
        if i >= 0 && i < a.count { a.remove(at: i); sv() }
        lk.unlock()
    }
    func exp() -> URL? {
        let l = all.map { b -> [String: Any] in
            var d: [String: Any] = ["label": b.lbl, "address": MsEn.hex(b.adr), "type": b.ty.sht]
            if let i = b.img { d["image"] = i }
            if let o = b.off { d["offset"] = MsEn.hex(o) }
            d["value"] = MsEn.sh.rd(b.adr, b.ty, b.len)
            return d
        }
        guard let dt = try? JSONSerialization.data(withJSONObject: ["bookmarks": l], options: [.prettyPrinted, .sortedKeys]),
              let s = String(data: dt, encoding: .utf8) else { return nil }
        return FlMg.sh.save(pfx: "bookmarks", cont: s, ext: "json")
    }
}
