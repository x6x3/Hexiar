import Foundation
import Darwin
final class IlLv {
    static let sh = IlLv()
    struct St {
        var ty = ""
        var fv = ""
        var lv = ""
        var n = 0
        var up = 0
        var dn = 0
        var mn = Double.infinity
        var mx = -Double.infinity
        var f0 = Double.nan
    }
    final class Ob {
        var a: UInt
        var cn: String
        var pl: [(k: String, o: Int, t: UInt8)] = []
        var lw: [UInt32] = []
        var fl: [Int] = []
        var lo = 0
        var sp = 0
        var tk = 0
        init(_ a: UInt, _ c: String) { self.a = a; cn = c }
    }
    private(set) var on = false
    private(set) var chg = 0
    var lt: Bool {
        get { UserDefaults.standard.object(forKey: "ilLight") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "ilLight") }
    }
    private var t0 = Date()
    var wrr: IlWr? { wr }
    private var tm: DispatchSourceTimer?
    private var fm: DispatchSourceTimer?
    private var fw: DispatchSourceTimer?
    private let q = DispatchQueue(label: "il.lv", qos: .utility)
    private var wr: IlWr?
    private var ob: [Ob] = []
    private var sts: [String: St] = [:]
    private var tk = 0
    private var ks: [(String, UnsafeRawPointer)] = []
    private var lgt = true
    private var nw: [(String, UInt)]?
    private let lk = NSLock()
    func die() {
        on = false
        tm?.cancel(); tm = nil
        fm?.cancel(); fm = nil
        wr?.fsh()
    }
    var dur: TimeInterval { on ? Clk.now : 0 }
    var cps: Double { on ? Double(chg) / max(Clk.now, 0.5) : 0 }
    func sta() {
        guard !on, ixld(), i2dm() != nil else { return }
        on = true
        chg = 0; tk = 0
        lgt = lt
        t0 = Date()
        if !IlTc.sh.on { Clk.rst() }
        IlLc.sh.beg()
        sts.removeAll(); ob.removeAll(); ks.removeAll(); nw = nil
        wr = IlWr(FlMg.sh.dir.appendingPathComponent("il2live_\(Ut.stp()).jsonl"))
        let f = DispatchSource.makeTimerSource(queue: .main)
        f.schedule(deadline: .now() + 0.05, repeating: lgt ? 8.0 : 5.0, leeway: .milliseconds(200))
        f.setEventHandler { [weak self] in self?.fnd() }
        f.resume()
        fm = f
        let h = DispatchSource.makeTimerSource(queue: q)
        let iv = lgt ? 0.05 : 0.01
        h.schedule(deadline: .now() + 0.3, repeating: iv, leeway: .milliseconds(lgt ? 5 : 1))
        h.setEventHandler { [weak self] in self?.tic() }
        h.resume()
        tm = h
        let w = DispatchSource.makeTimerSource(queue: q)
        w.schedule(deadline: .now() + 0.5, repeating: 0.5, leeway: .milliseconds(50))
        w.setEventHandler { [weak self] in self?.wr?.fsh() }
        w.resume()
        fw = w
        NotificationCenter.default.post(name: .rcc, object: nil)
    }
    func rfn() { fnd() }
    private func fnd() {
        guard on else { return }
        if ks.isEmpty {
            var o = [(String, UnsafeRawPointer)]()
            for t in IlSn.tgs() { if let e = IlCx.sh.ent(t) { o.append((t, e.k)) } }
            ks = o
        }
        var o = [(String, UInt)]()
        let lo = !Cfg.sh.ila && IlLc.sh.adr != 0
        let rs = IlLc.sh.rs
        for (n, k) in ks {
            let ps = ixfi(k, lo ? 24 : 12).compactMap { ($0 as? NSNumber).map { UInt(truncating: $0) } }
            if !lo { for a in ps { o.append((n, a)) }; continue }
            if n == IlLc.sh.cn.split(separator: ".").last.map(String.init) { o.append((n, IlLc.sh.adr)); continue }
            let hit = ps.filter { rs.contains($0) }
            for a in (hit.isEmpty ? Array(ps.prefix(1)) : hit) { o.append((n, a)) }
        }
        lk.lock(); nw = o; lk.unlock()
    }
    private func rdb(_ a: UInt, _ off: Int, _ n: Int, _ b: UnsafeMutableRawPointer) -> Bool {
        var g: vm_size_t = 0
        return vm_read_overwrite(mach_task_self_, vm_address_t(a + UInt(off)), vm_size_t(n), vm_address_t(UInt(bitPattern: b)), &g) == KERN_SUCCESS && Int(g) == n
    }
    private func fmt(_ t: UInt8, _ w: UInt32) -> String {
        switch t {
        case 0: return "\(Double(Float(bitPattern: w)))"
        case 1: return "\(Int32(bitPattern: w))"
        case 3: return "\(Int64(bitPattern: UInt64(w)))"
        default: return (w & 255) != 0 ? "1" : "0"
        }
    }
    private func rec(_ o: Ob, _ k: String, _ ty: String, _ old: String?, _ s: String, _ el: Double) {
        let sk = o.cn + "|" + k
        var z = sts[sk] ?? St()
        z.ty = ty
        if z.fv.isEmpty { z.fv = s }
        z.lv = s
        if let x = Double(s) {
            if z.f0.isNaN { z.f0 = x }
            z.mn = min(z.mn, x); z.mx = max(z.mx, x)
        }
        if let p = old, p != s {
            chg += 1
            z.n += 1
            if let x = Double(s), let y = Double(p) { if x > y { z.up += 1 } else { z.dn += 1 } }
            let ms = IlTc.sh.fch(o.cn, k, ty, p, s, trn())
            var e: [String: Any] = ["t": el, "k": "f", "c": o.cn, "o": String(format: "0x%lx", o.a), "f": k, "a": p, "b": s]
            if !ms.isEmpty { e["m"] = ms }
            if let x = try? JSONSerialization.data(withJSONObject: e, options: [.withoutEscapingSlashes]) { wr?.add(x) }
        }
        sts[sk] = z
    }
    private func bld(_ o: Ob, _ el: Double) {
        guard let p = UnsafeMutableRawPointer(bitPattern: o.a), let f = ixsn(p)["fields"] as? [String: Any] else { return }
        var pl = [(k: String, o: Int, t: UInt8)]()
        var lw = [UInt32]()
        for (k, v) in f {
            guard let d = v as? [String: Any] else { continue }
            let s = "\(d["v"] ?? "")"
            let t = d["t"] as? String ?? ""
            let of = IlLv.off(k) ?? -1
            var c: UInt8 = 9
            if t == "System.Single" { c = 0 } else if t == "System.Int32" { c = 1 } else if t == "System.Boolean" { c = 2 } else if t == "System.Int64" { c = 3 }
            let sk = o.cn + "|" + k
            let old = sts[sk]?.lv
            rec(o, k, t, old, s, el)
            if c != 9 && of >= 0 { pl.append((k, of, c)); lw.append(0) }
        }
        if o.pl.isEmpty {
            o.pl = pl
        } else if pl.count != o.pl.count {
            o.pl = pl
        }
        o.lw = [UInt32](repeating: 0xFFFF_FFFF, count: o.pl.count)
        o.fl = [Int](repeating: 0, count: o.pl.count)
        for (i, e) in o.pl.enumerated() {
            if let z = sts[o.cn + "|" + e.k] { o.lw[i] = IlLv.raw(e.t, z.lv); o.fl[i] = 0 }
        }
        if o.pl.isEmpty { return }
        o.lo = o.pl.map { $0.o }.min() ?? 0
        let mx = o.pl.max(by: { $0.o < $1.o })!
        o.sp = mx.o + (mx.t == 3 ? 8 : 4) - o.lo
    }
    private static func raw(_ t: UInt8, _ s: String) -> UInt32 {
        switch t {
        case 0: return Float(s).map { $0.bitPattern } ?? 0
        case 1: return Int32(s).map { UInt32(bitPattern: $0) } ?? 0
        default: return s == "1" ? 1 : 0
        }
    }
    private func tic() {
        guard on else { return }
        tk += 1
        lk.lock()
        let n = nw
        nw = nil
        lk.unlock()
        if let n = n {
            let al = Set(n.map { $0.1 })
            ob = ob.filter { al.contains($0.a) }
            let ex = Set(ob.map { $0.a })
            for (c, a) in n where !ex.contains(a) { ob.append(Ob(a, c)) }
        }
        let el = Clk.now
        let wl = lgt ? 20 : 100
        var buf = [UInt8](repeating: 0, count: 16384)
        for o in ob {
            o.tk += 1
            if o.pl.isEmpty || o.tk % (lgt ? 200 : 100) == 0 {
                if o.tk > 1 || o.pl.isEmpty { bld(o, el) }
                if o.pl.isEmpty { continue }
            }
            if o.sp <= 0 || o.sp > buf.count { continue }
            let ok = buf.withUnsafeMutableBytes { rdb(o.a, o.lo, o.sp, $0.baseAddress!) }
            if !ok { continue }
            for i in 0..<o.pl.count {
                let e = o.pl[i]
                if o.fl[i] > wl && (o.tk + i) % 5 != 0 { continue }
                let b = e.o - o.lo
                var w: UInt32 = 0
                let nb = e.t == 3 ? 8 : 4
                for j in 0..<min(nb, 4) where b + j < buf.count { w |= UInt32(buf[b + j]) << UInt32(8 * j) }
                if e.t == 2 { w &= 255 }
                let pw = o.lw[i]
                if w == pw { o.fl[i] += 1; continue }
                o.fl[i] = 0
                o.lw[i] = w
                let ty: String
                switch e.t {
                case 0: ty = "System.Single"
                case 1: ty = "System.Int32"
                case 3: ty = "System.Int64"
                default: ty = "System.Boolean"
                }
                rec(o, e.k, ty, fmt(e.t, pw), fmt(e.t, w), el)
            }
        }
    }
    private static func off(_ k: String) -> Int? {
        Int(k.dropFirst().split(separator: " ").first ?? "")
    }
    func stp() -> [String: Any] {
        guard on else { return [:] }
        on = false
        tm?.cancel(); tm = nil
        fm?.cancel(); fm = nil
        fw?.cancel(); fw = nil
        q.sync {}
        wr?.end()
        let du = Date().timeIntervalSince(t0)
        var fl = [String: Set<Int>]()
        for (sk, z) in sts where z.n > 3 && z.ty == "System.Single" {
            let p = sk.split(separator: "|", maxSplits: 1).map(String.init)
            if p.count == 2, let o = IlLv.off(p[1]) { fl[p[0], default: []].insert(o) }
        }
        var rk = [[String: Any]]()
        var dm = [String: [String: String]]()
        for (sk, z) in sts.sorted(by: { $0.value.n > $1.value.n }) {
            let p = sk.split(separator: "|", maxSplits: 1).map(String.init)
            guard p.count == 2 else { continue }
            var r = z.n == 0 ? "static" : "dyn"
            var lb = ""
            let o = IlLv.off(p[1]) ?? -1
            if z.n > 0 {
                if z.ty == "System.Single" && z.dn > 0 && z.f0 > 1 && z.mx <= 1000 && z.dn >= z.up { r = "hp"; lb = "curHP" }
                else if z.ty == "System.Single", let l = fl[p[0]], l.contains(o + 4), l.contains(o + 8) { r = "pos"; lb = "pos" }
                else if z.ty == "System.Single", let l = fl[p[0]], l.contains(o - 4), l.contains(o - 8) { r = "pos"; lb = "pos" }
                else if z.ty == "System.Boolean" { r = "flag"; lb = z.fv == "0" ? "isDead" : "isAlive" }
                else if z.ty == "System.Int32" && z.dn > 0 && z.dn >= z.up { r = "cnt"; lb = "ammo" }
                else if z.ty == "System.Int32" && z.up > 3 && z.dn == 0 { r = "xp"; lb = "xp" }
                else if z.ty == "System.Int32" && z.up > 3 && z.dn > 0 && z.up > z.dn * 2 { r = "gold"; lb = "coin" }
                else if z.ty == "System.Int32" && z.up > 0 && z.dn > 0 { r = "cur"; lb = "currency" }
                else if z.ty == "System.Single" && z.n > 20 { r = "motion"; lb = "spd" }
                else if z.ty.hasSuffix("Vector3") { r = "pos"; lb = "pos" }
            } else if z.ty == "System.Single", let x = Double(z.lv), x > 1, x <= 1000 {
                r = "cst"; lb = "maxHP"
            } else if z.ty == "System.String" {
                lb = "name"
            }
            var e: [String: Any] = ["c": p[0], "f": p[1], "n": z.n, "up": z.up, "dn": z.dn, "r": r, "ty": z.ty, "v0": z.fv, "v1": z.lv]
            if z.up > 0 && z.dn == 0 { e["dir"] = "up" }
            else if z.dn > 0 && z.up == 0 { e["dir"] = "dn" }
            else if z.up > 0 && z.dn > 0 { e["dir"] = "both" }
            if !z.mn.isInfinite { e["mn"] = z.mn }
            if !z.mx.isInfinite { e["mx"] = z.mx }
            if !lb.isEmpty { e["l"] = lb }
            rk.append(e)
            let nm = p[1].split(separator: " ", maxSplits: 1).dropFirst().first.map(String.init) ?? ""
            if !lb.isEmpty, r != "static", nm.unicodeScalars.contains(where: { $0.value > 127 }) { dm[p[0], default: [:]][p[1]] = lb }
        }
        var old = IlLv.map()
        for (c, m) in dm {
            for (f, l) in m where IlDo.put(c, f, l, 0.6 + min(0.3, Double(sts[c + "|" + f]?.n ?? 0) / 300), "live") { old[c, default: [:]][f] = l }
        }
        if let x = try? JSONSerialization.data(withJSONObject: old, options: [.prettyPrinted, .sortedKeys]) {
            try? x.write(to: FlMg.sh.dir.appendingPathComponent("deobfuscation_map.json"))
        }
        IlDo.sav()
        let s: [String: Any] = ["dur": du, "chg": chg, "ticks": tk, "top": Array(rk.prefix(60)), "map": dm, "file": wr?.path ?? ""]
        if let x = try? JSONSerialization.data(withJSONObject: s, options: [.prettyPrinted, .withoutEscapingSlashes]) {
            try? x.write(to: FlMg.sh.dir.appendingPathComponent("il2live_sum_\(Ut.stp()).json"))
        }
        wr = nil
        NotificationCenter.default.post(name: .rcc, object: nil)
        return s
    }
    static func map() -> [String: [String: String]] {
        let u = FlMg.sh.dir.appendingPathComponent("deobfuscation_map.json")
        guard let d = try? Data(contentsOf: u), let o = try? JSONSerialization.jsonObject(with: d) as? [String: [String: String]] else { return [:] }
        return o
    }
}
