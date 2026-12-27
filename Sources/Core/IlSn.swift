import Foundation
enum IlSn {
    static let dflt = ["Player_move_c", "NetworkStartTable", "GameConnect", "PhotonNetwork", "PhotonView", "WeaponSounds",
                        "BattleRoyaleController", "BRPlayerController", "SurvivalController", "ZoneController", "ParachuteController",
                        "LootItem", "PickupItem", "ItemPickup", "BRManager"]
    static let brk = ["BattleRoyale", "Survival", "Parachute", "Zone", "Loot", "PickUp", "Pickup", "ItemDrop"]
    static func tgs() -> [String] {
        let u = Cfg.sh.snc.split(whereSeparator: { $0 == "," || $0 == " " }).map(String.init)
        var o = [String]()
        for x in u + dflt where !o.contains(x) { o.append(x) }
        if ixld() && i2dm() != nil {
            let m = IlCx.sh.mat(brk)
            for e in m.prefix(20) where !o.contains(e.nm) { o.append(e.nm) }
        }
        return o
    }
    static func dmp() -> [String: Any] {
        var o: [String: Any] = ["type": "il2cppDeep", "time": Ut.iso(Date())]
        guard ixld(), i2dm() != nil else { o["ready"] = false; return o }
        let th = i2at()
        sgd_on()
        defer { sgd_off(); i2dt(th) }
        let bs = i2bs()
        ixg().pointee.xt = Cfg.sh.dXt ? 1 : 0
        IlPf.sh.rst()
        var kn = 0
        for a in i2as() as? [[String: Any]] ?? [] {
            if let pn = a["img"] as? NSNumber, let im = UnsafeRawPointer(bitPattern: UInt(truncating: pn)) { kn += i2ic(im) }
        }
        let all = IlCx.sh.lst()
        o["classCount"] = kn
        o["appClassCount"] = all.count
        let ts = tgs()
        var tk = [(String, UnsafeRawPointer)]()
        for t in ts { if let e = IlCx.sh.ent(t) { tk.append((t, e.k)) } }
        var fullC = [[String: Any]]()
        IlPf.sh.tm("targets") { for (_, k) in tk { if let d = Ut.gd([AnyHashable: Any](), { ixcd(k, bs) }) as? [String: Any], !d.isEmpty { fullC.append(d) } } }
        o["targets"] = ts
        o["targetsFound"] = tk.map { $0.0 }
        o["targetClasses"] = fullC
        let ks = Set<AnyHashable>()
        var sng = [[String: Any]]()
        let en = tk.map { $0.1 }
        let pf = Cfg.sh.fPfx
        IlPf.sh.tm("statics") {
            for e in all {
                let k = e.k
                let want = en.contains(k) || pf.contains { e.fu.hasPrefix($0) } || IlIn.pri.contains { e.fu.contains($0) }
                if !want { continue }
                autoreleasepool {
                    for x in Ut.gd([Any](), { ixsg(k, ks) }) { if let d = x as? [String: Any] { sng.append(d) } }
                }
                if sng.count > 4000 { break }
            }
        }
        o["statics"] = sng
        o["singletons"] = sng.filter { ($0["singleton"] as? Bool) == true }
        let rp = IlPf.sh.tm("rpc") { Ut.gd([String: Any]()) { ixrp(6) as? [String: Any] ?? [:] } }
        o["photon"] = rp
        var sn = [[String: Any]]()
        IlPf.sh.tm("snap") {
            for (nm, k) in tk { Ut.onM {
                let ins = Ut.gd([Any](), { ixfi(k, 24) })
                var ds = [[String: Any]]()
                for p in ins {
                    guard let n = p as? NSNumber, let ob = UnsafeMutableRawPointer(bitPattern: UInt(truncating: n)) else { continue }
                    var q = Ut.gd([AnyHashable: Any](), { ixsn(ob) }) as? [String: Any] ?? [:]
                    if let mm = IlLv.map()[nm], var ff = q["fields"] as? [String: Any] {
                        for (k, v) in ff { if let l = mm[k] { ff[k + " [" + l + "]"] = v; ff[k] = nil } }
                        q["fields"] = ff
                    }
                    ds.append(q)
                }
                var e: [String: Any] = ["cls": nm, "count": ins.count, "instances": ds]
                e["fieldRoles"] = cmp(ds)
                var hr = [[String: Any]]()
                for p in ins.prefix(3) {
                    guard let n = p as? NSNumber, let ob = UnsafeMutableRawPointer(bitPattern: UInt(truncating: n)) else { continue }
                    hr.append(["addr": Ut.hex(UInt(truncating: n)), "tree": Ut.gd([Any](), { ixhr(ob) })])
                }
                e["hierarchy"] = hr
                sn.append(e)
            } }
        }
        o["snapshots"] = sn
        o["profile"] = IlPf.sh.rep()
        o["ready"] = true
        return o
    }
    static func cmp(_ ds: [[String: Any]]) -> [[String: Any]] {
        var ks = Set<String>()
        for d in ds { for k in (d["fields"] as? [String: Any] ?? [:]).keys { ks.insert(k) } }
        var o = [[String: Any]]()
        for k in ks.sorted() {
            var vs = [String]()
            var ty = ""
            for d in ds {
                if let f = (d["fields"] as? [String: Any])?[k] as? [String: Any] {
                    ty = f["t"] as? String ?? ty
                    vs.append("\(f["v"] ?? "")")
                }
            }
            let u = Set(vs)
            var r = "const"
            if u.count > 1 {
                r = "varies"
                if ty == "System.Single", let f = vs.compactMap({ Double($0) }) as [Double]?, !f.isEmpty {
                    let mx = f.max() ?? 0, mn = f.min() ?? 0
                    if mn >= 0 && mx <= 10000 && mx > 1 { r = "varies,hp-like" }
                }
                if ty == "System.Boolean" { r = "varies,flag" }
                if ty.hasSuffix("Vector3") { r = "varies,pos-like" }
            }
            o.append(["f": k, "t": ty, "n": u.count, "role": r, "vals": Array(u.prefix(8))])
        }
        return o
    }
}
