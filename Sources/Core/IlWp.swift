import Foundation
final class IlWp {
    static let sh = IlWp()
    final class It {
        let cn: String
        let fn: String
        let of: Int
        let tt: Int
        var ad: UInt
        var lc: Bool
        var ls: UInt64 = 0
        var ok = false
        var n = 0
        var ch: [[String: Any]] = []
        init(_ c: String, _ f: String, _ o: Int, _ t: Int, _ a: UInt, _ l: Bool) { cn = c; fn = f; of = o; tt = t; ad = a; lc = l }
    }
    private let lk = NSLock()
    private var its: [It] = []
    private var tm: DispatchSourceTimer?
    private let q = DispatchQueue(label: "il.wp", qos: .userInitiated)
    var all: [It] { lk.lock(); defer { lk.unlock() }; return its }
    static func sz(_ t: Int) -> Int {
        switch t {
        case 2, 4, 5: return 1
        case 3, 6, 7: return 2
        case 10, 11, 13: return 8
        default: return 4
        }
    }
    func add(_ cn: String, _ fn: String) -> String {
        guard ixld(), i2dm() != nil, let e = IlCx.sh.ent(cn) else { return "class not found" }
        var of: Int32 = 0, tt: Int32 = 0
        guard ixrf(e.k, fn, &of, &tt) != nil else { return "field not found" }
        guard [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13].contains(Int(tt)) else { return "field is not numeric" }
        let isl = IlLc.sh.cn.hasSuffix(e.nm) && IlLc.sh.adr != 0
        var a: UInt = isl ? IlLc.sh.adr : 0
        if a == 0 {
            a = ixfi(e.k, 1).first.flatMap { ($0 as? NSNumber).map { UInt(truncating: $0) } } ?? 0
        }
        guard a != 0 else { return "no live instance" }
        lk.lock()
        if its.count >= 32 { lk.unlock(); return "limit 32" }
        its.append(It(e.nm, fn, Int(of), Int(tt), a, isl))
        lk.unlock()
        beg()
        return "watching " + e.nm + "." + fn + " @" + Ut.hex(a + UInt(of))
    }
    func reb() {
        lk.lock()
        for i in its where i.lc && IlLc.sh.adr != 0 && i.ad != IlLc.sh.adr { i.ad = IlLc.sh.adr; i.ok = false }
        lk.unlock()
    }
    func clr() {
        lk.lock(); its.removeAll(); lk.unlock()
        tm?.cancel(); tm = nil
    }
    private func beg() {
        lk.lock(); defer { lk.unlock() }
        if tm != nil { return }
        let t = DispatchSource.makeTimerSource(queue: q)
        t.schedule(deadline: .now() + 0.01, repeating: .milliseconds(8), leeway: .milliseconds(2))
        t.setEventHandler { [weak self] in self?.pol() }
        t.resume()
        tm = t
    }
    private func fm(_ i: It, _ r: UInt64) -> String {
        switch i.tt {
        case 12: return String(Float(bitPattern: UInt32(truncatingIfNeeded: r)))
        case 13: return String(Double(bitPattern: r))
        case 2: return r & 255 != 0 ? "1" : "0"
        case 4: return String(Int8(truncatingIfNeeded: r))
        case 5: return String(UInt8(truncatingIfNeeded: r))
        case 6: return String(Int16(truncatingIfNeeded: r))
        case 7, 3: return String(UInt16(truncatingIfNeeded: r))
        case 9: return String(UInt32(truncatingIfNeeded: r))
        case 10: return String(Int64(bitPattern: r))
        case 11: return String(r)
        default: return String(Int32(truncatingIfNeeded: r))
        }
    }
    private func pol() {
        lk.lock(); let a = its; lk.unlock()
        for i in a {
            var r: UInt64 = 0
            let n = IlWp.sz(i.tt)
            guard hrd(UnsafeRawPointer(bitPattern: i.ad + UInt(i.of)), &r, n) else { i.ok = false; continue }
            if !i.ok { i.ls = r; i.ok = true; continue }
            if r == i.ls { continue }
            let t = trn()
            let o = i.ls
            i.ls = r
            i.n += 1
            IlTc.sh.drn()
            var sp = [[String: Any]]()
            for v in IlTc.sh.rec(60).reversed() where v.ns <= t && v.ns + 100_000_000 >= t {
                sp.append(["m": v.c + "." + v.m, "dtMs": Double(t - v.ns) / 1e6, "a": v.a, "bt": v.bt])
                if sp.count >= 5 { break }
            }
            let ov = fm(i, o), nv = fm(i, r)
            var e: [String: Any] = ["t": Clk.sec(t), "w": (Date().timeIntervalSince1970 * 1000).rounded() / 1000, "k": "w", "c": i.cn, "f": i.fn, "o": Ut.hex(UInt(i.of)), "a": ov, "b": nv, "obj": Ut.hex(i.ad)]
            if !sp.isEmpty { e["by"] = sp }
            lk.lock()
            i.ch.append(e)
            if i.ch.count > 80 { i.ch.remove(at: 20) }
            lk.unlock()
            if let x = try? JSONSerialization.data(withJSONObject: e, options: [.withoutEscapingSlashes]) {
                if IlLv.sh.on, let w = IlLv.sh.wrr { w.add(x) } else { IlWp.sh.sink(x) }
            }
        }
    }
    private var sk: IlWr?
    func sink(_ x: Data) {
        lk.lock()
        if sk == nil { sk = IlWr(FlMg.sh.dir.appendingPathComponent("il2watch_\(Ut.stp()).jsonl")) }
        let w = sk
        lk.unlock()
        w?.add(x)
    }
    func sum() -> [[String: Any]] {
        all.map { ["c": $0.cn, "f": $0.fn, "off": Ut.hex(UInt($0.of)), "n": $0.n, "last": $0.ch.suffix(12)] as [String: Any] }
    }
    func fin() -> URL? {
        lk.lock(); sk?.end(); sk = nil; lk.unlock()
        return FlMg.sh.save(pfx: "il2watch_sum", cont: Rndr.js(["watches": sum()]), ext: "json")
    }
}
