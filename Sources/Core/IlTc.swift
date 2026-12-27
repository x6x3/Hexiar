import Foundation
final class IlTc {
    static let sh = IlTc()
    struct Ev {
        var t: Double
        var ns: UInt64
        var c: String
        var m: String
        var th: UInt
        var lb: Int
        var a: [String]
        var r: String?
        var us: UInt64
        var bt: [String]
        var tid: UInt64 = 0
    }
    struct Fa {
        var c: String
        var f: String
        var k: Int
        var s: Int
    }
    struct Fs {
        var n = 0
        var sm = 0.0
        var lb = [Int](repeating: 0, count: 8)
        var ty = ""
        var up = 0
        var dn = 0
    }
    private let lk = NSLock()
    private var hk: [Int32: (sg: Sg, tag: String)] = [:]
    private var cur: UInt64 = 0
    private var rg: [Ev] = []
    private var tm: DispatchSourceTimer?
    private let q = DispatchQueue(label: "il.tc", qos: .utility)
    private var bf = [trev](repeating: trev(), count: 2048)
    private var ow: IlWr?
    private var lbS = 0.0
    private var lbT = [Double](repeating: 0, count: 8)
    private var mc = [[String: Int]](repeating: [:], count: 8)
    private var fs: [String: Fs] = [:]
    private var co: [String: [String: Int]] = [:]
    private var rp: [String: (n: Int, dir: String, tg: String, la: [String])] = [:]
    private var fa: [String: Fa] = [:]
    private var ft: [String: [UInt64: Int]] = [:]
    private var fb: [String: [String]] = [:]
    private var fq: [String: Double] = [:]
    private var ld: UInt64 = 0
    private var lsg: [Int32: (String, UInt64)] = [:]
    private(set) var dup = 0
    private var tot = 0
    private let dl = NSLock()
    private(set) var on = false
    private(set) var lb = 0
    var cnt: Int { lk.lock(); defer { lk.unlock() }; return tot }
    var nh: Int { lk.lock(); defer { lk.unlock() }; return hk.count }
    var sy: [UInt: String] = [:]
    private func put(_ d: [String: Any]) {
        guard let x = try? JSONSerialization.data(withJSONObject: d, options: [.withoutEscapingSlashes]) else { return }
        if IlLv.sh.on, let w = IlLv.sh.wrr { w.add(x); return }
        if ow == nil { ow = IlWr(FlMg.sh.dir.appendingPathComponent("il2trace_\(Ut.stp()).jsonl")) }
        ow?.add(x)
    }
    func arm(_ ps: [String], _ rpc: Bool = false) -> String {
        guard ixld(), i2dm() != nil else { return "IL2CPP not ready" }
        let mx = Cfg.sh.tmx
        let cap = UInt32(Cfg.sh.tcp)
        var ni = 0, sk = 0, er = ""
        let loc = IlLc.sh.cn
        let rn: Set<String> = ["RPC", "RpcSecure", "OpRaiseEvent", "RaiseEvent", "CallRpc", "ExecuteRpc", "ExecuteRPC"]
        let cl = rpc ? IlCx.sh.mat(["PhotonView", "PhotonNetwork", "NetworkingPeer", "LoadBalancingClient", "PhotonHandler"]) : IlCx.sh.mat(ps)
        let wfa = !rpc && Cfg.sh.dFa
        IlPf.sh.tm("arm") {
            outer: for e in cl {
                let ms = IlMt.get(e.fu, e.k, nil, -1)
                var am = [String: Fa]()
                if wfa, let d = Ut.gd(nil as [String: Any]?, { ixcs(e.k, 0) as? [String: Any] }) {
                    var fn = [Int: String]()
                    for f in d["fl"] as? [[Any]] ?? [] { if f.count == 5, let o = f[0] as? Int, let n = f[1] as? String, let g = f[4] as? Int, g & 0x10 == 0 { fn[o] = n } }
                    for a in d["ac"] as? [[Any]] ?? [] {
                        guard a.count == 4, let pn = a[0] as? String, let o = a[1] as? Int, let kd = a[3] as? Int else { continue }
                        am[(kd == 1 ? "get_" : "set_") + pn] = Fa(c: e.nm, f: "+\(o) " + (fn[o] ?? pn), k: kd, s: a[2] as? Int ?? 4)
                    }
                }
                let mul = rpc ? false : ixfi(e.k, 3).count > 1
                for g in ms {
                    if nh >= mx { break outer }
                    if rpc { if !rn.contains(g.n) { continue } }
                    else {
                        if g.ab || g.gn || g.rk == 3 || g.a == 0 || IlMt.skp.contains(g.n) { sk += 1; continue }
                        if !Cfg.sh.tga && (g.n.hasPrefix("get_") || g.n.hasPrefix("set_")) && (am[g.n] == nil || !IlTc.big(g.a)) { continue }
                    }
                    if g.ab || g.gn || g.rk == 3 || g.a == 0 { sk += 1; continue }
                    guard trh_safe(UInt64(g.a)) != 0 else { sk += 1; continue }
                    let s = trh_add(UInt64(g.a), g.rk == 2 ? 1 : 0)
                    if s == -2 { er = "MSHookFunction missing"; break outer }
                    if s < 0 { sk += 1; continue }
                    let lf: Int32 = (!rpc && !g.st && !Cfg.sh.ila && !loc.isEmpty && mul) ? 1 : 0
                    trh_on(s, 1)
                    trh_flt(s, rpc ? 0 : lf, cap)
                    lk.lock()
                    hk[s] = (g, rpc ? "rpc" : "m")
                    if let x = am[g.n] { fa[e.nm + "." + g.n] = x }
                    lk.unlock()
                    ni += 1
                }
            }
        }
        if Cfg.sh.rin, let p = dlsym(UnsafeMutableRawPointer(bitPattern: -2), "il2cpp_runtime_invoke") {
            _ = TrIn.sh.hka(UInt(bitPattern: p), "il2cpp_runtime_invoke")
        }
        return er.isEmpty ? "hooked \(ni), skipped \(sk)" : er
    }
    func sta() {
        guard !on else { return }
        on = true
        lk.lock()
        cur = trh_hd()
        rg.removeAll(); mc = [[String: Int]](repeating: [:], count: 8); fs.removeAll(); co.removeAll(); rp.removeAll(); tot = 0; ld = 0
        ft.removeAll(); fb.removeAll(); fq.removeAll(); lsg.removeAll(); dup = 0
        lbT = [Double](repeating: 0, count: 8)
        lb = 0
        lk.unlock()
        if !IlLv.sh.on { Clk.rst() }
        lbS = Clk.now
        let t = DispatchSource.makeTimerSource(queue: q)
        t.schedule(deadline: .now() + 0.02, repeating: 0.025, leeway: .milliseconds(5))
        t.setEventHandler { [weak self] in self?.drn(true) }
        t.resume()
        tm = t
        IlLc.sh.beg()
        NotificationCenter.default.post(name: .rcc, object: nil)
    }
    static func big(_ a: UInt) -> Bool {
        guard let p = UnsafePointer<UInt32>(bitPattern: a) else { return false }
        for i in 0..<5 where p[i] == 0xD65F03C0 { return false }
        return true
    }
    func slb(_ l: Int) {
        let n = Clk.now
        lk.lock()
        lbT[lb] += n - lbS
        lbS = n
        lb = max(0, min(7, l))
        lk.unlock()
        TrIn.sh.slb(UInt32(lb))
    }
    func drn(_ force: Bool = false) {
        guard on else { return }
        if !force && trn() &- ld < 12_000_000 { return }
        dl.lock()
        defer { dl.unlock() }
        ld = trn()
        while true {
            let hd = trh_hd()
            if hd < cur { cur = 0 }
            let n = Int(trh_evs(cur, &bf, 2048))
            if n == 0 { break }
            lk.lock(); let hs = hk; let l = lb; lk.unlock()
            for i in 0..<n {
                let e = bf[i]
                cur = max(cur, e.seq)
                guard let h = hs[Int32(e.hk)] else { continue }
                let x = withUnsafeBytes(of: e.x) { Array($0.bindMemory(to: UInt64.self)) }
                let f = withUnsafeBytes(of: e.d) { Array($0.bindMemory(to: Double.self)) }
                let bt = withUnsafeBytes(of: e.bt) { Array($0.bindMemory(to: UInt64.self)) }.filter { $0 != 0 }
                let dc = IlMt.dec(h.sg, x, f, e.ret, e.rd)
                if h.tag != "rpc" {
                    let sg = dc.a.joined(separator: "|") + "~" + (dc.r ?? "") + "~" + String(x[0])
                    if let p = lsg[Int32(e.hk)], p.0 == sg, e.ts &- p.1 < 100_000_000 {
                        dup += 1
                        lk.lock(); mc[l][h.sg.c + "." + h.sg.n, default: 0] += 1; tot += 1; lk.unlock()
                        continue
                    }
                    lsg[Int32(e.hk)] = (sg, e.ts)
                }
                let v = Ev(t: Clk.sec(e.ts), ns: e.ts, c: h.sg.c, m: h.sg.n, th: h.sg.st ? 0 : UInt(x[0]), lb: l, a: dc.a, r: dc.r, us: e.dur / 1000, bt: bt.prefix(3).map { sym(UInt($0)) }, tid: e.tid)
                lk.lock()
                rg.append(v)
                if rg.count > 700 { rg.removeFirst(200) }
                tot += 1
                mc[l][h.sg.c + "." + h.sg.n, default: 0] += 1
                if h.tag == "rpc" { rpt(h.sg, v) }
                if let x = fa[h.sg.c + "." + h.sg.n] {
                    let k = x.c + "|" + x.f + (x.k == 1 ? "|r" : "|w")
                    if ft[k]?.count ?? 0 < 12 || ft[k]?[v.tid] != nil { ft[k, default: [:]][v.tid, default: 0] += 1 }
                    if fb[k] == nil { fb[k] = v.bt }
                    fq[k] = v.t
                }
                lk.unlock()
                var d: [String: Any] = ["t": v.t, "k": h.tag, "c": v.c, "m": v.m, "a": v.a, "us": v.us, "l": TrIn.lbn[l]]
                if v.th != 0 { d["o"] = Ut.hex(v.th) }
                d["tid"] = v.tid
                d["ts"] = v.ns
                if let r = v.r { d["r"] = r }
                if !v.bt.isEmpty { d["bt"] = v.bt }
                put(d)
            }
            if n < 2048 { break }
        }
    }
    private func rpt(_ g: Sg, _ v: Ev) {
        var nm = g.n
        var tg = ""
        let ob = g.n == "RPC" || g.n == "RpcSecure" || g.n.hasPrefix("Op") || g.n.hasPrefix("Raise")
        if (g.n == "RPC" || g.n == "RpcSecure"), let s = v.a.first { nm = s.replacingOccurrences(of: "\"", with: ""); tg = v.a.count > 1 ? v.a[1] : "" }
        else if g.n.hasPrefix("Op") || g.n.hasPrefix("Raise") { tg = v.a.first ?? "" }
        let k = (ob ? "out " : "in ") + g.c + "." + nm
        var z = rp[k] ?? (0, ob ? "out" : "in", tg, [])
        z.n += 1
        z.la = Array(v.a.prefix(6))
        rp[k] = z
    }
    func sym(_ a: UInt) -> String {
        let b = UInt(i2bs())
        lk.lock(); let s = sy; lk.unlock()
        if b != 0, a >= b, let m = s[a - b] { return m }
        return TrIn.sh.ad(UInt64(a))
    }
    func stb() {
        lk.lock()
        if !sy.isEmpty { lk.unlock(); return }
        lk.unlock()
        var o = [UInt: String]()
        let b = UInt(i2bs())
        IlPf.sh.tm("symtab") {
            for e in IlCx.sh.lst() {
                for x in Ut.gd([Any](), { ixmt(e.k) }) {
                    guard let r = x as? [Any], r.count == 2, let n = r[0] as? String, let a = (r[1] as? NSNumber)?.uint64Value, UInt(a) > b else { continue }
                    o[UInt(a) - b] = e.nm + "." + n
                }
            }
        }
        lk.lock(); sy = o; lk.unlock()
    }
    func rec(_ n: Int) -> [Ev] { lk.lock(); defer { lk.unlock() }; return Array(rg.suffix(n)) }
    func fch(_ cl: String, _ key: String, _ ty: String, _ old: String, _ nw: String, _ ns: UInt64) -> [String] {
        guard on else { return [] }
        drn()
        let w: UInt64 = 150_000_000
        lk.lock(); defer { lk.unlock() }
        var ms = [String]()
        for v in rg.reversed() {
            if v.ns > ns + 20_000_000 { continue }
            if v.ns + w < ns { break }
            let n = v.c + "." + v.m
            if !ms.contains(n) { ms.append(n) }
            if ms.count >= 6 { break }
        }
        let fk = cl + "|" + key
        var z = fs[fk] ?? Fs()
        z.ty = ty
        z.n += 1
        z.lb[lb] += 1
        if let a = Double(old), let b = Double(nw) { z.sm += b - a; if b > a { z.up += 1 } else { z.dn += 1 } }
        fs[fk] = z
        for m in ms { co[fk, default: [:]][m, default: 0] += 1 }
        return ms
    }
    func stp() -> [String: Any] {
        guard on else { return [:] }
        drn(true)
        on = false
        tm?.cancel(); tm = nil
        q.sync {}
        lk.lock()
        lbT[lb] += Clk.now - lbS
        lk.unlock()
        for s in hk.keys { trh_on(s, 0) }
        stb()
        let rd = rdb()
        lk.lock()
        var hs = [[String: Any]]()
        var fx = [String: [String: Any]]()
        for (s, h) in hk {
            hs.append(["sig": IlMt.sig(h.sg), "rva": Ut.hex(h.sg.a &- UInt(i2bs())), "va": Ut.hex(h.sg.a), "calls": trh_cnt(s), "tag": h.tag])
            guard let x = fa[h.sg.c + "." + h.sg.n] else { continue }
            let id = x.c + "|" + x.f
            let r = x.k == 1
            var e = fx[id] ?? ["c": x.c, "f": x.f, "size": x.s]
            e[r ? "reads" : "writes"] = Int(trh_cnt(s))
            let k = id + (r ? "|r" : "|w")
            if let t = ft[k] { e[r ? "readTids" : "writeTids"] = t.sorted { $0.value > $1.value }.map { ["tid": $0.key, "n": $0.value] } }
            if let b = fb[k] { e[r ? "readStack" : "writeStack"] = b }
            if let t = fq[k] { e[r ? "lastRead" : "lastWrite"] = t }
            e["via"] = "accessor"
            fx[id] = e
        }
        let rr = rp.map { ["rpc": $0.key, "n": $0.value.n, "dir": $0.value.dir, "target": $0.value.tg, "args": $0.value.la] as [String: Any] }.sorted { ($0["n"] as? Int ?? 0) > ($1["n"] as? Int ?? 0) }
        let ph = (0..<8).filter { lbT[$0] > 0.05 }.map { i -> [String: Any] in
            ["phase": TrIn.lbn[i], "sec": (lbT[i] * 100).rounded() / 100, "top": mc[i].sorted { $0.value > $1.value }.prefix(15).map { ["m": $0.key, "n": $0.value] }]
        }
        let fav = fx.values.sorted { (($0["reads"] as? Int ?? 0) + ($0["writes"] as? Int ?? 0)) > (($1["reads"] as? Int ?? 0) + ($1["writes"] as? Int ?? 0)) }
        let o: [String: Any] = ["fieldAccess": Array(fav.prefix(400)), "events": tot, "dupSkipped": dup, "hooks": hs.sorted { ($0["calls"] as? UInt64 ?? 0) > ($1["calls"] as? UInt64 ?? 0) }, "rpc": rr, "phases": ph, "readable": rd]
        lk.unlock()
        ow?.end(); ow = nil
        let u = FlMg.sh.dir
        if let x = try? JSONSerialization.data(withJSONObject: o, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]) { try? x.write(to: u.appendingPathComponent("il2trace_sum_\(Ut.stp()).json")) }
        if !rd.isEmpty { FlMg.sh.save(pfx: "il2trace_read", cont: rd.joined(separator: "\n"), ext: "txt") }
        IlLc.sh.fin()
        NotificationCenter.default.post(name: .rcc, object: nil)
        return o
    }
    func una() {
        lk.lock()
        for s in hk.keys { trh_on(s, 0) }
        hk.removeAll()
        lk.unlock()
    }
    func rdb() -> [String] {
        lk.lock(); defer { lk.unlock() }
        var o = [String]()
        for (fk, z) in fs.sorted(by: { $0.value.n > $1.value.n }) where z.n >= 2 {
            let p = fk.split(separator: "|", maxSplits: 1).map(String.init)
            guard p.count == 2 else { continue }
            let ph = (0..<8).filter { z.lb[$0] > 0 }.map { TrIn.lbn[$0] + " x" + String(z.lb[$0]) }.joined(separator: ", ")
            let dr = z.up > z.dn ? "increases" : (z.dn > z.up ? "decreases" : "changes")
            var s = "\(p[0]) field \(p[1]) (\(z.ty)) \(dr) \(z.n)x, net \((z.sm * 100).rounded() / 100), phases: \(ph)"
            if let t = co[fk]?.max(by: { $0.value < $1.value }) {
                let cf = Double(t.value) / Double(z.n)
                s += "; after \(t.key) in \(t.value)/\(z.n) changes (conf \(Int(cf * 100))%)"
            }
            o.append(s)
        }
        let idl = Double(max(lbT[0], 0.5))
        for l in 1..<8 where lbT[l] > 0.5 {
            var rs = [(String, Double)]()
            for (m, c) in mc[l] {
                let a = Double(c) / lbT[l], b = Double(mc[0][m] ?? 0) / idl
                if a > b * 2 + 0.2 { rs.append((m, a)) }
            }
            if rs.isEmpty { continue }
            o.append("Phase \(TrIn.lbn[l]): hot vs idle -> " + rs.sorted { $0.1 > $1.1 }.prefix(10).map { "\($0.0) \(String(format: "%.1f", $0.1))/s" }.joined(separator: ", "))
        }
        return o
    }
}
