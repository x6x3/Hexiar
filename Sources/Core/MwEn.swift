import Foundation
import ObjectiveC
import MachO
extension Notification.Name {
    static let mwc = Notification.Name("Hexiar.mwCh")
}
struct MwHt {
    let adr: UInt64
    let typ: SrTp
    let val: Double
    let hit: Int
    let mis: Int
}
final class MwEn {
    static let sh = MwEn()
    enum St { case idle, scan, live, fail }
    private let q = DispatchQueue(label: "hx.mw", qos: .utility)
    private let lk = NSLock()
    private var gen = 0
    private var s0 = St.idle
    private var er = ""
    private var hs = [MwHt]()
    private var evs = [[String: Any]]()
    private var tot = 0
    private var own = [UInt64: [String: Any]]()
    private var lps = 0
    private var fhs = 0
    private var beg0 = Date()
    private var inp = (val: "", exp: [Double](), msk: UInt32(0))
    private var smp = false
    private var cHt = Cr(), cBs = Cr()
    private var sbf: UnsafeMutablePointer<trsm>?
    var st: St { lk.lock(); defer { lk.unlock() }; return s0 }
    var err: String { lk.lock(); defer { lk.unlock() }; return er }
    var hits: [MwHt] { lk.lock(); defer { lk.unlock() }; return hs }
    var left: Int { lk.lock(); defer { lk.unlock() }; return tot }
    var gns: Int { lk.lock(); defer { lk.unlock() }; return fhs }
    var last: [String: Any]? { lk.lock(); defer { lk.unlock() }; return evs.last { $0["expected"] as? Bool == true } }
    var cur: (val: String, exp: [Double], msk: UInt32) { lk.lock(); defer { lk.unlock() }; return inp }
    private func alv(_ g: Int) -> Bool { lk.lock(); defer { lk.unlock() }; return g == gen }
    private func set(_ s: St, _ e: String = "") { lk.lock(); s0 = s; er = e; lk.unlock(); Ut.mp(.mwc) }
    static func prs(_ s: String) -> [Double] {
        s.components(separatedBy: CharacterSet(charactersIn: ", ;/")).compactMap { Double($0.trimmingCharacters(in: .whitespaces)) }.filter { $0 != 0 && $0.isFinite }
    }
    func beg(_ val: String, _ exp: [Double], _ msk: UInt32) {
        guard let b = Double(val.trimmingCharacters(in: .whitespaces)), b.isFinite else { set(.fail, "Enter a number"); return }
        guard !MsEn.sh.busy else { set(.fail, "A search is still running"); return }
        lk.lock()
        gen += 1
        let g = gen
        s0 = .scan; er = ""; hs = []; evs = []; tot = 0; own = [:]; fhs = 0; lps = 0
        cHt = Cr(); cBs = Cr()
        beg0 = Date()
        inp = (val, exp, msk)
        lk.unlock()
        Ut.mp(.mwc)
        q.async { [self] in
            mwfr()
            let r = val.trimmingCharacters(in: .whitespaces).withCString { mscm($0, msk, 0) }
            guard alv(g) else { mclr(); return }
            if r != 0 { set(.fail, String(cString: merr())); return }
            let n = mwbg(b)
            mclr()
            Ut.mp(.frz)
            if n == -1 { set(.fail, "Too many matches. Change the value in the app first, then try again"); return }
            if n < 0 { set(.fail, "Not enough memory"); return }
            if n == 0 { set(.fail, "Value not found. It may be stored encrypted"); return }
            lk.lock(); tot = Int(n); s0 = .live; lk.unlock()
            Ut.mp(.mwc)
            if !Aut.sh.isOn { smp = TrIn.sh.sgo(50) }
            if sbf == nil { sbf = UnsafeMutablePointer<trsm>.allocate(capacity: 700) }
            pas(g, trn(), exp)
        }
    }
    private func pas(_ g: Int, _ prv: UInt64, _ exp: [Double]) {
        guard alv(g) else { fre(); return }
        let t0 = trn()
        var ev = [wev](repeating: wev(), count: 256)
        let k = Int(mwtk(exp, Int32(exp.count), &ev, 256))
        let ms = Double(trn() - t0) / 1e6
        let fs = fns(prv, t0)
        let l = lst()
        let ok = ev.prefix(k).contains { $0.ok != 0 }
        lk.lock()
        tot = Int(mwct())
        hs = l
        lps += 1
        if ok { cHt.add(fs); fhs += 1 } else if !fs.isEmpty { cBs.add(fs) }
        let ds = Set(l.map { $0.adr })
        let t = Date().timeIntervalSince(beg0)
        for e in ev.prefix(k) where evs.count < 5000 {
            guard ds.contains(e.a) else { continue }
            evs.append(["t": (t * 100).rounded() / 100, "address": MsEn.hex(e.a), "type": (SrTp(rawValue: Int(e.ty)) ?? .i32).sht, "from": e.o, "to": e.n, "change": e.n - e.o, "expected": e.ok != 0])
        }
        let need = l.prefix(12).map { $0.adr }.filter { own[$0] == nil }
        lk.unlock()
        if k > 0 || lps % 4 == 0 { Ut.mp(.mwc) }
        if ok {
            let c = l.filter { $0.hit == l.first?.hit }.count
            let d = ev.prefix(k).first { $0.ok != 0 }.map { $0.n - $0.o } ?? 0
            Xp.end((d > 0 ? "+" : "") + MwEn.num(d) + " found at \(c) address\(c == 1 ? "" : "es")")
        }
        if !need.isEmpty {
            let o = need.map { ($0, MwEn.who($0)) }
            lk.lock(); for (a, d) in o { own[a] = d }; lk.unlock()
            Ut.mp(.mwc)
        }
        let w = max(0.3, min(4, ms / 1000 * 3))
        q.asyncAfter(deadline: .now() + w) { [weak self] in self?.pas(g, prv == t0 ? t0 : max(prv, t0 > 900_000_000 ? t0 - 900_000_000 : 0), exp) }
    }
    static func num(_ d: Double) -> String { d == d.rounded() && abs(d) < 1e15 ? String(Int64(d)) : String(format: "%.3f", d) }
    private func lst() -> [MwHt] {
        guard mwh() > 0 else { return [] }
        var b = [wev](repeating: wev(), count: 400)
        let k = Int(mwls(&b, 400))
        var o = [MwHt](), at = [UInt64: Int]()
        for e in b.prefix(k) {
            let h = MwHt(adr: e.a, typ: SrTp(rawValue: Int(e.ty)) ?? .i32, val: e.n, hit: Int(e.hit), mis: Int(e.mis))
            if let i = at[e.a] { if h.typ.rawValue < o[i].typ.rawValue, h.hit >= o[i].hit { o[i] = h } } else { at[e.a] = o.count; o.append(h) }
        }
        return Array(o.sorted { ($0.hit, -$0.mis) > ($1.hit, -$1.mis) }.prefix(200))
    }
    private func fns(_ a: UInt64, _ b: UInt64) -> Set<UInt> {
        guard let bf = sbf, srun() != 0 else { return [] }
        let m = Int(ssmp(a, bf, 700))
        var s = Set<UInt>()
        for i in 0..<m where bf[i].ts <= b {
            withUnsafeBytes(of: bf[i].f) { r in
                for k in 0..<5 {
                    let p = r.loadUnaligned(fromByteOffset: k * 8, as: UInt64.self)
                    if p != 0 { let f = sof(p); if f != 0 { s.insert(UInt(f)) } }
                }
            }
        }
        return s
    }
    private func fre() {
        mwfr()
        if smp { smp = false; if !Aut.sh.isOn { TrIn.sh.sst() } }
    }
    func stp() {
        lk.lock()
        let was = s0
        gen += 1
        s0 = .idle
        lk.unlock()
        if was == .scan { mstp() }
        q.async { [self] in fre() }
        Ut.mp(.mwc)
    }
    func own(_ a: UInt64) -> [String: Any]? { lk.lock(); defer { lk.unlock() }; return own[a] }
    static func ttl(_ d: [String: Any]) -> String? {
        guard let c = d["class"] as? String else { return (d["image"] as? String).map { "\($0)+\(d["imageOffset"] ?? "")" } }
        return c + "." + (d["field"] as? String ?? "") + " +" + (d["offset"] as? String ?? "")
    }
    static func who(_ a: UInt64) -> [String: Any] {
        var d = [String: Any]()
        if let l = MsEn.loc(a) {
            d["image"] = (l.0 as NSString).lastPathComponent
            d["imageOffset"] = MsEn.hex(l.1)
        }
        if ixld(), i2dm() != nil, let o = Ut.gd(nil as [AnyHashable: Any]?, { ixow(a) }) as? [String: Any] {
            d["kind"] = "il2cpp"
            for k in ["class", "field", "fieldType"] { d[k] = o[k] }
            for k in ["object", "offset", "klass"] { if let n = o[k] as? NSNumber { d[k] = MsEn.hex(n.uint64Value) } }
            return d
        }
        var p = a & ~15
        for _ in 0..<1024 {
            guard p > 0x100000000 else { break }
            let z = malloc_size(UnsafeRawPointer(bitPattern: UInt(p)))
            if z > 0 {
                guard p + UInt64(z) > a else { break }
                d["kind"] = "heap"
                d["object"] = MsEn.hex(p); d["offset"] = MsEn.hex(a - p); d["size"] = z
                var isa: UInt64 = 0
                if mrd(p, &isa, 8) != 0 {
                    if let l = MsEn.loc(isa & 0x7fffffffff) { d["vtable"] = (l.0 as NSString).lastPathComponent + "+" + MsEn.hex(l.1) }
                    if let c = ocl(UInt(isa & 0xffffffff8)) {
                        d["class"] = NSStringFromClass(c)
                        var k: AnyClass? = c
                        while let x = k {
                            var n: UInt32 = 0
                            if let v = class_copyIvarList(x, &n) {
                                for i in 0..<Int(n) where UInt64(max(0, ivar_getOffset(v[i]))) == a - p { d["field"] = ivar_getName(v[i]).map { String(cString: $0) } }
                                free(v)
                            }
                            k = class_getSuperclass(x)
                        }
                    }
                }
                break
            }
            p -= 16
        }
        return d
    }
    private static func ocl(_ v: UInt) -> AnyClass? {
        let n = Int(objc_getClassList(nil, 0))
        guard n > 0, v > 0x100000000 else { return nil }
        let b = UnsafeMutablePointer<UInt>.allocate(capacity: n)
        defer { b.deallocate() }
        let m = b.withMemoryRebound(to: AnyClass.self, capacity: n) { Int(objc_getClassList(AutoreleasingUnsafeMutablePointer($0), Int32(n))) }
        for i in 0..<min(m, n) where b[i] == v { return unsafeBitCast(v, to: AnyClass.self) }
        return nil
    }
    private func dmpM(_ a: UInt64) -> [String] {
        let b = (a & ~15) - 128
        return (0..<20).compactMap { i in
            var r = [UInt8](repeating: 0, count: 16)
            let p = b + UInt64(i * 16)
            guard mrd(p, &r, 16) != 0 else { return nil }
            return MsEn.hex(p) + (p == a & ~15 ? " > " : "   ") + r.map { String(format: "%02X", $0) }.joined(separator: " ")
        }
    }
    func exp() -> URL? {
        lk.lock()
        let l = Array(hs.prefix(100)), ev = evs, i = inp, ow = own, h = Aut.sh.cp(cHt), b = Aut.sh.cp(cBs), n = tot, st = beg0
        lk.unlock()
        guard !l.isEmpty else { return nil }
        Xp.set(0.05, "Reading values")
        let top = l.first?.hit ?? 0
        let fn = Aut.sh.fcs(h, b)
        var rs = [[String: Any]](), hk = "", seen = Set<String>()
        for (x, r) in l.enumerated() {
            Xp.set(0.05 + 0.6 * Double(x) / Double(l.count), "Reading values")
            let w = ow[r.adr] ?? MwEn.who(r.adr)
            var d: [String: Any] = ["address": MsEn.hex(r.adr), "type": r.typ.sht, "typeName": r.typ.nam, "value": MsEn.sh.rd(r.adr, r.typ), "expectedChanges": r.hit, "otherChanges": r.mis, "best": r.hit == top, "location": w]
            d["history"] = ev.filter { $0["address"] as? String == MsEn.hex(r.adr) }
            if x < 25 { d["memory"] = dmpM(r.adr) }
            if x < 10, let os = w["object"] as? String, let o = UInt64(os.dropFirst(2), radix: 16) { d["pointersToObject"] = refs(o) }
            if let c = w["class"] as? String, let ks = w["klass"] as? String, let kv = UInt(ks.dropFirst(2), radix: 16), let k = UnsafeRawPointer(bitPattern: kv), seen.insert(c).inserted, seen.count <= 6 {
                let bs = UInt(i2bs())
                let ms = IlMt.get(c, k, nil, -1).filter { $0.a > bs }
                d["methods"] = ms.map { ["signature": IlMt.sig($0), "rva": Ut.hex($0.a - bs)] }
                hk += tpl(c, w, ms.map { (IlMt.sig($0), Ut.hex($0.a - bs)) }, r)
            }
            else if w["kind"] as? String == "heap", let c = w["class"] as? String, let k = objc_lookUpClass(c), hcin(k), seen.insert(c).inserted, seen.count <= 6 {
                let ms = MwEn.oms(k)
                d["methods"] = ms.map { ["signature": $0.0, "offset": $0.1] }
                hk += tpo(c, w, ms, r)
            }
            rs.append(d)
        }
        for f in fn.prefix(10) { hk += "// ran when the value changed (\(f["events"] ?? 0) of \(f["ofEvents"] ?? 0)): \(f["name"] ?? "") rva \(f["rva"] ?? "")\n" }
        if hk.isEmpty { hk = "// no class or function could be linked to these values\n" }
        let rep: [String: Any] = ["tool": "Hexiar", "version": Cfg.ver, "startedAt": Ut.iso(st), "exportedAt": Ut.iso(Date()), "app": Bundle.main.bundleIdentifier ?? "",
                                  "startValue": i.val, "expectedChanges": i.exp, "candidatesLeft": n, "matches": rs, "events": ev, "functions": fn]
        let dir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("HexiarMw_\(Ut.stp())", isDirectory: true)
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        defer { try? FileManager.default.removeItem(at: dir) }
        var fl = [(String, URL)]()
        Aut.sh.put("watcher.json", rep, dir, &fl)
        let hu = dir.appendingPathComponent("hooks.m")
        if (try? hk.write(to: hu, atomically: true, encoding: .utf8)) != nil { fl.append(("hooks.m", hu)) }
        let z = FlMg.sh.dir.appendingPathComponent("watcher_\(Ut.stp()).zip")
        return Zp.mk(fl, to: z) ? z : nil
    }
    private func refs(_ o: UInt64) -> [[String: Any]] {
        var b = [trwn](repeating: trwn(), count: 40)
        let k = Int(wref([o], 1, &b, 40))
        return b.prefix(min(k, 40)).map { ["holder": MsEn.hex($0.a), "size": $0.sz, "vtable": $0.vt == 0 ? "" : MsEn.loc($0.vt).map { ($0.0 as NSString).lastPathComponent + "+" + MsEn.hex($0.1) } ?? MsEn.hex($0.vt)] }
    }
    private static func oms(_ k: AnyClass) -> [(String, String)] {
        var o = [(String, String)](), n: UInt32 = 0
        guard let l = class_copyMethodList(k, &n) else { return o }
        for i in 0..<Int(n) {
            let p = UInt64(UInt(bitPattern: method_getImplementation(l[i]))) & 0x7fffffffff
            o.append((NSStringFromSelector(method_getName(l[i])), MsEn.loc(p).map { ($0.0 as NSString).lastPathComponent + "+" + MsEn.hex($0.1) } ?? MsEn.hex(p)))
        }
        free(l)
        return o
    }
    private func tpo(_ c: String, _ w: [String: Any], _ ms: [(String, String)], _ r: MwHt) -> String {
        let f = (w["field"] as? String ?? "value")
        var s = "// \(c).\(f) \(w["offset"] ?? "") \(r.typ.sht)\n"
        for m in ms.prefix(80) { s += "// \(m.1)  -[\(c) \(m.0)]\n" }
        let st = "set" + f.prefix(1).uppercased() + f.dropFirst() + ":"
        if let m = ms.first(where: { $0.0 == st }) ?? ms.first(where: { let l = $0.0.lowercased(); return l.hasPrefix("add") || l.hasPrefix("set") || l.hasPrefix("update") }) {
            s += "// MSHookMessageEx(objc_getClass(\"\(c)\"), sel_registerName(\"\(m.0)\"), (IMP)hook, (IMP *)&org);\n"
        }
        return s + "\n"
    }
    private func tpl(_ c: String, _ w: [String: Any], _ ms: [(String, String)], _ r: MwHt) -> String {
        let ct = ["f32": "float", "f64": "double", "i8": "int8_t", "i16": "int16_t", "i32": "int32_t", "i64": "int64_t"][r.typ.sht] ?? "int32_t"
        var s = "// \(c).\(w["field"] ?? "value")\n#define GET(o) (*(\(ct) *)((char *)(o) + \(w["offset"] ?? "0x0")))\n"
        for m in ms.prefix(60) { s += "// \(m.1)  \(m.0)\n" }
        if let m = ms.first(where: { let l = $0.0.lowercased(); return l.contains("add") || l.contains("set_") || l.contains("earn") || l.contains("update") }) ?? ms.first {
            s += "static void *(*org)(void *, void *, void *, void *);\nstatic void *hook(void *o, void *a, void *b, void *m) {\n    void *r = org(o, a, b, m);\n    if (o) NSLog(@\"value %f\", (double)GET(o));\n    return r;\n}\n// MSHookFunction((void *)(base + \(m.1)), (void *)hook, (void **)&org);\n"
        }
        return s + "\n"
    }
}
