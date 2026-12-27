import UIKit
import MachO
final class TrW {
    let a: UInt
    let ty: Int32
    var raw: UInt64 = 0
    var ok = false
    var n = 0
    var sn = 0
    var ch = [[String: Any]]()
    init(_ a: UInt, _ ty: Int32) { self.a = a; self.ty = ty }
}
struct TrR {
    var off: Int
    var k: String
    var v: String
    var p: UInt
    var vt: String
}
final class TrIn {
    static let sh = TrIn()
    static let lbn = ["idle", "move", "attack", "ability", "damaged", "shop", "aim", "custom"]
    static let tyn = ["f32", "f64", "i32", "i64"]
    private let lk = NSLock()
    private(set) var bas: UInt = 0
    private(set) var xlo: UInt = 0
    private(set) var xhi: UInt = 0
    private(set) var iend: UInt = 0
    private var rdy = false
    private var t0: UInt64 = 0
    private var hks: [UInt: (slot: Int32, ty: Int32, nm: String, on: Bool)] = [:]
    private var smp: [Int32: [[String: Any]]] = [:]
    private var lgs: [String] = []
    private var cur: UInt64 = 0
    private var wts: [TrW] = []
    private var fnd: [String: [[String: Any]]] = [:]
    private var tre: [String: Any] = [:]
    private var pws: [[String: Any]] = []
    private var mc: [(String, UInt)]?
    private var nmr: [UInt: String] = [:]
    private var sty: Int32 = 0
    private var sky = ""
    private var dt: DispatchSourceTimer?
    private var wt: DispatchSourceTimer?
    let sq = DispatchQueue(label: "hexiar.trs", qos: .userInitiated)
    private let dq = DispatchQueue(label: "hexiar.trd", qos: .utility)
    private let wq = DispatchQueue(label: "hexiar.trw", qos: .userInteractive)
    var act: Bool {
        lk.lock(); defer { lk.unlock() }
        return !hks.isEmpty || !wts.isEmpty || !fnd.isEmpty || !tre.isEmpty || !pws.isEmpty || trs_cnt() > 0
    }
    @discardableResult func ini() -> Bool {
        lk.lock(); defer { lk.unlock() }
        if rdy { return true }
        guard let i = DpEx.mix() else { return false }
        var b: UInt64 = 0, lo: UInt64 = 0, hi: UInt64 = 0, en: UInt64 = 0
        guard trb_info(i, &b, &lo, &hi, &en) != 0 else { return false }
        bas = UInt(b); xlo = UInt(lo); xhi = UInt(hi); iend = UInt(en)
        let n = trb_fns(i, nil, 0)
        var a = [UInt64](repeating: 0, count: Int(n) + 1)
        let m = trb_fns(i, &a, n)
        trs_fn(a, m, lo, hi)
        trh_rst()
        t0 = trn()
        rdy = true
        return true
    }
    func rbs() { lk.lock(); t0 = trn(); cur = 0; lk.unlock() }
    func tm(_ t: UInt64) -> Double { t >= t0 ? (Double(t - t0) / 1e6).rounded() / 1000 : 0 }
    func ad(_ a: UInt64) -> String {
        let v = UInt(a & 0x7fffffffff)
        if v >= bas && v < iend { return Ut.hex(v - bas) }
        var i = Dl_info()
        if dladdr(UnsafeRawPointer(bitPattern: v), &i) != 0, let f = i.dli_fname, let bs = i.dli_fbase {
            return (String(cString: f) as NSString).lastPathComponent + "+" + Ut.hex(v - UInt(bitPattern: bs))
        }
        return Ut.hex(v)
    }
    func fm(_ ty: Int32, _ r: UInt64) -> String {
        switch ty {
        case 0: return String(Float(bitPattern: UInt32(truncatingIfNeeded: r)))
        case 1: return String(Double(bitPattern: r))
        case 2: return String(Int32(bitPattern: UInt32(truncatingIfNeeded: r)))
        default: return String(Int64(bitPattern: r))
        }
    }
    private func tp<T, U>(_ v: T, _ t: U.Type) -> [U] { withUnsafeBytes(of: v) { Array($0.bindMemory(to: U.self)) } }
    func lg(_ s: String) {
        lk.lock()
        lgs.append(s)
        if lgs.count > 3000 { lgs.removeFirst(500) }
        lk.unlock()
    }
    func lgl(_ n: Int) -> [String] {
        lk.lock(); defer { lk.unlock() }
        return Array(lgs.suffix(n))
    }
    func lgc() { lk.lock(); lgs.removeAll(); lk.unlock() }
    func hks_() -> [(UInt, Int32, String, Bool, UInt64)] {
        lk.lock(); defer { lk.unlock() }
        return hks.map { ($0.key, $0.value.ty, $0.value.nm, $0.value.on, trh_cnt($0.value.slot)) }.sorted { $0.4 > $1.4 }
    }
    func hok(_ r: UInt, _ ty: Int32, _ nm: String = "") -> String? {
        guard ini() else { return "main image not found" }
        guard bas + r >= xlo, bas + r < xhi, r & 3 == 0 else { return "rva outside image text" }
        var w: UInt32 = 0
        guard hrd(UnsafeRawPointer(bitPattern: bas + r), &w, 4) else { return "address unreadable" }
        lk.lock()
        if var h = hks[r] {
            trh_on(h.slot, 1); h.on = true; hks[r] = h
            lk.unlock(); drv()
            return nil
        }
        lk.unlock()
        let s = trh_add(UInt64(bas + r), ty)
        if s == -2 { return "MSHookFunction missing (needs Substrate or ElleKit)" }
        if s == -1 { return "all 64 hook slots used" }
        if s < 0 { return "hook install failed" }
        let nn = nm.isEmpty ? (nmf(r) ?? "") : nm
        lk.lock(); hks[r] = (s, ty, nn, true); lk.unlock()
        drv()
        lg("HOOK \(Ut.hex(r)) \(nm)")
        return nil
    }
    func hka(_ a: UInt, _ nm: String) -> Bool {
        guard ini(), a != 0 else { return false }
        lk.lock()
        if hks[a] != nil { lk.unlock(); return true }
        lk.unlock()
        let s = trh_add(UInt64(a), 0)
        guard s >= 0 else { return false }
        lk.lock(); hks[a] = (s, 0, nm, true); lk.unlock()
        drv()
        lg("HOOK abs \(Ut.hex(a)) \(nm)")
        return true
    }
    func hnm(_ r: UInt) -> String { lk.lock(); defer { lk.unlock() }; return hks[r]?.nm ?? "" }
    func unh(_ r: UInt) {
        lk.lock()
        if var h = hks[r] { trh_on(h.slot, 0); h.on = false; hks[r] = h }
        lk.unlock()
    }
    func una() {
        lk.lock()
        for (k, var h) in hks { trh_on(h.slot, 0); h.on = false; hks[k] = h }
        lk.unlock()
    }
    private func drv() {
        lk.lock(); defer { lk.unlock() }
        if dt != nil { return }
        let t = DispatchSource.makeTimerSource(queue: dq)
        t.schedule(deadline: .now() + 0.2, repeating: 0.2)
        t.setEventHandler { [weak self] in self?.drn() }
        t.resume()
        dt = t
    }
    private func pst(_ a: UInt) -> String? {
        var b = [UInt8](repeating: 0, count: 48)
        var n = 48
        while n >= 12, !b.withUnsafeMutableBytes({ hrd(UnsafeRawPointer(bitPattern: a), $0.baseAddress!, n) }) { n /= 2 }
        guard n >= 12 else { return nil }
        var i = 0
        while i < n, b[i] >= 0x20, b[i] < 0x7f { i += 1 }
        guard i >= 3, i < n, b[i] == 0 else { return nil }
        return String(decoding: b[0..<i], as: UTF8.self)
    }
    private func i2n(_ m: UInt64) -> String? {
        guard isp(m) else { return nil }
        var t: UInt64 = 0
        guard hrd(UnsafeRawPointer(bitPattern: UInt(m)), &t, 8) else { return nil }
        let h = UnsafeMutableRawPointer(bitPattern: -2)
        guard let a = dlsym(h, "il2cpp_method_get_name"), let b = dlsym(h, "il2cpp_method_get_class"), let c = dlsym(h, "il2cpp_class_get_name") else { return nil }
        typealias F = @convention(c) (UnsafeRawPointer?) -> UnsafePointer<CChar>?
        typealias G = @convention(c) (UnsafeRawPointer?) -> UnsafeRawPointer?
        let mp = UnsafeRawPointer(bitPattern: UInt(m))
        guard let nm = unsafeBitCast(a, to: F.self)(mp) else { return nil }
        var o = String(cString: nm)
        if let k = unsafeBitCast(b, to: G.self)(mp), let cn = unsafeBitCast(c, to: F.self)(k) { o = String(cString: cn) + "." + o }
        return o
    }
    private func drn() {
        var b = [trev](repeating: trev(), count: 2048)
        let n = Int(trh_evs(cur, &b, 2048))
        guard n > 0 else { return }
        lk.lock()
        var sr = [Int32: UInt]()
        for (k, v) in hks { sr[v.slot] = k }
        lk.unlock()
        var ls = [String]()
        var sp = [Int32: [[String: Any]]]()
        for i in 0..<n {
            let e = b[i]
            cur = max(cur, e.seq)
            let s = Int32(e.hk)
            let r = sr[s] ?? 0
            let x = tp(e.x, UInt64.self), f = tp(e.d, Double.self), bt = tp(e.bt, UInt64.self).filter { $0 != 0 }
            var d: [String: Any] = ["t": tm(e.ts), "tid": e.tid, "rva": Ut.hex(r), "us": e.dur / 1000,
                                    "args": x.map { Ut.hex(UInt($0)) }, "ret": Ut.hex(UInt(e.ret)), "caller": bt.first.map { ad($0) } ?? "",
                                    "stack": bt.map { ad($0) }]
            if f.contains(where: { $0 != 0 }) { d["fargs"] = f }
            var ss = [String]()
            for v in x.prefix(4) where isp(v) && !(UInt(v) >= bas && UInt(v) < iend) { if let t = pst(UInt(v)) { ss.append(t) } }
            if !ss.isEmpty { d["strs"] = ss }
            if hnm(r).hasPrefix("il2cpp_runtime_invoke") {
                let tf = Cfg.sh.tcf.split(whereSeparator: { $0 == "," || $0 == " " }).map(String.init)
                let ta = ixta(UnsafeRawPointer(bitPattern: UInt(x[0])), UnsafeRawPointer(bitPattern: UInt(x[1])), UnsafeMutablePointer<UnsafeMutableRawPointer?>(bitPattern: UInt(x[2])))
                if !tf.isEmpty {
                    let tc = (ta?["tcls"] as? String) ?? (ta?["mcls"] as? String) ?? ""
                    if !tf.contains(where: { tc.contains($0) }) { continue }
                }
                if let m = i2n(x[0]) { d["method"] = m }
                if let ta = ta { for (k, v) in ta { if let ks = k as? String { d[ks] = v } } }
            }
            if e.rd != 0 { d["retf"] = e.rd }
            sp[s, default: []].append(d)
            let al = x.prefix(4).map { Ut.hex(UInt($0)) }.joined(separator: ",")
            ls.append(String(format: "+%.3f T%llu %@ (%@) -> %@ %lluus <- %@", tm(e.ts), e.tid, Ut.hex(r), al, Ut.hex(UInt(e.ret)), e.dur / 1000, bt.first.map { ad($0) } ?? "?"))
        }
        lk.lock()
        for (s, a) in sp {
            var c = smp[s] ?? []
            for d in a { if c.count >= 80 { c.remove(at: 40) }; c.append(d) }
            smp[s] = c
        }
        lgs += ls
        if lgs.count > 3000 { lgs.removeFirst(lgs.count - 2500) }
        lk.unlock()
    }
    func wls() -> [TrW] { lk.lock(); defer { lk.unlock() }; return wts }
    func wad(_ a: UInt, _ ty: Int32) -> Bool {
        lk.lock()
        if wts.contains(where: { $0.a == a }) || wts.count >= 64 { lk.unlock(); return false }
        wts.append(TrW(a, ty))
        lk.unlock()
        wtm()
        return true
    }
    func wcl() { lk.lock(); wts.removeAll(); lk.unlock() }
    func wch(_ w: TrW) -> [[String: Any]] { lk.lock(); defer { lk.unlock() }; return w.ch }
    private func wtm() {
        lk.lock(); defer { lk.unlock() }
        if wt != nil { return }
        let t = DispatchSource.makeTimerSource(flags: .strict, queue: wq)
        t.schedule(deadline: .now() + 0.01, repeating: .milliseconds(4), leeway: .milliseconds(1))
        t.setEventHandler { [weak self] in self?.wpl() }
        t.resume()
        wt = t
    }
    private func wpl() {
        lk.lock(); let ws = wts; lk.unlock()
        for w in ws {
            var r: UInt64 = 0
            guard trm_rd(UInt64(w.a), w.ty, &r) != 0 else { continue }
            if !w.ok { w.raw = r; w.ok = true; continue }
            if r == w.raw { continue }
            let t = trn(), o = w.raw
            w.raw = r; w.n += 1
            var c: [String: Any] = ["t": tm(t), "old": fm(w.ty, o), "new": fm(w.ty, r)]
            if w.sn < 30 { w.sn += 1; c["suspects"] = sus(t) }
            lk.lock()
            w.ch.append(c)
            if w.ch.count > 60 { w.ch.remove(at: 20) }
            lk.unlock()
            if w.n <= 300 { lg("WATCH \(Ut.hex(w.a)) \(fm(w.ty, o)) -> \(fm(w.ty, r)) @\(tm(t))") }
        }
    }
    private func sus(_ t: UInt64) -> [String: Any] {
        var b = [trev](repeating: trev(), count: 128)
        let hd = trh_hd()
        let n = Int(trh_evs(hd > 300 ? hd - 300 : 0, &b, 128))
        var hs = [[String: Any]]()
        lk.lock(); var sr = [Int32: UInt](); for (k, v) in hks { sr[v.slot] = k }; lk.unlock()
        for i in 0..<n {
            let e = b[i]
            guard e.ts <= t, e.ts + e.dur + 50_000_000 >= t else { continue }
            let bt = tp(e.bt, UInt64.self).filter { $0 != 0 }
            hs.append(["hook": Ut.hex(sr[Int32(e.hk)] ?? 0), "caller": bt.first.map { ad($0) } ?? "", "stack": bt.map { ad($0) }, "dtMs": Double(t - e.ts) / 1e6])
            if hs.count >= 6 { break }
        }
        var s = [trsm](repeating: trsm(), count: 64)
        let m = Int(trs_smp(t > 60_000_000 ? t - 60_000_000 : 0, &s, 64))
        var ss = [[String: Any]]()
        for i in 0..<m where s[i].ts <= t {
            ss.append(["frames": tp(s[i].f, UInt64.self).filter { $0 != 0 }.map { ad($0) }, "dtMs": Double(t - s[i].ts) / 1e6])
        }
        return ["hooks": hs, "samples": Array(ss.suffix(6))]
    }
    func fst(_ ty: Int32, _ mode: Int32, _ a: Double, _ b: Double, _ k: String, _ done: @escaping (UInt64) -> Void) {
        sq.async {
            self.sty = ty
            let n = trm_first(ty, mode, a, b, 3_000_000)
            self.snp(k)
            DispatchQueue.main.async { done(n) }
        }
    }
    func nxt(_ mode: Int32, _ a: Double, _ b: Double, _ k: String, _ done: @escaping (UInt64) -> Void) {
        sq.async {
            let n = trm_next(mode, a, b)
            self.snp(k)
            DispatchQueue.main.async { done(n) }
        }
    }
    func cda(_ prog: @escaping (String) -> Void, _ done: @escaping (UInt64) -> Void) {
        sq.async {
            self.sty = 0
            DispatchQueue.main.async { prog("scanning all floats 0.05-120") }
            var n = trm_first(0, 1, 0.05, 120, 3_000_000)
            for i in 1...8 {
                usleep(250_000)
                n = trm_next(5, 0, 0)
                DispatchQueue.main.async { prog("round \(i)/8: \(n) falling") }
                if n == 0 { break }
            }
            self.snp("cd")
            DispatchQueue.main.async { done(n) }
        }
    }
    func snp(_ k: String) {
        sky = k
        var o = [[String: Any]]()
        let n = min(trm_cnt(), 200)
        var i: UInt64 = 0
        while i < n {
            var a: UInt64 = 0, od = 0.0, cu = 0.0
            if trm_item(i, &a, &od, &cu) != 0 { o.append(["addr": Ut.hex(UInt(a)), "type": TrIn.tyn[Int(sty)], "old": od, "cur": cu]) }
            i += 1
        }
        lk.lock(); fnd[k] = o; lk.unlock()
    }
    func sty_() -> Int32 { sty }
    func top(_ n: Int) -> [(UInt, Double, Double)] {
        var o = [(UInt, Double, Double)]()
        let c = min(trm_cnt(), UInt64(n))
        var i: UInt64 = 0
        while i < c {
            var a: UInt64 = 0, od = 0.0, cu = 0.0
            if trm_item(i, &a, &od, &cu) != 0 { o.append((UInt(a), od, cu)) }
            i += 1
        }
        return o
    }
    func isp(_ v: UInt64) -> Bool { v >= 0x100000000 && v < 0x800000000000 }
    func pwr(_ b: UInt, _ n: Int = 0x400) -> [TrR]? {
        var buf = [UInt8](repeating: 0, count: n)
        var got = 0
        while got < n {
            let l = min(0x80, n - got)
            let ok = buf.withUnsafeMutableBytes { hrd(UnsafeRawPointer(bitPattern: b + UInt(got)), $0.baseAddress! + got, l) }
            if !ok { break }
            got += l
        }
        guard got >= 8 else { return nil }
        var o = [TrR]()
        buf.withUnsafeBytes { p in
            var i = 0
            while i + 8 <= got && o.count < 240 {
                let w = p.loadUnaligned(fromByteOffset: i, as: UInt64.self)
                if w == 0 { i += 8; continue }
                if isp(w) {
                    var t: UInt64 = 0
                    if hrd(UnsafeRawPointer(bitPattern: UInt(w)), &t, 8) {
                        let u = UInt(w)
                        if u >= bas && u < iend {
                            o.append(TrR(off: i, k: "img", v: Ut.hex(u - bas), p: 0, vt: ""))
                        } else {
                            let tu = UInt(t)
                            let vt = tu >= bas && tu < iend ? Ut.hex(tu - bas) : ""
                            o.append(TrR(off: i, k: vt.isEmpty ? "ptr" : "obj", v: Ut.hex(u), p: u, vt: vt))
                        }
                        i += 8; continue
                    }
                }
                for h in 0..<2 {
                    let bits = p.loadUnaligned(fromByteOffset: i + h * 4, as: UInt32.self)
                    if bits == 0 { continue }
                    let f = Float(bitPattern: bits)
                    if f.isFinite && abs(f) >= 0.001 && abs(f) <= 1e7 {
                        o.append(TrR(off: i + h * 4, k: "f32", v: String(format: "%g", f), p: 0, vt: ""))
                    } else {
                        let v = Int32(bitPattern: bits)
                        if abs(v) <= 1_000_000 { o.append(TrR(off: i + h * 4, k: "i32", v: String(v), p: 0, vt: "")) }
                    }
                }
                i += 8
            }
        }
        return o
    }
    func atr(_ b: UInt, _ dp: Int) -> [String: Any] {
        var cnt = 0
        var seen = Set<UInt>()
        func nd(_ a: UInt, _ off: Int, _ d: Int, _ vt: String) -> [String: Any] {
            cnt += 1
            seen.insert(a)
            var o: [String: Any] = ["addr": Ut.hex(a), "off": Ut.hex(UInt(off))]
            if !vt.isEmpty { o["vtable"] = vt }
            guard let rs = pwr(a) else { o["unreadable"] = true; return o }
            var sc = [[String: Any]](), ch = [[String: Any]]()
            for r in rs {
                if r.k == "f32" || r.k == "i32" {
                    if sc.count < 40 { sc.append(["off": Ut.hex(UInt(r.off)), "k": r.k, "v": r.v]) }
                } else if (r.k == "ptr" || r.k == "obj") && d < dp && cnt < 600 && ch.count < 10 && !seen.contains(r.p) {
                    ch.append(nd(r.p, r.off, d + 1, r.vt))
                }
            }
            o["scalars"] = sc
            o["children"] = ch
            return o
        }
        let t = nd(b, 0, 0, "")
        let r: [String: Any] = ["root": Ut.hex(b), "depth": dp, "nodes": cnt, "tree": t]
        lk.lock(); tre = r; lk.unlock()
        return r
    }
    func pwp(_ path: [Int], _ a: UInt) {
        lk.lock(); defer { lk.unlock() }
        let k = path.map { Ut.hex(UInt($0)) }.joined(separator: ">")
        if pws.contains(where: { ($0["path"] as? String) == k }) { return }
        if pws.count < 200 { pws.append(["path": k, "addr": Ut.hex(a)]) }
    }
    @MainActor func app() -> UInt? {
        var ws = [UIWindow]()
        for s in UIApplication.shared.connectedScenes { if let w = s as? UIWindowScene { ws += w.windows } }
        for w in ws {
            var q: [UIViewController] = w.rootViewController.map { [$0] } ?? []
            while let v = q.first {
                q.removeFirst()
                if NSStringFromClass(type(of: v)).contains("AppController") { return UInt(bitPattern: Unmanaged.passUnretained(v).toOpaque()) }
                q += v.children
                if let p = v.presentedViewController { q.append(p) }
            }
        }
        return nil
    }
    func mth() -> [(String, UInt)] {
        lk.lock()
        if let m = mc { lk.unlock(); return m }
        lk.unlock()
        ini()
        var o = [(String, UInt)]()
        guard let i = DpEx.mix(), let c = _dyld_get_image_name(i) else { return o }
        var n: UInt32 = 0
        guard let l = objc_copyClassNamesForImage(c, &n) else { return o }
        for k in 0..<Int(n) {
            let cn = String(cString: l[k])
            guard let cl = objc_lookUpClass(l[k]), hcin(cl), hsfc(cl) else { continue }
            let mc: AnyClass? = hmcl(cl)
            for (mt, pf) in [(false, "-"), (true, "+")] {
                guard let kc: AnyClass = mt ? mc : cl else { continue }
                var mn: UInt32 = 0
                guard let ms = class_copyMethodList(kc, &mn) else { continue }
                for j in 0..<Int(mn) {
                    let a = UInt(bitPattern: unsafeBitCast(method_getImplementation(ms[j]), to: Int.self)) & 0x7fffffffff
                    if a >= xlo && a < xhi { o.append(("\(pf)[\(cn) \(NSStringFromSelector(method_getName(ms[j])))]", a - bas)) }
                }
                free(ms)
            }
        }
        free(UnsafeMutableRawPointer(mutating: l))
        o.sort { $0.1 < $1.1 }
        lk.lock(); mc = o; for (nm, r) in o { nmr[r] = nm }; lk.unlock()
        return o
    }
    func nmf(_ r: UInt) -> String? {
        _ = mth()
        lk.lock(); defer { lk.unlock() }
        return nmr[r]
    }
    func sgo(_ hz: UInt32) -> Bool { ini() && trs_go(hz) != 0 }
    func sst() { trs_stop() }
    func slb(_ l: UInt32) { trs_lab(l) }
    func sfq() -> (tot: [UInt64], all: UInt64, rows: [[UInt: (Int, Int)]]) {
        var b = [trfq](repeating: trfq(), count: 1 << 17)
        let n = Int(trs_fq(&b, UInt32(1 << 17)))
        var rows = [[UInt: (Int, Int)]](repeating: [:], count: 8)
        for i in 0..<n {
            let k = b[i].key
            let l = Int(k >> 56)
            let f = UInt(k & 0x00ffffffffffffff)
            rows[l][f] = (Int(b[i].slf), Int(b[i].inc))
        }
        var t = [UInt64](repeating: 0, count: 8)
        var all: UInt64 = 0
        trs_tot(&t, &all)
        return (t, all, rows)
    }
    func hot(_ n: Int) -> [(UInt, Int, Int)] {
        let q = sfq()
        var m = [UInt: (Int, Int)]()
        for r in q.rows { for (f, v) in r { let o = m[f] ?? (0, 0); m[f] = (o.0 + v.0, o.1 + v.1) } }
        return m.map { ($0.key - bas, $0.value.0, $0.value.1) }.sorted { $0.1 > $1.1 }.prefix(n).map { $0 }
    }
    func dif(_ l: Int, _ n: Int) -> [(UInt, Double, Double, Int)] {
        let q = sfq()
        let t0 = Double(max(q.tot[0], 1)), tl = Double(max(q.tot[l], 1))
        guard q.tot[l] >= 20 else { return [] }
        var o = [(UInt, Double, Double, Int)]()
        for (f, v) in q.rows[l] {
            let a = Double(v.0) / tl, b = Double(q.rows[0][f]?.0 ?? 0) / t0
            if a > b { o.append((f - bas, a, b, v.0)) }
        }
        return o.sorted { $0.1 - $0.2 > $1.1 - $1.2 }.prefix(n).map { $0 }
    }
    func rst() {
        una()
        lk.lock(); smp.removeAll(); lgs.removeAll(); wts.removeAll(); fnd.removeAll(); tre.removeAll(); pws.removeAll(); lk.unlock()
        trs_clr(); trm_clr(); trh_rst(); cur = 0
    }
    func dmp() -> [String: Any] {
        ini()
        var o: [String: Any] = ["base": Ut.hex(bas), "imageEnd": Ut.hex(iend), "dropped": trh_drp(), "hookApi": dlsym(UnsafeMutableRawPointer(bitPattern: -2), "MSHookFunction") != nil]
        lk.lock()
        var hs = [[String: Any]]()
        for (r, h) in hks {
            var bk = [UInt32](repeating: 0, count: Int(TR_NB))
            let bn = Int(trh_bk(h.slot, &bk, Int32(TR_NB)))
            var tl = [[Int]]()
            for i in 0..<bn where bk[i] > 0 && tl.count < 200 { tl.append([i, Int(bk[i])]) }
            hs.append(["rva": Ut.hex(r), "name": h.nm, "type": h.ty == 0 ? "int" : "float", "active": h.on, "calls": trh_cnt(h.slot), "timeline": tl, "samples": smp[h.slot] ?? []])
        }
        o["hooks"] = hs.sorted { ($0["calls"] as? UInt64 ?? 0) > ($1["calls"] as? UInt64 ?? 0) }
        o["watches"] = wts.map { ["addr": Ut.hex($0.a), "type": TrIn.tyn[Int($0.ty)], "value": fm($0.ty, $0.raw), "changeCount": $0.n, "changes": $0.ch] as [String: Any] }
        o["hpCandidates"] = fnd["hp"] ?? []
        o["cdCandidates"] = fnd["cd"] ?? []
        o["goldCandidates"] = fnd["gold"] ?? []
        o["posCandidates"] = fnd["pos"] ?? []
        o["pointerTree"] = tre
        o["pointerPaths"] = pws
        let hc = hks.map { (r: $0.key, n: $0.value.nm, c: trh_cnt($0.value.slot)) }
        lk.unlock()
        var cf = hc.sorted { $0.c > $1.c }.map { ["rva": Ut.hex($0.r), "name": $0.n, "count": $0.c, "source": "hook"] as [String: Any] }
        for h in hot(150) { cf.append(["rva": Ut.hex(h.0), "name": nmf(h.0) ?? "", "self": h.1, "incl": h.2, "source": "sample"]) }
        o["callFrequency"] = cf
        let q = sfq()
        var ph = [[String: Any]]()
        for l in 1..<8 {
            let d = dif(l, 40)
            if d.isEmpty { continue }
            ph.append(["label": TrIn.lbn[l], "samples": q.tot[l], "baseline": q.tot[0],
                       "top": d.map { ["rva": Ut.hex($0.0), "name": nmf($0.0) ?? "", "share": $0.1, "baseShare": $0.2, "samples": $0.3] as [String: Any] }])
        }
        o["sampler"] = ["running": trs_run() != 0, "samples": q.all, "perLabel": zip(TrIn.lbn, q.tot).map { ["label": $0, "samples": $1] as [String: Any] }]
        o["phaseDiff"] = ph
        return o
    }
    func exp() -> URL? {
        let c = Rndr.js(["trace": dmp()])
        return FlMg.sh.save(pfx: "trace", cont: c, ext: "json")
    }
}
