import UIKit
extension Aut {
    func cp(_ c: Cr) -> Cr { let n = Cr(); n.tot = c.tot; n.cnt = c.cnt; return n }
    func fcs(_ c: Cr, _ bsl: Cr) -> [[String: Any]] {
        guard c.tot > 0 else { return [] }
        let ti = TrIn.sh
        var o = [(Double, [String: Any])]()
        let bt = Double(max(bsl.tot, 1))
        for (f, k) in c.cnt where k >= min(2, c.tot) && f >= ti.bas {
            let p = Double(k) / Double(c.tot)
            let q = Double(bsl.cnt[f] ?? 0) / bt
            guard p > q else { continue }
            let rv = f - ti.bas
            o.append((p * (p - q), ["rva": Ut.hex(rv), "name": ti.nmf(rv) ?? "", "events": k, "ofEvents": c.tot, "share": jd(p), "baseline": jd(q), "lift": q > 0 ? jd(p / q) : 0]))
        }
        o.sort { $0.0 > $1.0 }
        return o.prefix(25).map { $0.1 }
    }
    func san(_ v: Any) -> Any {
        switch v {
        case let d as [String: Any]: return d.mapValues { san($0) }
        case let a as [Any]: return a.map { san($0) }
        case let s as String: return s
        case let n as NSNumber:
            if CFGetTypeID(n) == CFBooleanGetTypeID() { return n }
            return n.doubleValue.isFinite ? n : NSNull()
        case is NSNull: return NSNull()
        case let d as Double: return d.isFinite ? d : NSNull()
        case let f as Float: return f.isFinite ? f : NSNull()
        case let i as Int: return i
        case let i as UInt: return i
        case let i as Int64: return i
        case let i as UInt64: return i
        case let i as Int32: return i
        case let i as UInt32: return i
        case let b as Bool: return b
        default: return String(describing: v)
        }
    }
    func put(_ nm: String, _ o: Any, _ dir: URL, _ out: inout [(String, URL)]) {
        autoreleasepool {
            let d = Rndr.dat(o) ?? Rndr.dat(san(o)) ?? Data("{\"error\":\"invalid json\",\"name\":\"\(nm)\"}".utf8)
            let u = dir.appendingPathComponent(nm)
            if (try? d.write(to: u)) != nil { out.append((nm, u)) }
        }
    }
    func dur(_ s: TimeInterval) -> String {
        let t = Int(s)
        return t >= 3600 ? "\(t / 3600)h \(t % 3600 / 60)m \(t % 60)s" : "\(t / 60)m \(t % 60)s"
    }
    func fin(_ dir: URL, _ md: [String: Any], _ app: [String: Any], _ end: Date) -> (fls: [(String, URL)], text: String) {
        let wt0 = Date()
        while stg.wait(timeout: .now() + 0.25) == .timedOut, Date().timeIntervalSince(wt0) < 30 { Xp.set(0.35 + 0.2 * Date().timeIntervalSince(wt0) / 30, "Finishing class snapshot") }
        Xp.set(0.56, "Analysing")
        let ti = TrIn.sh
        _ = ftik()
        var w = 0
        while !bzA.tk() && w < 40 { usleep(50_000); w += 1 }
        if w < 40 { bzA.fr() }
        ana(true)
        ti.sst()
        let q = ti.sfq()
        var out = [(String, URL)]()
        let el = end.timeIntervalSince(beg0)
        lk.lock()
        let hpl = hpL, gol = goL, cdl = cdL, pol = poL, en = enN
        let wl = awt.values.sorted { ($0.cat, $0.rk) < ($1.cat, $1.rk) }
        let dm = dmg, by = buy, ab = abl
        let c1 = cp(cDm), c2 = cp(cBy), c3 = cp(cAb), bb = cp(bsl)
        let ph = phl, ps = pts, wk = wks, rt = rts, wr = wrn, owl = ows, snl = sns
        let ah = ahs
        let vt = vtc
        let sc = stc
        let bn = bsl.tot
        let dtot = cDm.tot
        lk.unlock()
        let fdm = fcs(c1, bb), fby = fcs(c2, bb), fab = fcs(c3, bb)
        var lab = [[String: Any]]()
        var spk = [String: [(UInt, Double, Double, Int)]]()
        for l in 1..<8 {
            let d = ti.dif(l, 40)
            if d.isEmpty { continue }
            spk[TrIn.lbn[l]] = d
            lab.append(["label": TrIn.lbn[l], "samples": q.tot[l], "baseline": q.tot[0],
                        "top": d.map { ["rva": Ut.hex($0.0), "name": ti.nmf($0.0) ?? "", "share": jd($0.1), "baseShare": jd($0.2), "samples": $0.3, "ratio": $0.2 > 0 ? jd($0.1 / $0.2) : 0] as [String: Any] }])
        }
        var pp = [[String: Any]]()
        for l in 0..<8 where q.tot[l] > 0 {
            let r = q.rows[l].map { ($0.key - ti.bas, $0.value.0, $0.value.1) }.sorted { $0.1 > $1.1 }.prefix(30)
            pp.append(["label": TrIn.lbn[l], "samples": q.tot[l], "seconds": jd(ps[l]),
                       "topSelf": r.map { ["rva": Ut.hex($0.0), "name": ti.nmf($0.0) ?? "", "self": $0.1, "incl": $0.2] as [String: Any] }])
        }
        var hk = [[String: Any]]()
        for (r, ty, nm, on, c) in ti.hks_() {
            var d: [String: Any] = ["rva": Ut.hex(r), "type": ty == 0 ? "int" : "float", "name": nm, "active": on, "calls": c]
            if let a = ah[r] { d["kind"] = a.kd; if !a.off.isEmpty { d["note"] = a.off } }
            hk.append(d)
        }
        var cf = [[String: Any]]()
        for h in ti.hot(400) { cf.append(["rva": Ut.hex(h.0), "name": ti.nmf(h.0) ?? "", "self": h.1, "incl": h.2]) }
        let hz = lit ? 50 : 100
        put("frequency.json", ["sampler": ["hz": hz, "samples": q.all, "perPhaseSamples": zip(TrIn.lbn, q.tot).map { ["label": $0, "samples": $1] as [String: Any] }],
                                "phaseSeconds": zip(TrIn.lbn, ps).map { ["label": $0, "seconds": jd($1)] as [String: Any] },
                                "phaseTimeline": ph, "spikeFunctionsPerPhase": lab, "perPhaseTopFunctions": pp, "hotFunctions": cf, "hooks": hk], dir, &out)
        func ev(_ l: [[String: Any]]) -> [[String: Any]] { Array(l.prefix(600)) }
        put("hp_analysis.json", ["note": "Candidates are heuristic: float 1..10000 with a nearby float >= it that changes. Verify before patching.",
                                 "candidateCount": hpl.count, "candidates": hpl, "damageEventCount": dtot, "damageEvents": ev(dm),
                                 "damageFunctionCandidates": fdm, "baselineWindows": bn], dir, &out)
        put("gold_analysis.json", ["note": "Candidates show periodic small increments, big drops are purchase candidates.",
                                   "candidateCount": gol.count, "candidates": gol, "purchaseEvents": ev(by), "purchaseFunctionCandidates": fby], dir, &out)
        put("cooldown_analysis.json", ["note": "Candidates fall smoothly toward 0 and jump back up when the ability is used.",
                                       "candidateCount": cdl.count, "candidates": cdl, "useEvents": ev(ab), "abilityFunctionCandidates": fab], dir, &out)
        var eo = [[String: Any]]()
        let no = Int(fnum())
        for i in 0..<min(no, 200) {
            var a: UInt64 = 0
            var sz: UInt32 = 0
            if fobj(UInt32(i), &a, &sz) != 0 { eo.append(["object": Ut.hex(UInt(a)), "vtable": ovt(UInt32(i)), "windowBytes": sz]) }
        }
        let lp: Any = (pol.first?["moveChanges"] as? Int ?? 0) >= 3 ? (pol.first ?? [:]) : [String: Any]()
        put("position_analysis.json", ["note": "Triplets of adjacent floats that change smoothly. localPlayer is the one that changes most while the move phase is active.",
                                       "candidateCount": pol.count, "entityObjects": en, "localPlayer": lp, "candidates": pol, "trackedObjects": eo], dir, &out)
        put("pointer_tree.json", ["walks": wk, "trees": rt, "owners": owl, "snapshots": snl, "vtableCounts": vt.sorted { $0.value > $1.value }.prefix(120).map { ["vtable": $0.key, "objects": $0.value] as [String: Any] }], dir, &out)
        var wd = [[String: Any]]()
        for x in wl {
            wd.append(["addr": Ut.hex(x.a), "category": x.cat, "type": TrIn.tyn[Int(x.ty)], "rank": x.rk, "active": x.act, "changeCount": x.n,
                       "min": x.mn.isFinite ? x.mn : 0, "max": x.mx.isFinite ? x.mx : 0, "current": x.ok ? jd(vdec(x.ty, x.raw)) : 0, "changes": x.ch])
        }
        put("memory_watches.json", ["watcherCount": wd.count, "watchers": wd], dir, &out)
        var tr = ti.dmp()
        tr["log"] = ti.lgl(3000)
        tr["autoHooks"] = ah.map { ["rva": Ut.hex($0.key), "name": $0.value.nm, "kind": $0.value.kd, "note": $0.value.off] as [String: Any] }
        tr["regionWalks"] = wk
        tr["warnings"] = wr
        put("trace.json", ["trace": tr], dir, &out)
        var st = tst()
        st["warnings"] = wr
        var m = md
        m["autoTrace"] = st
        m["settings"] = ["autoTrace": Cfg.sh.atr, "autoStatic": Cfg.sh.ast, "autoHook": Cfg.sh.ahk, "lite": lit, "interval": Cfg.sh.ivl, "network": Cfg.sh.non, "socket": Cfg.sh.skt, "hooks": Cfg.sh.hook, "deep": Cfg.sh.deep, "fullScan": Cfg.sh.full]
        m["app"] = app
        m["files"] = ["recording.json", "network.json", "network.har", "static.json", "trace.json", "frequency.json", "hp_analysis.json", "gold_analysis.json", "cooldown_analysis.json", "position_analysis.json", "pointer_tree.json", "memory_watches.json", "summary.txt", "metadata.json"]
        put("metadata.json", m, dir, &out)
        let txt = rpt(el, app, md, hpl, gol, cdl, pol, fdm, fby, fab, spk, en, wr, ah)
        let su = dir.appendingPathComponent("summary.txt")
        if (try? txt.write(to: su, atomically: true, encoding: .utf8)) != nil { out.append(("summary.txt", su)) }
        if let s = sc, FileManager.default.fileExists(atPath: s.path) {
            let d = dir.appendingPathComponent("static.json")
            try? FileManager.default.removeItem(at: d)
            if (try? FileManager.default.moveItem(at: s, to: d)) != nil { out.append(("static.json", d)) }
        } else {
            put("static.json", ["note": Cfg.sh.ast ? "static snapshot was not completed before the recording ended" : "static snapshot disabled in settings"], dir, &out)
        }
        lk.lock(); let ff = fls; fls = []; lk.unlock()
        for u in ff { try? FileManager.default.removeItem(at: u) }
        fclr()
        return (out, txt)
    }
    func tst() -> [String: Any] {
        var al: UInt32 = 0
        var tk: UInt64 = 0
        var cg: UInt64 = 0
        fsta(&al, &tk, &cg)
        return ["trackedObjects": Int(fnum()), "aliveObjects": Int(al), "regionTicks": tk, "slotChanges": cg, "analysisPasses": an0, "sampleCount": scnt(),
                "regionWalks": wlc, "lite": lit, "hookApi": dlsym(UnsafeMutableRawPointer(bitPattern: -2), "MSHookFunction") != nil]
    }
    func rpt(_ el: TimeInterval, _ app: [String: Any], _ md: [String: Any], _ hp: [[String: Any]], _ go: [[String: Any]], _ cd: [[String: Any]], _ po: [[String: Any]],
                _ fd: [[String: Any]], _ fb: [[String: Any]], _ fa: [[String: Any]], _ spk: [String: [(UInt, Double, Double, Int)]], _ en: Int, _ wr: [String], _ ah: [UInt: AH]) -> String {
        var s = "Hexiar Dynamic Dump Report\nDuration: \(dur(el))\n"
        let nm = (app["name"] as? String) ?? "", vr = (app["version"] as? String) ?? "", pn = (app["processName"] as? String) ?? ""
        s += "App: \(nm) \(vr) (\(pn))\n"
        if let e = md["engines"] as? [String: Any], let dt = e["detected"] as? [String] { s += "Engines: \(dt.joined(separator: ", "))\n" }
        s += "\nHP Candidates: \(hp.count) addresses found\n"
        let df = fd.first
        if let b = hp.first {
            var l = "  Best: \(b["addr"] ?? "") (changed \(b["changes"] ?? 0) times, \(b["drops"] ?? 0) drops, max HP at \(b["maxAddr"] ?? "")"
            if let f = df { l += ", correlated with function at RVA \(f["rva"] ?? "")" }
            s += l + ")\n"
            for c in hp.dropFirst().prefix(4) { s += "  \(c["addr"] ?? "") value \(c["value"] ?? 0) of \(c["maxHP"] ?? 0), changed \(c["changes"] ?? 0) times\n" }
        } else { s += "  none found (needs entity objects reachable from the app roots)\n" }
        s += "\nGold Candidates: \(go.count) addresses found\n"
        if let b = go.first {
            s += "  Best: \(b["addr"] ?? "") (\(b["type"] ?? ""), incremented by about \(String(format: "%.1f", b["avgIncrement"] as? Double ?? 0)) \(b["periodic"] ?? 0) times periodically, \(b["bigDrops"] ?? 0) big drops)\n"
            for c in go.dropFirst().prefix(3) { s += "  \(c["addr"] ?? "") value \(c["value"] ?? 0), \(c["increments"] ?? 0) increments\n" }
        } else { s += "  none found\n" }
        s += "\nCooldown Candidates: \(cd.count) addresses found\n"
        for (i, c) in cd.prefix(6).enumerated() {
            s += "  Ability \(i + 1): \(c["addr"] ?? "") (\(String(format: "%.0f", c["durationSec"] as? Double ?? 0))s timer, \(c["countdownRuns"] ?? 0) countdowns, \(c["jumps"] ?? 0) resets)\n"
        }
        if cd.isEmpty { s += "  none found\n" }
        s += "\nDamage Function Candidates:\n"
        for f in fd.prefix(6) { s += "  RVA \(f["rva"] ?? "") (spiked \(f["events"] ?? 0) times when HP decreased)\n" }
        if fd.isEmpty { s += "  none (no HP decrease observed with sampler data)\n" }
        s += "\nPurchase Function Candidates:\n"
        for f in fb.prefix(4) { s += "  RVA \(f["rva"] ?? "") (\(f["events"] ?? 0) purchase events)\n" }
        if fb.isEmpty { s += "  none\n" }
        s += "\nAbility Function Candidates:\n"
        for f in fa.prefix(4) { s += "  RVA \(f["rva"] ?? "") (\(f["events"] ?? 0) ability uses)\n" }
        if fa.isEmpty { s += "  none\n" }
        s += "\nPosition (Local Player):\n"
        if let p = po.first, (p["moveChanges"] as? Int ?? 0) >= 3 {
            s += "  X: \(p["x"] ?? "") Y: \(p["y"] ?? "") Z: \(p["z"] ?? "") (moved in \(p["moveChanges"] ?? 0) samples during move phase)\n"
        } else { s += "  not identified (move the character during recording)\n" }
        s += "  Entities with position-like data: \(en)\n"
        s += "\nTop Spike Functions:\n"
        for l in ["attack", "ability", "move", "aim", "damaged", "shop"] {
            guard let d = spk[l] else { continue }
            for f in d.prefix(3) {
                let r = f.2 > 0 ? String(format: "%.1fx more than idle", f.1 / f.2) : "only seen outside idle"
                s += "  \(l.capitalized): RVA \(Ut.hex(f.0)) (\(r), \(f.3) samples)\n"
            }
        }
        if spk.isEmpty { s += "  none (not enough samples per phase)\n" }
        let hs = ah.values.filter { $0.off.isEmpty }.count
        s += "\nTracing: \(Int(fnum())) region objects, \(scnt()) samples, \(ah.count) auto hooks (\(hs) still active)\n"
        if !wr.isEmpty { s += "Warnings:\n" + wr.prefix(10).map { "  " + $0 + "\n" }.joined() }
        s += "Note: all addresses are candidates found by heuristics, verify before patching.\n"
        return s
    }
}
