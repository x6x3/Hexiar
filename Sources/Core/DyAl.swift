import Foundation
final class DyAl {
    static let sh = DyAl()
    private(set) var on = false
    private(set) var ok = false
    private var t0 = Date()
    private let q = DispatchQueue(label: "dy.al", qos: .utility)
    private var nt = [String]()
    private var arm = ""
    var act: Bool { on && ok }
    func die() {
        on = false
    }
    var st: String {
        guard on else { return "" }
        guard ok else { return "no IL2CPP" }
        return "\(IlTc.sh.nh) hooks  \(IlLv.sh.chg) changes  \(IlWp.sh.all.count) watch"
    }
    private func cls() -> [String] {
        Cfg.sh.tcm.split(whereSeparator: { $0 == "," || $0 == " " }).map(String.init)
    }
    func beg() {
        guard !on else { return }
        on = true; ok = false; nt = []; arm = ""
        t0 = Date()
        q.async { [self] in
            guard ixld(), i2dm() != nil else { nt.append("IL2CPP not found"); return }
            ok = true
            let c = Cfg.sh
            let th = i2at()
            defer { i2dt(th) }
            if c.dMt || c.dRp {
                if c.dMt { arm += "m:" + IlTc.sh.arm(cls()) + " " }
                if c.dRp { arm += "r:" + IlTc.sh.arm([], true) }
                IlTc.sh.sta()
            }
            if c.dLr { IlLv.sh.sta() } else { IlLc.sh.beg() }
            if c.dFw { q.asyncAfter(deadline: .now() + 4) { [self] in self.wat() } }
        }
    }
    private func wat() {
        guard on, ok else { return }
        let th = i2at()
        defer { i2dt(th) }
        let mp = IlLv.map()
        var n = 0
        for t in IlSn.tgs().prefix(3) {
            guard let e = IlCx.sh.ent(t), let d = Ut.gd([AnyHashable: Any](), { ixcs(e.k, i2bs()) }) as? [String: Any], !d.isEmpty else { continue }
            let lm = mp[e.nm] ?? [:]
            var pr = [String](), ot = [String]()
            for f in d["fl"] as? [[Any]] ?? [] {
                guard f.count == 5, let of = f[0] as? Int, let nm = f[1] as? String, let tc = f[3] as? Int, let fg = f[4] as? Int, fg & 0x50 == 0, tc == 12 || tc == 8 || tc == 2 else { continue }
                if lm["+\(of) \(nm)"] != nil { pr.append(nm) } else { ot.append(nm) }
            }
            for f in (pr + ot).prefix(pr.isEmpty ? 4 : 10) where n < 24 {
                let r = IlWp.sh.add(e.nm, f)
                if r.hasPrefix("watching") { n += 1 }
            }
        }
        nt.append("watching \(n) fields")
    }
    private func spl(_ ss: [URL], _ mu: URL, _ fu: URL) -> (Int, Int) {
        let fm = FileManager.default
        fm.createFile(atPath: mu.path, contents: nil)
        fm.createFile(atPath: fu.path, contents: nil)
        guard let mh = try? FileHandle(forWritingTo: mu), let fh = try? FileHandle(forWritingTo: fu) else { return (0, 0) }
        var nm = 0, nf = 0
        var mb = Data(), fb = Data()
        let kf = Data("\"k\":\"f\"".utf8), kw = Data("\"k\":\"w\"".utf8)
        for u in ss {
            guard let rh = try? FileHandle(forReadingFrom: u) else { continue }
            var lf = Data()
            while true {
                let ch: Data = autoreleasepool { rh.readData(ofLength: 1 << 20) }
                if ch.isEmpty { break }
                var buf = lf + ch
                lf = Data()
                var s = buf.startIndex
                while let i = buf[s...].firstIndex(of: 10) {
                    let ln = buf[s...i]
                    if ln.range(of: kf) != nil || ln.range(of: kw) != nil { fb.append(ln); nf += 1 } else { mb.append(ln); nm += 1 }
                    s = i + 1
                }
                lf = Data(buf[s...])
                buf = Data()
                if mb.count > 1 << 20 { try? mh.write(contentsOf: mb); mb.removeAll(keepingCapacity: true) }
                if fb.count > 1 << 20 { try? fh.write(contentsOf: fb); fb.removeAll(keepingCapacity: true) }
            }
            try? rh.close()
        }
        try? mh.write(contentsOf: mb); try? fh.write(contentsOf: fb)
        try? mh.close(); try? fh.close()
        return (nm, nf)
    }
    private func js(_ o: Any, _ u: URL) -> Bool {
        guard JSONSerialization.isValidJSONObject(o), let x = try? JSONSerialization.data(withJSONObject: o, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]) else { return false }
        return (try? x.write(to: u)) != nil
    }
    func end(_ dir: URL) -> [(String, URL)] {
        guard on else { return [] }
        on = false
        let c = Cfg.sh
        var fl = [(String, URL)]()
        var sm: [String: Any] = ["tool": "Hexiar", "version": Cfg.ver, "il2cpp": ok, "notes": nt, "armed": arm,
                                 "tools": ["methodTrace": c.dMt, "fieldWatch": c.dFw, "pointerWalk": c.dPw, "rpc": c.dRp, "liveRecorder": c.dLr, "deobf": c.dDo, "graph": c.dCg, "hooks": c.dHg, "readable": c.dRd, "mode": IlLv.sh.lt ? "light" : "full"] as [String: Any]]
        guard ok else {
            let u = dir.appendingPathComponent("summary.json")
            if js(sm, u) { fl.append(("summary.json", u)) }
            return fl
        }
        let th = i2at()
        defer { i2dt(th) }
        let fm = FileManager.default
        let t1 = Date()
        var tr = [String: Any]()
        if IlTc.sh.on {
            tr = IlTc.sh.stp()
            IlTc.sh.una()
        }
        var lv = [String: Any]()
        if IlLv.sh.on { lv = IlLv.sh.stp() }
        IlLc.sh.fin()
        var prof = [[String: Any]]()
        func tm(_ k: String, _ f: () -> Void) {
            let a = Date()
            f()
            prof.append(["step": k, "ms": (Date().timeIntervalSince(a) * 1000).rounded()])
        }
        tm("watch") {
            if let u = IlWp.sh.fin() {
                let d = dir.appendingPathComponent("watches.json")
                try? fm.copyItem(at: u, to: d)
                fl.append(("watches.json", d))
                try? fm.removeItem(at: u)
            }
            IlWp.sh.clr()
        }
        if c.dPw {
            tm("pointers") {
                var o = [String: Any]()
                for r in ["local"] + IlSn.tgs().prefix(4) { o[r] = Ut.onM { IlWk.run(r, 5) } }
                let u = dir.appendingPathComponent("pointers.json")
                if js(o, u) { fl.append(("pointers.json", u)) }
            }
        }
        var an = [String: Any]()
        if c.dDo || c.dCg || c.dRd {
            tm("analysis") { an = IlRn.sh.go { _ in } }
        }
        if c.dHg {
            tm("hooks") {
                var seen = Set<String>()
                for t in (cls() + IlSn.tgs()).prefix(4) where seen.insert(t).inserted {
                    let (_, us) = Ut.onM { IlGn.gen(t) }
                    for u in us {
                        let d = dir.appendingPathComponent(u.lastPathComponent)
                        try? fm.removeItem(at: d)
                        if (try? fm.copyItem(at: u, to: d)) != nil { fl.append(("hooks/" + u.lastPathComponent, d)) }
                        try? fm.removeItem(at: u)
                    }
                }
            }
        }
        let md = FlMg.sh.dir
        let fs = ((try? fm.contentsOfDirectory(at: md, includingPropertiesForKeys: [.contentModificationDateKey])) ?? []).filter {
            ((try? $0.resourceValues(forKeys: [.contentModificationDateKey]))?.contentModificationDate ?? .distantPast) >= t0.addingTimeInterval(-1)
        }.sorted { $0.lastPathComponent < $1.lastPathComponent }
        func pick(_ p: String, _ e: String) -> [URL] { fs.filter { $0.lastPathComponent.hasPrefix(p) && $0.pathExtension == e } }
        func mv(_ us: [URL], _ nm: String) {
            guard let s = us.last else { return }
            let d = dir.appendingPathComponent(nm)
            try? fm.removeItem(at: d)
            if (try? fm.copyItem(at: s, to: d)) != nil { fl.append((nm, d)) }
            for u in us { try? fm.removeItem(at: u) }
        }
        let evs = pick("il2live_", "jsonl").filter { !$0.lastPathComponent.hasPrefix("il2live_sum") } + pick("il2trace_", "jsonl") + pick("il2watch_", "jsonl")
        tm("split") {
            let (nm, nf) = spl(evs, dir.appendingPathComponent("methods.jsonl"), dir.appendingPathComponent("fields.jsonl"))
            sm["methodEvents"] = nm; sm["fieldEvents"] = nf
            fl.append(("methods.jsonl", dir.appendingPathComponent("methods.jsonl")))
            fl.append(("fields.jsonl", dir.appendingPathComponent("fields.jsonl")))
            for u in evs { try? fm.removeItem(at: u) }
        }
        if c.dRd { mv(pick("il2dump_", "txt"), "dump.txt") } else { for u in pick("il2dump_", "txt") { try? fm.removeItem(at: u) } }
        if c.dCg { mv(pick("il2graph_", "json"), "graph.json") } else { for u in pick("il2graph_", "json") { try? fm.removeItem(at: u) } }
        mv(pick("il2roles_", "json"), "roles.json")
        mv(pick("il2prof_", "json"), "analysis_profile.json")
        mv(pick("il2trace_read_", "txt"), "trace_readable.txt")
        mv(pick("il2trace_sum_", "json"), "trace_summary.json")
        mv(pick("il2live_sum_", "json"), "live_summary.json")
        if c.dDo {
            for (n, d) in [("deobfuscation_map.json", "deobf.json"), (IlDo.fn, "deobf_conf.json")] {
                let s = md.appendingPathComponent(n)
                let u = dir.appendingPathComponent(d)
                try? fm.removeItem(at: u)
                if (try? fm.copyItem(at: s, to: u)) != nil { fl.append((d, u)) }
            }
        }
        let rr = (tr["rpc"] as? [[String: Any]]) ?? []
        var rp: [String: Any] = ["rpc": rr, "count": rr.count]
        if let h = tr["hooks"] { rp["hooks"] = h }
        if c.dRp || !rr.isEmpty {
            let u = dir.appendingPathComponent("rpc.json")
            if js(rp, u) { fl.append(("rpc.json", u)) }
        }
        let el = Date().timeIntervalSince(t0)
        let pf: [String: Any] = ["seconds": (el * 10).rounded() / 10, "steps": prof, "analysis": (an["profile"] as? [[String: Any]]) ?? [], "events": tr["events"] ?? 0,
                                 "changes": IlLv.sh.chg, "hooks": IlTc.sh.nh, "memMB": Ut.mem() / 1_048_576, "exportMs": (Date().timeIntervalSince(t1) * 1000).rounded()]
        let pu = dir.appendingPathComponent("profile.json")
        if js(pf, pu) { fl.append(("profile.json", pu)) }
        sm["seconds"] = (el * 10).rounded() / 10
        sm["traceEvents"] = tr["events"] ?? 0
        sm["rpcCalls"] = rr.count
        sm["readable"] = tr["readable"] ?? []
        sm["phases"] = tr["phases"] ?? []
        sm["liveTop"] = (lv["top"] as? [[String: Any]])?.prefix(30).map { $0 } ?? []
        sm["liveMap"] = lv["map"] ?? [:]
        sm["classes"] = an["classes"] ?? 0
        sm["fields"] = an["fields"] ?? 0
        sm["methods"] = an["methods"] ?? 0
        sm["labels"] = an["labels"] ?? 0
        sm["files"] = fl.map { $0.0 }
        let su = dir.appendingPathComponent("summary.json")
        if js(sm, su) { fl.insert(("summary.json", su), at: 0) }
        fl = fl.filter { fm.fileExists(atPath: $0.1.path) }
        return fl
    }
}
