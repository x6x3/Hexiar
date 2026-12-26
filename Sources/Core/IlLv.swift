import Foundation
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
    private(set) var on = false
    private(set) var chg = 0
    private var t0 = Date()
    private var tm: DispatchSourceTimer?
    private var wr: IlWr?
    private var ob: [(String, UInt)] = []
    private var pv: [UInt: [String: String]] = [:]
    private var sts: [String: St] = [:]
    private var tk = 0
    private var ks: [(String, UnsafeRawPointer)] = []
    var dur: TimeInterval { on ? Date().timeIntervalSince(t0) : 0 }
    func sta() {
        guard !on, ixld(), i2dm() != nil else { return }
        on = true
        chg = 0; tk = 0
        t0 = Date()
        pv.removeAll(); sts.removeAll(); ob.removeAll(); ks.removeAll()
        wr = IlWr(FlMg.sh.dir.appendingPathComponent("il2live_\(Ut.stp()).jsonl"))
        let q = DispatchSource.makeTimerSource(queue: .main)
        q.schedule(deadline: .now() + 0.01, repeating: 0.01, leeway: .milliseconds(1))
        q.setEventHandler { [weak self] in self?.tic() }
        q.resume()
        tm = q
        NotificationCenter.default.post(name: .rcc, object: nil)
    }
    private func fnd() {
        var all = [(String, UnsafeRawPointer)]()
        for a in i2as() as? [[String: Any]] ?? [] {
            let n = a["name"] as? String ?? ""
            guard !IlIn.sys(n), let pn = a["img"] as? NSNumber, let im = UnsafeRawPointer(bitPattern: UInt(truncating: pn)) else { continue }
            let cc = i2ic(im)
            for i in 0..<cc { if let k = i2ik(im, i) { all.append((i2kn(k), k)) } }
        }
        var o = [(String, UnsafeRawPointer)]()
        for t in IlSn.tgs() { if let e = all.first(where: { $0.0 == t }) { o.append(e) } }
        ks = o
    }
    private func tic() {
        guard on else { return }
        tk += 1
        if ks.isEmpty && tk == 1 { fnd() }
        if tk % 100 == 1 {
            var o = [(String, UInt)]()
            for (n, k) in ks {
                for p in ixfi(k, 12) { if let x = p as? NSNumber { o.append((n, UInt(truncating: x))) } }
            }
            ob = o
            let al = Set(o.map { $0.1 })
            pv = pv.filter { al.contains($0.key) }
        }
        let el = (Date().timeIntervalSince(t0) * 1000).rounded() / 1000
        for (n, a) in ob {
            guard let p = UnsafeMutableRawPointer(bitPattern: a) else { continue }
            guard let f = ixsn(p)["fields"] as? [String: Any] else { continue }
            var m = [String: String]()
            for (k, v) in f {
                guard let d = v as? [String: Any] else { continue }
                let s = "\(d["v"] ?? "")"
                let t = d["t"] as? String ?? ""
                m[k] = s
                let old = pv[a]?[k]
                let sk = n + "|" + k
                var z = sts[sk] ?? St()
                z.ty = t
                if z.fv.isEmpty { z.fv = s }
                z.lv = s
                if let x = Double(s) {
                    if z.f0.isNaN { z.f0 = x }
                    z.mn = min(z.mn, x); z.mx = max(z.mx, x)
                }
                if let o = old, o != s {
                    chg += 1
                    z.n += 1
                    if let x = Double(s), let y = Double(o) { if x > y { z.up += 1 } else { z.dn += 1 } }
                    let e: [String: Any] = ["t": el, "c": n, "o": String(format: "0x%lx", a), "f": k, "a": o, "b": s]
                    if let x = try? JSONSerialization.data(withJSONObject: e, options: [.withoutEscapingSlashes]) { wr?.add(x) }
                }
                sts[sk] = z
            }
            pv[a] = m
        }
    }
    private static func off(_ k: String) -> Int? {
        Int(k.dropFirst().split(separator: " ").first ?? "")
    }
    func stp() -> [String: Any] {
        guard on else { return [:] }
        on = false
        tm?.cancel(); tm = nil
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
                else if z.ty == "System.Single" && z.n > 20 { r = "motion"; lb = "spd" }
                else if z.ty.hasSuffix("Vector3") { r = "pos"; lb = "pos" }
            } else if z.ty == "System.Single", let x = Double(z.lv), x > 1, x <= 1000 {
                r = "cst"; lb = "maxHP"
            } else if z.ty == "System.String" {
                lb = "name"
            }
            var e: [String: Any] = ["c": p[0], "f": p[1], "n": z.n, "up": z.up, "dn": z.dn, "r": r, "ty": z.ty, "v0": z.fv, "v1": z.lv]
            if !lb.isEmpty { e["l"] = lb }
            rk.append(e)
            let nm = p[1].split(separator: " ", maxSplits: 1).dropFirst().first.map(String.init) ?? ""
            if !lb.isEmpty, r != "static", nm.unicodeScalars.contains(where: { $0.value > 127 }) { dm[p[0], default: [:]][p[1]] = lb }
        }
        var old = IlLv.map()
        for (c, m) in dm { old[c, default: [:]].merge(m) { $1 } }
        if let x = try? JSONSerialization.data(withJSONObject: old, options: [.prettyPrinted, .sortedKeys]) {
            try? x.write(to: FlMg.sh.dir.appendingPathComponent("deobfuscation_map.json"))
        }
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
