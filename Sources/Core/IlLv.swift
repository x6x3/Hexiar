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
        var hz: [UInt8] = []
        var lv: [String: String] = [:]
        var lo = 0
        var sp = 0
        var tk = Int.random(in: 0..<60)
        var dd = 0
        var sd = false
        init(_ a: UInt, _ c: String) { self.a = a; cn = c }
    }
    private(set) var on = false
    private(set) var chg = 0
    private(set) var drp = 0
    var lt: Bool {
        get { UserDefaults.standard.object(forKey: "ilLight") as? Bool ?? true }
        set { UserDefaults.standard.set(newValue, forKey: "ilLight") }
    }
    private var t0 = Date()
    private var w0 = 0.0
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
    private var acc: [(String, UInt)] = []
    private var zc: [String: Int] = [:]
    private var fi = 0
    private var cyc = 0
    private var cur = 0
    private var tb = 0
    private var tw = 0.0
    private var fc = 0
    private let lk = NSLock()
    private let bf = UnsafeMutableRawPointer.allocate(byteCount: 16384, alignment: 16)
    func die() {
        on = false
        tm?.setEventHandler {}; tm?.cancel(); tm = nil
        fm?.setEventHandler {}; fm?.cancel(); fm = nil
        fw?.setEventHandler {}; fw?.cancel(); fw = nil
        wr?.fsh()
        IlLc.sh.fin()
    }
    var dur: TimeInterval { on ? Clk.now : 0 }
    var cps: Double { on ? Double(chg) / max(Clk.now, 0.5) : 0 }
    func sta() {
        guard !on, ixld(), i2dm() != nil else { return }
        on = true
        chg = 0; tk = 0; drp = 0; fi = 0; cyc = 0; cur = 0; fc = 0; tb = 0; tw = 0
        lgt = lt
        t0 = Date()
        w0 = t0.timeIntervalSince1970
        if !IlTc.sh.on { Clk.rst() }
        IlLc.sh.beg()
        sts.removeAll(); ob.removeAll(); acc.removeAll(); zc.removeAll(); nw = nil
        lk.lock(); ks.removeAll(); lk.unlock()
        wr = IlWr(FlMg.sh.dir.appendingPathComponent("il2live_\(Ut.stp()).jsonl"))
        q.async { [weak self] in
            let th = i2at()
            defer { i2dt(th) }
            var o = [(String, UnsafeRawPointer)]()
            for t in IlSn.tgs() { if let e = IlCx.sh.ent(t) { o.append((t, e.k)) } }
            guard let self = self else { return }
            self.lk.lock(); self.ks = o; self.lk.unlock()
        }
        let f = DispatchSource.makeTimerSource(queue: .main)
        f.schedule(deadline: .now() + 0.3, repeating: 0.2, leeway: .milliseconds(30))
        f.setEventHandler { [weak self] in self?.fnd() }
        f.resume()
        fm = f
        let h = DispatchSource.makeTimerSource(queue: q)
        let iv = lgt ? 0.05 : 0.02
        h.schedule(deadline: .now() + 0.3, repeating: iv, leeway: .milliseconds(lgt ? 5 : 2))
        h.setEventHandler { [weak self] in self?.tic() }
        h.resume()
        tm = h
        let w = DispatchSource.makeTimerSource(queue: q)
        w.schedule(deadline: .now() + 0.5, repeating: 0.5, leeway: .milliseconds(50))
        w.setEventHandler { [weak self] in self?.pul() }
        w.resume()
        fw = w
        Ut.mp(.rcc)
    }
    func rfn() {
        zc.removeAll()
        fi = 0
    }
    func syn() { wr?.syn() }
    private func pux() {
        guard on else { return }
        wr?.fsh()
        fc += 1
        if fc % 40 == 0 { liv() }
    }
    private func fnd() {
        guard on else { return }
        lk.lock(); let ls = ks; lk.unlock()
        if ls.isEmpty { return }
        if fi >= ls.count {
            fi = 0
            cyc += 1
        }
        let (n, k) = ls[fi]
        fi += 1
        let skp = (zc[n] ?? 0) >= 2 && cyc % 4 != 0
        if !skp {
            let lo = !Cfg.sh.ila && IlLc.sh.adr != 0
            let rs = IlLc.sh.rs
            let ps = (Ut.gd([Any]()) { ixfi(k, lo ? 24 : 12) as [Any] }).compactMap { ($0 as? NSNumber).map { UInt(truncating: $0) } }
            zc[n] = ps.isEmpty ? (zc[n] ?? 0) + 1 : 0
            if !lo { for a in ps { acc.append((n, a)) } }
            else if n == IlLc.sh.cn.split(separator: ".").last.map(String.init) { acc.append((n, IlLc.sh.adr)) }
            else {
                let hit = ps.filter { rs.contains($0) }
                for a in (hit.isEmpty ? Array(ps.prefix(1)) : hit) { acc.append((n, a)) }
            }
        }
        if fi >= ls.count {
            lk.lock(); nw = acc; lk.unlock()
            acc = []
            if cyc == 0 { fm?.schedule(deadline: .now() + 0.4, repeating: lgt ? 0.4 : 0.25, leeway: .milliseconds(50)) }
        }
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
    private func esc(_ s: String) -> String {
        var o = ""
        o.reserveCapacity(s.utf8.count + 2)
        for c in s.unicodeScalars {
            switch c.value {
            case 34: o += "\\\""
            case 92: o += "\\\\"
            case 0..<32: o += String(format: "\\u%04x", c.value)
            default: o.unicodeScalars.append(c)
            }
        }
        return o
    }
    private func tok() -> Bool {
        let n = Clk.now
        if n - tw >= 1 { tw = n; tb = 900 }
        if tb <= 0 { drp += 1; return false }
        tb -= 1
        return true
    }
    private func rec(_ o: Ob, _ k: String, _ ty: String, _ old: String?, _ s: String, _ el: Double, _ hot: Bool) {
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
            if (!hot || z.n % 16 == 0) && tok() {
                var ms = [String]()
                if !hot { ms = IlTc.sh.fch(o.cn, k, ty, p, s, trn()) }
                var l = "{\"t\":\(el),\"w\":\((((w0 + el) * 1000).rounded() / 1000)),\"k\":\"f\",\"c\":\"\(esc(o.cn))\",\"o\":\"0x\(String(o.a, radix: 16))\",\"f\":\"\(esc(k))\",\"a\":\"\(esc(p))\",\"b\":\"\(esc(s))\""
                if hot { l += ",\"hot\":true" }
                if !ms.isEmpty { l += ",\"m\":[" + ms.map { "\"" + esc($0) + "\"" }.joined(separator: ",") + "]" }
                l += "}"
                wr?.add(Data(l.utf8))
            }
        }
        sts[sk] = z
    }
    private func bld(_ o: Ob, _ el: Double) {
        guard let p = UnsafeMutableRawPointer(bitPattern: o.a), ixok(UnsafeRawPointer(p)) != nil else { o.dd = 99; return }
        let sn = Ut.gd([String: Any]()) { ixsn(p) as? [String: Any] ?? [:] }
        guard let f = sn["fields"] as? [String: Any], !f.isEmpty else { o.dd += 1; return }
        var pl = [(k: String, o: Int, t: UInt8)]()
        for (k, v) in f {
            guard let d = v as? [String: Any] else { continue }
            let s = "\(d["v"] ?? "")"
            let t = d["t"] as? String ?? ""
            let of = IlLv.off(k) ?? -1
            var c: UInt8 = 9
            if t == "System.Single" { c = 0 } else if t == "System.Int32" { c = 1 } else if t == "System.Boolean" { c = 2 } else if t == "System.Int64" { c = 3 }
            let old = o.sd ? o.lv[k] : nil
            o.lv[k] = s
            rec(o, k, t, old, s, el, false)
            if c != 9 && of >= 0 { pl.append((k, of, c)) }
        }
        o.sd = true
        pl.sort { $0.o < $1.o }
        let same = pl.count == o.pl.count && zip(pl, o.pl).allSatisfy { $0.k == $1.k }
        if !same {
            o.pl = pl
            o.lw = [UInt32](repeating: 0xFFFF_FFFF, count: pl.count)
            o.fl = [Int](repeating: 0, count: pl.count)
            o.hz = [UInt8](repeating: 0, count: pl.count)
        }
        for (i, e) in o.pl.enumerated() { if let v = o.lv[e.k] { o.lw[i] = IlLv.raw(e.t, v) } }
        if o.pl.isEmpty { return }
        o.lo = o.pl.map { $0.o }.min() ?? 0
        guard let mx = o.pl.max(by: { $0.o < $1.o }) else { return }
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
        autoreleasepool { tcx() }
    }
    private func pul() {
        autoreleasepool { pux() }
    }
    private func tcx() {
        guard on else { return }
        tk = (tk &+ 1) & 0x3FFF_FFFF
        lk.lock()
        let n = nw
        nw = nil
        lk.unlock()
        if let n = n {
            let al = Set(n.map { $0.1 })
            ob = ob.filter { al.contains($0.a) && $0.dd < 6 }
            var ex = Set(ob.map { $0.a })
            for (c, a) in n where ex.insert(a).inserted { ob.append(Ob(a, c)) }
            if ob.count > 1500 { ob.removeLast(ob.count - 1500) }
        }
        if ob.isEmpty { return }
        let el = Clk.now
        let wl = lgt ? 20 : 100
        let t0 = trn()
        let bud: UInt64 = lgt ? 4_000_000 : 8_000_000
        let tot = ob.count
        if cur >= tot { cur = 0 }
        var idx = cur
        var cnt = 0
        var dead = false
        while cnt < tot {
            let o = ob[idx]
            idx += 1
            if idx >= tot { idx = 0 }
            cnt += 1
            if o.dd >= 6 { dead = true; continue }
            o.tk = (o.tk &+ 1) & 0x3FFF_FFFF
            if o.pl.isEmpty || o.tk % (lgt ? 200 : 100) == 0 {
                bld(o, el)
                if o.pl.isEmpty || o.dd >= 6 { continue }
            }
            if o.sp <= 0 || o.sp > 16384 { continue }
            if !rdb(o.a, o.lo, o.sp, bf) { o.dd += 1; continue }
            o.dd = 0
            let nn = min(o.pl.count, o.lw.count, o.fl.count, o.hz.count)
            for i in 0..<nn {
                let e = o.pl[i]
                if o.fl[i] > wl && (o.tk + i) % 5 != 0 { continue }
                let b = e.o - o.lo
                var w: UInt32 = 0
                if b >= 0 && b + 4 <= o.sp { w = bf.loadUnaligned(fromByteOffset: b, as: UInt32.self) } else { continue }
                if e.t == 2 { w &= 255 }
                let pw = o.lw[i]
                if w == pw {
                    o.fl[i] = min(o.fl[i] &+ 1, 1_000_000)
                    if o.hz[i] > 0 && o.fl[i] > 2 { o.hz[i] = 0 }
                    continue
                }
                let stk = o.fl[i] <= 1
                o.fl[i] = 0
                o.lw[i] = w
                o.hz[i] = stk ? (o.hz[i] >= 255 ? 255 : o.hz[i] &+ 1) : 0
                let ty: String
                switch e.t {
                case 0: ty = "System.Single"
                case 1: ty = "System.Int32"
                case 3: ty = "System.Int64"
                default: ty = "System.Boolean"
                }
                rec(o, e.k, ty, fmt(e.t, pw), fmt(e.t, w), el, o.hz[i] > 4)
            }
            if cnt & 7 == 0 && trn() &- t0 > bud { break }
        }
        cur = idx
        if dead { ob.removeAll { $0.dd >= 6 } ; cur = 0 }
    }
    private static func off(_ k: String) -> Int? {
        Int(k.dropFirst().split(separator: " ").first ?? "")
    }
    private func cls(_ sk: String, _ z: St, _ fl: [String: Set<Int>]) -> (String, String, Double) {
        let p = sk.split(separator: "|", maxSplits: 1).map(String.init)
        let o = p.count == 2 ? (IlLv.off(p[1]) ?? -1) : -1
        let c = p.first ?? ""
        var r = z.n == 0 ? "static" : "dyn"
        var lb = ""
        var cf = 0.0
        if z.n > 0 {
            if z.ty == "System.Single" && z.dn > 0 && z.f0 > 1 && z.mx <= 1000 && z.dn >= z.up { r = "hp"; lb = "curHP"; cf = 0.55 }
            else if z.ty == "System.Single", let l = fl[c], l.contains(o + 4), l.contains(o + 8) { r = "pos"; lb = "pos"; cf = 0.75 }
            else if z.ty == "System.Single", let l = fl[c], l.contains(o - 4), l.contains(o - 8) { r = "pos"; lb = "pos"; cf = 0.7 }
            else if z.ty == "System.Boolean" { r = "flag"; lb = z.fv == "0" ? "isDead" : "isAlive"; cf = 0.35 }
            else if z.ty == "System.Int32" && z.dn > 0 && z.dn >= z.up { r = "cnt"; lb = "ammo"; cf = 0.5 }
            else if z.ty == "System.Int32" && z.up > 3 && z.dn == 0 { r = "xp"; lb = "xp"; cf = 0.5 }
            else if z.ty == "System.Int32" && z.up > 3 && z.dn > 0 && z.up > z.dn * 2 { r = "gold"; lb = "coin"; cf = 0.5 }
            else if z.ty == "System.Int32" && z.up > 0 && z.dn > 0 { r = "cur"; lb = "currency"; cf = 0.4 }
            else if z.ty == "System.Single" && z.n > 20 { r = "motion"; lb = "spd"; cf = 0.35 }
            else if z.ty.hasSuffix("Vector3") { r = "pos"; lb = "pos"; cf = 0.6 }
        } else if z.ty == "System.Single", let x = Double(z.lv), x > 1, x <= 1000 {
            r = "cst"; lb = "maxHP"; cf = 0.3
        } else if z.ty == "System.String" {
            lb = "name"; cf = 0.2
        }
        return (r, lb, lb.isEmpty ? 0 : min(0.9, cf + min(0.3, Double(z.n) / 300)))
    }
    private func fls() -> [String: Set<Int>] {
        var fl = [String: Set<Int>]()
        for (sk, z) in sts where z.n > 3 && z.ty == "System.Single" {
            let p = sk.split(separator: "|", maxSplits: 1).map(String.init)
            if p.count == 2, let o = IlLv.off(p[1]) { fl[p[0], default: []].insert(o) }
        }
        return fl
    }
    private func liv() {
        guard on else { return }
        let fl = fls()
        var any = false
        for (sk, z) in sts where z.n > 2 {
            let p = sk.split(separator: "|", maxSplits: 1).map(String.init)
            guard p.count == 2, p[1].split(separator: " ", maxSplits: 1).dropFirst().first.map({ IlDo.obf(String($0)) }) == true else { continue }
            let (r, lb, cf) = cls(sk, z, fl)
            if !lb.isEmpty, r != "static", IlDo.put(p[0], p[1], lb, cf, "live") { any = true }
        }
        if any { IlDo.sav() }
    }
    func stp() -> [String: Any] {
        guard on else { return [:] }
        on = false
        tm?.setEventHandler {}; tm?.cancel(); tm = nil
        fm?.setEventHandler {}; fm?.cancel(); fm = nil
        fw?.setEventHandler {}; fw?.cancel(); fw = nil
        q.sync {}
        wr?.end()
        let du = Date().timeIntervalSince(t0)
        let fl = fls()
        var rk = [[String: Any]]()
        var dm = [String: [String: String]]()
        var dc = [String: Double]()
        for (sk, z) in sts.sorted(by: { $0.value.n > $1.value.n }) {
            let p = sk.split(separator: "|", maxSplits: 1).map(String.init)
            guard p.count == 2 else { continue }
            let (r, lb, cf) = cls(sk, z, fl)
            var e: [String: Any] = ["c": p[0], "f": p[1], "n": z.n, "up": z.up, "dn": z.dn, "r": r, "ty": z.ty, "v0": z.fv, "v1": z.lv]
            if z.up > 0 && z.dn == 0 { e["dir"] = "up" }
            else if z.dn > 0 && z.up == 0 { e["dir"] = "dn" }
            else if z.up > 0 && z.dn > 0 { e["dir"] = "both" }
            if !z.mn.isInfinite { e["mn"] = z.mn }
            if !z.mx.isInfinite { e["mx"] = z.mx }
            if !lb.isEmpty { e["l"] = lb; e["cf"] = (cf * 100).rounded() / 100 }
            rk.append(e)
            let nm = p[1].split(separator: " ", maxSplits: 1).dropFirst().first.map(String.init) ?? ""
            if !lb.isEmpty, r != "static", IlDo.obf(nm) { dm[p[0], default: [:]][p[1]] = lb; dc[sk] = cf }
        }
        var old = IlLv.map()
        for (c, m) in dm {
            for (f, l) in m {
                let cf = dc[c + "|" + f] ?? 0.3
                if IlDo.put(c, f, l, cf, "live"), cf >= 0.5 { old[c, default: [:]][f] = l }
            }
        }
        if let x = try? JSONSerialization.data(withJSONObject: old, options: [.prettyPrinted, .sortedKeys]) {
            try? x.write(to: FlMg.sh.dir.appendingPathComponent("deobfuscation_map.json"))
        }
        IlDo.sav()
        let s: [String: Any] = ["dur": du, "chg": chg, "dropped": drp + (wr?.drp ?? 0), "objects": ob.count, "ticks": tk, "top": Array(rk.prefix(60)), "map": dm, "file": wr?.path ?? ""]
        if let x = try? JSONSerialization.data(withJSONObject: s, options: [.prettyPrinted, .withoutEscapingSlashes]) {
            try? x.write(to: FlMg.sh.dir.appendingPathComponent("il2live_sum_\(Ut.stp()).json"))
        }
        wr = nil
        ob.removeAll()
        IlLc.sh.fin()
        Ut.mp(.rcc)
        return s
    }
    static func map() -> [String: [String: String]] {
        let u = FlMg.sh.dir.appendingPathComponent("deobfuscation_map.json")
        guard let d = try? Data(contentsOf: u), let o = try? JSONSerialization.jsonObject(with: d) as? [String: [String: String]] else { return [:] }
        return o
    }
}
