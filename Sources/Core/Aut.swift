import UIKit
import MachO
import os
final class Bz {
    private let lk = NSLock()
    private var b = false
    func tk() -> Bool {
        lk.lock(); defer { lk.unlock() }
        if b { return false }
        b = true
        return true
    }
    func fr() { lk.lock(); b = false; lk.unlock() }
}
final class AW {
    let a: UInt
    let ty: Int32
    let cat: String
    var rk = 99
    var raw: UInt64 = 0
    var ok = false
    var n = 0
    var ch = [[String: Any]]()
    var mn = Double.infinity
    var mx = -Double.infinity
    var act = true
    var ne = 0
    var fe: UInt64 = 0
    var nsy = false
    init(_ a: UInt, _ ty: Int32, _ cat: String) { self.a = a; self.ty = ty; self.cat = cat }
}
final class Cr {
    var tot = 0
    var cnt = [UInt: Int]()
    func add(_ s: Set<UInt>) {
        tot += 1
        for f in s { cnt[f, default: 0] += 1 }
    }
}
struct TC {
    var x0: Double
    var y0: Double
    var x: Double
    var y: Double
    var t: UInt64
}
struct AH {
    var nm: String
    var kd: String
    var c: UInt64
    var hot: Int
    var off: String
}
final class Aut {
    static let sh = Aut()
    let lk = NSLock()
    let pl = NSLock()
    var run = false
    var lit = true
    var t0n: UInt64 = 0
    var beg0 = Date()
    let aq = DispatchQueue(label: "hexiar.aut", qos: .utility)
    let wq = DispatchQueue(label: "hexiar.autw", qos: .userInitiated)
    let tq = DispatchQueue(label: "hexiar.autt", qos: .utility)
    let hq = DispatchQueue(label: "hexiar.autr", qos: .background)
    var tms = [DispatchSourceTimer]()
    let bzT = Bz(), bzA = Bz(), bzW = Bz(), bzP = Bz(), bzF = Bz()
    var fls = [URL]()
    var hpL = [[String: Any]](), goL = [[String: Any]](), cdL = [[String: Any]](), poL = [[String: Any]]()
    var enN = 0
    var awt = [UInt: AW]()
    var awl = [AW]()
    var dmg = [[String: Any]](), buy = [[String: Any]](), abl = [[String: Any]]()
    var cDm = Cr(), cBy = Cr(), cAb = Cr(), bsl = Cr()
    var lbs: UInt64 = 0
    var ldm: UInt64 = 0, lby: UInt64 = 0, lab: UInt64 = 0
    var bst: UInt64 = 0
    var wlc = 0
    var trs = [[String: Any]]()
    var wks = [[String: Any]]()
    var rts = [[String: Any]]()
    var ows = [[String: Any]]()
    var sns = [[String: Any]]()
    var owc = 0
    var knw = Set<UInt64>()
    var vtc = [String: Int]()
    var ahs = [UInt: AH]()
    var wrn = [String]()
    var stc: URL?
    let stg = DispatchGroup()
    var tcs = [UInt: TC]()
    var cel = [Int: Int]()
    var rcn = 0
    var sw = 1.0, sh_ = 1.0
    var cur: UInt32 = 0
    var dmu: UInt64 = 0, shu: UInt64 = 0, abu: UInt64 = 0
    var shT = false
    var shN = 0
    var phl = [[String: Any]]()
    var pts = [Double](repeating: 0, count: 8)
    var plt: UInt64 = 0
    var nan = 0
    var sbf: UnsafeMutablePointer<trsm>?
    var pub = (hp: 0, go: 0, cd: 0, en: 0)
    var sum0 = [String: Any]()
    var ovc = [Int: String]()
    var lta: UInt64 = 0
    var tkn: UInt64 = 0
    var an0 = 0
    func die() {
        lk.lock()
        guard run else { lk.unlock(); return }
        run = false
        let t = tms; tms = []
        lk.unlock()
        for x in t { x.cancel() }
    }
    var isOn: Bool { lk.lock(); defer { lk.unlock() }; return run }
    func cnt() -> (hp: Int, go: Int, cd: Int, en: Int) { pl.lock(); defer { pl.unlock() }; return pub }
    func tm(_ t: UInt64) -> Double { TrIn.sh.tm(t) }
    func wn(_ s: String) {
        lk.lock()
        if wrn.count < 60 { wrn.append(s) }
        lk.unlock()
    }
    private func mkt(_ q: DispatchQueue, _ iv: Double, _ f: @escaping () -> Void) -> DispatchSourceTimer {
        let t = DispatchSource.makeTimerSource(queue: q)
        t.schedule(deadline: .now() + iv, repeating: iv, leeway: .milliseconds(max(1, Int(iv * 100))))
        t.setEventHandler(handler: f)
        t.resume()
        return t
    }
    func beg() {
        guard Cfg.sh.atr else { return }
        lk.lock()
        if run { lk.unlock(); return }
        run = true
        lit = Cfg.sh.lit
        beg0 = Date()
        hpL = []; goL = []; cdL = []; poL = []; enN = 0
        awt = [:]; awl = []
        dmg = []; buy = []; abl = []
        cDm = Cr(); cBy = Cr(); cAb = Cr(); bsl = Cr()
        lbs = 0; ldm = 0; lby = 0; lab = 0; bst = 0; wlc = 0
        trs = []; wks = []; rts = []; ows = []; sns = []; owc = 0; knw = []; vtc = [:]; ahs = [:]; wrn = []
        tcs = [:]; cel = [:]; rcn = 0; cur = 0; dmu = 0; shu = 0; abu = 0; shT = false; shN = 0
        phl = []; pts = [Double](repeating: 0, count: 8); plt = 0; nan = 0; lta = 0; tkn = 0; an0 = 0
        sum0 = [:]; stc = nil
        let lt = lit
        lk.unlock()
        pl.lock(); pub = (0, 0, 0, 0); pl.unlock()
        Ut.onM {
            let b = UIScreen.main.bounds
            sw = Double(b.width); sh_ = Double(b.height)
        }
        let ti = TrIn.sh
        if !ti.ini() { wn("main image not found, region tracing limited") }
        ti.rbs()
        sclr(); hrst(); fclr()
        t0n = trn()
        if !ti.sgo(lt ? 50 : 100) { wn("sampler did not start (no function table)") }
        slab(0)
        if sbf == nil { sbf = UnsafeMutablePointer<trsm>.allocate(capacity: 700) }
        if Cfg.sh.skt { _ = kini(); kclr(); kon(1) }
        lk.lock(); tms.removeAll(); lk.unlock()
        var nt = [DispatchSourceTimer]()
        nt.append(mkt(tq, lt ? 0.2 : 0.1) { [weak self] in self?.tik() })
        nt.append(mkt(aq, 2) { [weak self] in self?.ana() })
        nt.append(mkt(wq, lt ? 0.04 : 0.02) { [weak self] in self?.wpl() })
        nt.append(mkt(hq, 30) { [weak self] in self?.wlk() })
        nt.append(mkt(hq, 45) { [weak self] in self?.own() })
        nt.append(mkt(aq, 1) { [weak self] in self?.gov() })
        nt.append(mkt(aq, 30) { [weak self] in self?.flu() })
        lk.lock(); tms = nt; lk.unlock()
        hq.asyncAfter(deadline: .now() + 1.5) { [weak self] in self?.wlk() }
        hq.asyncAfter(deadline: .now() + 20) { [weak self] in self?.own() }
        aq.asyncAfter(deadline: .now() + 5) { [weak self] in self?.ahk() }
        aq.asyncAfter(deadline: .now() + 35) { [weak self] in self?.ahk() }
        if Cfg.sh.ast {
            stg.enter()
            DispatchQueue.global(qos: .utility).asyncAfter(deadline: .now() + 4) { [weak self] in
                defer { self?.stg.leave() }
                guard let self = self, self.isOn else { return }
                self.sta()
            }
        }
    }
    private func sta() {
        let av = os_proc_available_memory()
        if av > 0 && av < 450_000_000 { wn("static snapshot skipped, low memory"); return }
        autoreleasepool {
            let d = RtIn.sDmp()
            let s = Rndr.js(d)
            let dir = Asv.sh.dir
            try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
            let u = dir.appendingPathComponent("static_\(Ut.stp()).json")
            do {
                try s.write(to: u, atomically: true, encoding: .utf8)
                lk.lock(); let late = !run; if !late { stc = u }; lk.unlock()
                if late { try? FileManager.default.removeItem(at: u) }
            } catch {
                wn("static snapshot write failed")
            }
        }
    }
    func stp() {
        lk.lock()
        guard run else { lk.unlock(); return }
        run = false
        let t = tms
        tms = []
        lk.unlock()
        for x in t { x.cancel() }
        let ti = TrIn.sh
        lk.lock(); let ak = Set(ahs.keys); lk.unlock()
        for (r, _, _, on, _) in ti.hks_() where on && ak.contains(r) { ti.unh(r) }
        slab(0)
        srat(lit ? 50 : 100)
        kon(0)
    }
    func tik() {
        guard isOn, bzT.tk() else { return }
        defer { bzT.fr() }
        _ = ftik()
        tkn += 1
    }
    func tch(_ p: UITouch.Phase, _ x: Double, _ y: Double, _ id: UInt) {
        lk.lock()
        guard run else { lk.unlock(); return }
        let n = trn()
        switch p {
        case .began:
            tcs[id] = TC(x0: x, y0: y, x: x, y: y, t: n)
            if x / max(sw, 1) >= 0.5 {
                let c = Int(min(x / max(sw, 1), 0.999) * 6) * 10 + Int(min(y / max(sh_, 1), 0.999) * 4)
                cel[c, default: 0] += 1
                rcn += 1
            }
        case .moved, .stationary:
            if var c = tcs[id] { c.x = x; c.y = y; tcs[id] = c }
        case .ended, .cancelled:
            tcs[id] = nil
        default: break
        }
        lk.unlock()
        pup(n)
    }
    func scr(_ top: String, _ add: [String], _ rmv: [String]) {
        guard isOn else { return }
        let tk = ["shop", "store", "purchase", "market", "iap", "buy", "inventory", "merchant"]
        func hit(_ s: String) -> Bool { let l = s.lowercased(); return tk.contains { l.contains($0) } }
        let a = add.prefix(100).filter { hit($0) }.count
        let r = rmv.prefix(100).filter { hit($0) }.count
        let t = hit(top)
        lk.lock()
        shT = t
        shN = max(0, shN + a - r)
        lk.unlock()
    }
    private func tlb(_ c: TC) -> UInt32 {
        let nx = c.x0 / max(sw, 1)
        if nx < 0.5 { return 1 }
        let dx = c.x - c.x0, dy = c.y - c.y0
        if dx * dx + dy * dy > 3600 { return 6 }
        if rcn < 4 { return 2 }
        let ce = Int(min(nx, 0.999) * 6) * 10 + Int(min(c.y0 / max(sh_, 1), 0.999) * 4)
        let top = cel.max { $0.value < $1.value }?.key ?? -1
        let sr = Double(cel[ce] ?? 0) / Double(max(rcn, 1))
        return (ce == top || sr >= 0.3) ? 2 : 3
    }
    func pup(_ n: UInt64) {
        lk.lock()
        guard run else { lk.unlock(); return }
        var l: UInt32 = 0
        var bp = 0
        let pri = [0, 1, 3, 4, 5, 6, 2, 0]
        func up(_ x: UInt32) { if pri[Int(x)] > bp { bp = pri[Int(x)]; l = x } }
        for c in tcs.values { up(tlb(c)) }
        if abu > n { up(3) }
        if dmu > n { up(4) }
        if shu > n || shT || shN > 0 { up(5) }
        if l != cur {
            let t = tm(n)
            if plt != 0 { pts[Int(cur)] += Double(n - plt) / 1e9 }
            plt = n
            cur = l
            if phl.count < 4000 { phl.append(["t": t, "label": TrIn.lbn[Int(l)]]) }
            slab(l)
        }
        lk.unlock()
    }
    private func sane(_ v: Double) -> Bool { v == 0 || (v.isFinite && abs(v) >= 0.001 && abs(v) <= 10_000_000) }
    private static let gnm = ["hp": "bounded", "gold": "counter", "cd": "countdown", "pos": "vector"]
    func wts() -> [[String: Any]] {
        lk.lock(); defer { lk.unlock() }
        return awt.values.filter { $0.ok && $0.n > 0 && sane($0.mn) && sane($0.mx) }.sorted { $0.n > $1.n }.prefix(100).map { w in
            ["addr": Ut.hex(w.a), "group": Aut.gnm[w.cat] ?? w.cat, "value": jd(vdec(w.ty, w.raw)), "min": jd(w.mn), "max": jd(w.mx), "changes": w.n]
        }
    }
    func nums() -> (hk: Int, wt: Int) {
        lk.lock(); let w = awl.count; let h = ahs.count; lk.unlock()
        return (Hk.cnt + h, w)
    }
    func phn() -> String { lk.lock(); defer { lk.unlock() }; return TrIn.lbn[Int(cur)] }
    func fns(_ a: UInt64, _ b: UInt64) -> Set<UInt> {
        guard let bf = sbf else { return [] }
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
    func wpl() {
        guard isOn, bzP.tk() else { return }
        defer { bzP.fr() }
        let n = trn()
        pup(n)
        lk.lock(); let ws = awl; lk.unlock()
        for w in ws where w.act {
            var r: UInt64 = 0
            guard vrd(UInt64(w.a), w.ty, &r) != 0 else { continue }
            if !w.ok { w.raw = r; w.ok = true; w.mn = vdec(w.ty, r); w.mx = w.mn; continue }
            if r == w.raw { continue }
            let o = w.raw
            w.raw = r
            chg(w, o, r, n)
        }
        if bst != 0 && n > bst { bst = 0; srat(lit ? 50 : 100) }
        if n - lbs >= 700_000_000 {
            lbs = n
            let s = fns(n > 650_000_000 ? n - 650_000_000 : 0, n)
            if !s.isEmpty { lk.lock(); bsl.add(s); lk.unlock() }
        }
    }
    private func chg(_ w: AW, _ o: UInt64, _ r: UInt64, _ n: UInt64) {
        let ov = vdec(w.ty, o), nv = vdec(w.ty, r)
        w.n += 1
        if !sane(ov) || !sane(nv) { return }
        w.mn = min(w.mn, nv); w.mx = max(w.mx, nv)
        let ph = phn()
        let keep = w.cat != "pos" || w.n <= 30 || w.n % 20 == 0
        if keep {
            var c: [String: Any] = ["t": tm(n), "old": jd(ov), "new": jd(nv), "phase": ph]
            if w.ch.count >= 400 { w.ch.removeSubrange(100..<150) }
            if w.cat == "hp" && nv < ov - 0.5 && w.rk < 8 { c["damage"] = true }
            w.ch.append(c)
        }
        switch w.cat {
        case "hp":
            if nv < ov - 0.5 && w.rk < 8 && !w.nsy && n - ldm > 150_000_000 {
                w.ne += 1
                if w.fe == 0 { w.fe = n }
                if w.ne >= 8 && Double(n - w.fe) / 1e9 / Double(w.ne) < 1.5 { w.nsy = true; return }
                ldm = n
                lk.lock(); dmu = n + 800_000_000; lk.unlock()
                if !lit { srat(200); bst = n + 1_200_000_000 }
                pup(n)
                evt(w, ov, nv, n, "dmg")
            }
        case "gold":
            let d = nv - ov
            if (d <= -5 || d >= 40) && w.rk < 6 && n - lby > 250_000_000 {
                lby = n
                if d <= -5 { lk.lock(); shu = n + 3_000_000_000; lk.unlock(); pup(n) }
                evt(w, ov, nv, n, d <= -5 ? "buy" : "gain")
            }
        case "cd":
            if ov <= 0.05 && nv >= 0.5 && w.rk < 12 && n - lab > 250_000_000 {
                lab = n
                lk.lock(); abu = n + 1_000_000_000; lk.unlock()
                pup(n)
                evt(w, ov, nv, n, "use")
            }
        default: break
        }
    }
    private func evt(_ w: AW, _ ov: Double, _ nv: Double, _ n: UInt64, _ k: String) {
        let ph = phn()
        wq.asyncAfter(deadline: .now() + 0.32) { [weak self] in
            guard let self = self, self.isOn, self.bzP.tk() else { return }
            defer { self.bzP.fr() }
            let a = n > 350_000_000 ? n - 350_000_000 : 0
            let s = self.fns(a, n + 300_000_000)
            let ti = TrIn.sh
            var e: [String: Any] = ["t": self.tm(n), "addr": Ut.hex(w.a), "old": self.jd(ov), "new": self.jd(nv), "phase": ph, "kind": k, "rank": w.rk]
            e["functions"] = s.map { Ut.hex($0 - ti.bas) }.sorted().prefix(40).map { $0 }
            self.lk.lock()
            switch k {
            case "dmg": self.cDm.add(s); if self.dmg.count < 600 { self.dmg.append(e) }
            case "use": self.cAb.add(s); if self.abl.count < 600 { self.abl.append(e) }
            default: self.cBy.add(s); if self.buy.count < 600 { self.buy.append(e) }
            }
            self.lk.unlock()
            DyRc.sh.rec("watch", ["change": nv < ov ? "down" : "up", "group": Aut.gnm[w.cat] ?? w.cat, "addr": Ut.hex(w.a), "old": self.jd(ov), "new": self.jd(nv), "functions": s.count])
        }
    }
    func jd(_ d: Double) -> Double { d.isFinite ? d : 0 }
    func jf(_ d: Float) -> Double { d.isFinite ? Double(d) : 0 }
    func ovt(_ i: UInt32) -> String {
        if let s = ovc[Int(i)] { return s }
        var a: UInt64 = 0
        var sz: UInt32 = 0
        var o = ""
        if fobj(i, &a, &sz) != 0 {
            var v: UInt64 = 0
            if hrd(UnsafeRawPointer(bitPattern: UInt(a)), &v, 8) {
                let u = UInt(v & 0x7fffffffff)
                if u >= TrIn.sh.bas && u < TrIn.sh.iend { o = Ut.hex(u - TrIn.sh.bas) }
            }
        }
        ovc[Int(i)] = o
        return o
    }
    func oba(_ i: UInt32) -> String {
        var a: UInt64 = 0
        var sz: UInt32 = 0
        return fobj(i, &a, &sz) != 0 ? Ut.hex(UInt(a)) : ""
    }
    func ana(_ fo: Bool = false) {
        guard fo || isOn, bzA.tk() else { return }
        defer { bzA.fr() }
        let cap = 60000
        let buf = UnsafeMutablePointer<trfs>.allocate(capacity: cap)
        defer { buf.deallocate() }
        let n = Int(fsum(buf, UInt32(cap), 2))
        if n >= cap && an0 % 10 == 0 { wn("changed slots hit the \(cap) cap, later objects were not analysed") }
        let el = max(1.0, Double(trn() - t0n) / 1e9)
        ovc = [:]
        var hp = [(Double, [String: Any], UInt)]()
        var go = [(Double, [String: Any], UInt, Int32)]()
        var cd = [(Double, [String: Any], UInt)]()
        var cand = [Int]()
        var t = trfd()
        lk.lock(); let nz = Set(awt.values.filter { $0.nsy }.map { $0.a }); let tk = max(Int(tkn), 1); lk.unlock()
        for i in 0..<n {
            let s = buf[i]
            let d = s.d
            let v = Float(bitPattern: d.raw)
            if d.gk != 0 && d.sinc >= 4 && d.sper >= 2 && Double(d.sper) >= 0.4 * Double(d.sinc) {
                let av = Double(d.ssum) / Double(d.sinc)
                var sc = Double(d.sper) * 2 + Double(d.sinc) * 0.5 + Double(min(d.big, 3)) * 4
                if av >= 1.5 && av <= 6 { sc += 10 }
                if d.ssum != d.sinc { sc += 5 }
                if d.big > 40 { sc -= Double(min(d.big, 800)) * 0.7 }
                if d.nch > 600 { sc -= Double(min(d.nch, 6000)) * 0.1 }
                let gt: Int32 = d.gk & 1 != 0 ? 2 : 0
                let cv: Double = gt == 2 ? Double(Int32(bitPattern: d.raw)) : jf(v)
                if !sane(cv) || cv < 0 { continue }
                let r: [String: Any] = ["addr": Ut.hex(UInt(s.addr)), "type": gt == 2 ? "i32" : "f32", "value": cv, "increments": d.sinc, "periodic": d.sper,
                                        "avgIncrement": jd(av), "perSecond": jd(Double(d.ssum) / el), "bigDrops": d.big, "changes": d.nch,
                                        "object": oba(s.obj), "vtable": ovt(s.obj), "offset": Ut.hex(UInt(s.off)), "score": jd(sc)]
                go.append((sc, r, UInt(s.addr), gt))
            }
            guard v.isFinite else { continue }
            let cc = d.cdn + d.cun
            if (cc >= 1 || (d.cdp >= 2 && d.jup >= 1)) && sane(Double(v)) && v >= 0 && v <= 3600 && d.jmv <= 3600 {
                var sc = Double(d.cdn) * 6 + Double(d.cdk) * 8 + Double(d.jup) * 2 + Double(d.cun) * 3 + Double(d.cdp)
                if d.crt >= 0.5 && d.crt <= 2 { sc += 8 } else if d.crt >= 0.1 && d.crt <= 10 { sc += 3 }
                let du: Double = d.crt > 0 ? Double(d.jmv > 0 ? d.jmv : d.run0) / Double(d.crt) : 0
                let r: [String: Any] = ["addr": Ut.hex(UInt(s.addr)), "value": jf(v), "jumpTo": jf(d.jmv), "durationSec": jd(du), "countdownRuns": d.cdn, "partialRuns": d.cdp,
                                        "matchedJumps": d.cdk, "jumps": d.jup, "ratePerSec": jf(d.crt), "countUpResets": d.cun, "changes": d.nch,
                                        "object": oba(s.obj), "vtable": ovt(s.obj), "offset": Ut.hex(UInt(s.off)), "score": jd(sc)]
                cd.append((sc, r, UInt(s.addr)))
            }
            if v >= 1 && v <= 10000 && d.nch >= 2 && d.mn >= -0.001 && (d.drp + d.up) > 0 && (d.sper < 3 || d.drp > 0) && !(d.drp == 0 && d.up > 20) {
                var bm: Float = 0
                var bo = 0
                var bd = 99
                var bst = false
                for k in -16...16 where k != 0 {
                    let o2 = Int(s.off) + k * 4
                    guard o2 >= 0, fslt(s.obj, UInt32(o2), &t) != 0 else { continue }
                    let m = Float(bitPattern: t.raw)
                    guard m.isFinite, m >= max(1, v - 0.001), m <= 20000, d.mx <= m * 1.001 + 0.01 else { continue }
                    if abs(k) < bd { bd = abs(k); bm = m; bo = o2; bst = t.nch <= 3 }
                }
                if bd != 99 {
                    var sc = 3 * Double(min(d.drp, 6)) + Double(min(d.up, 12)) + 6
                    if bst { sc += 3 }
                    if d.drp > 0 { sc += 8 }
                    if Int(d.nch) * 10 >= tk * 8 && tk >= 30 { sc -= 8 }
                    if nz.contains(UInt(s.addr)) { sc -= 25 }
                    if d.nch > 20 && min(d.up, d.dn) * 10 > max(d.up, d.dn) * 6 { sc -= 20 }
                    if v == v.rounded() { sc += 1 }
                    let r: [String: Any] = ["addr": Ut.hex(UInt(s.addr)), "value": jf(v), "maxHP": jf(bm), "maxAddr": Ut.hex(UInt(s.addr) &+ UInt(bitPattern: bo - Int(s.off))),
                                            "changes": d.nch, "drops": d.drp, "rises": d.up, "min": jf(d.mn), "max": jf(d.mx), "maxStable": bst,
                                            "object": oba(s.obj), "vtable": ovt(s.obj), "offset": Ut.hex(UInt(s.off)), "score": jd(sc)]
                    hp.append((sc, r, UInt(s.addr)))
                }
            }
            if d.nch >= 4 && abs(v) <= 100000 && Double(d.sad) / Double(d.nch) <= 50 { cand.append(i) }
        }
        var po = [(Double, [String: Any], [UInt])]()
        var seen = Set<UInt64>()
        var ents = Set<UInt32>()
        var tx = [trfd](repeating: trfd(), count: 3)
        for i in cand {
            let s = buf[i]
            for b in [Int(s.off) - 8, Int(s.off) - 4, Int(s.off)] where b >= 0 {
                let key = UInt64(s.obj) << 32 | UInt64(b)
                if seen.contains(key) { continue }
                var ok = true
                var mv = 0
                for k in 0..<3 {
                    if fslt(s.obj, UInt32(b + k * 4), &tx[k]) == 0 { ok = false; break }
                    let f = Float(bitPattern: tx[k].raw)
                    if !f.isFinite || abs(f) > 1e6 || (f != 0 && abs(f) < 1e-6) { ok = false; break }
                    if tx[k].nch >= 4 && Double(tx[k].sad) / Double(tx[k].nch) <= 50 { mv += 1 }
                }
                guard ok, mv >= 2 else { continue }
                seen.insert(key)
                let vs = (0..<3).map { Float(bitPattern: tx[$0].raw) }
                if vs.allSatisfy({ abs($0) < 0.01 }) { continue }
                let chm = Double(tx.map { $0.chm }.max() ?? 0), chi = Double(tx.map { $0.chi }.max() ?? 0)
                let tn = tx.reduce(0) { $0 + Int($1.nch) }
                let sc = chm * chm / (chm + chi + 1) + 0.05 * Double(tn)
                let ba = UInt(s.addr) &- UInt(s.off) &+ UInt(b)
                let r: [String: Any] = ["x": Ut.hex(ba), "y": Ut.hex(ba + 4), "z": Ut.hex(ba + 8), "values": vs.map { jf($0) }, "object": oba(s.obj), "vtable": ovt(s.obj),
                                        "offset": Ut.hex(UInt(b)), "changes": tx.map { Int($0.nch) }, "moveChanges": Int(chm), "idleChanges": Int(chi), "score": jd(sc)]
                po.append((sc, r, [ba, ba + 4, ba + 8]))
                if tn >= 8 { ents.insert(s.obj) }
            }
        }
        hp.sort { $0.0 > $1.0 }; go.sort { $0.0 > $1.0 }; cd.sort { $0.0 > $1.0 }; po.sort { $0.0 > $1.0 }
        var sa = Set<UInt>()
        hp = hp.filter { sa.insert($0.2).inserted }
        sa = []
        go = go.filter { sa.insert($0.2).inserted }
        sa = []
        cd = cd.filter { sa.insert($0.2).inserted }
        sa = []
        po = po.filter { sa.insert($0.2[0]).inserted }
        var ra = 0
        func rk(_ l: [(Double, [String: Any])]) -> [[String: Any]] {
            ra = 0
            return l.map { var d = $0.1; d["rank"] = ra; ra += 1; return d }
        }
        let hpo = rk(hp.prefix(200).map { ($0.0, $0.1) })
        let goo = rk(go.prefix(100).map { ($0.0, $0.1) })
        let cdo = rk(cd.prefix(100).map { ($0.0, $0.1) })
        let poo = rk(po.prefix(100).map { ($0.0, $0.1) })
        var shp = false
        let cut = Date().addingTimeInterval(-6)
        if let l = NLog.sh.snp(cut, 0.1) {
            for e in l.suffix(40) {
                let u = e.url.lowercased()
                if ["shop", "store", "purchase", "iap", "buy"].contains(where: { u.contains($0) }) { shp = true }
            }
        }
        lk.lock()
        hpL = hpo; goL = goo; cdL = cdo; poL = poo; enN = ents.count
        if shp { shu = max(shu, trn() + 5_000_000_000) }
        lk.unlock()
        pl.lock(); pub = (hp.count, go.count, cd.count, ents.count); pl.unlock()
        var want = [(UInt, Int32, String, Int)]()
        for (i, h) in hp.prefix(50).enumerated() { want.append((h.2, 0, "hp", i)) }
        for (i, g) in go.prefix(20).enumerated() { want.append((g.2, g.3, "gold", i)) }
        for (i, c) in cd.prefix(20).enumerated() { want.append((c.2, 0, "cd", i)) }
        for (i, p) in po.prefix(2).enumerated() { for (k, a) in p.2.enumerated() { want.append((a, 0, "pos", i * 3 + k)) } }
        syn(want)
        an0 += 1
        lta = trn()
    }
    private func syn(_ want: [(UInt, Int32, String, Int)]) {
        lk.lock()
        for (_, w) in awt { w.act = false }
        for (a, ty, cat, rk) in want {
            if let w = awt[a] { w.act = true; w.rk = rk }
            else if awt.count < 600 {
                let w = AW(a, ty, cat)
                w.rk = rk
                awt[a] = w
            }
        }
        awl = awt.values.filter { $0.act }
        lk.unlock()
    }
    func rot() -> [(String, UInt)] {
        var o = [(String, UInt)]()
        var seen = Set<UInt>()
        func add(_ n: String, _ a: UInt) { if a != 0, seen.insert(a).inserted { o.append((n, a)) } }
        func ad(_ x: AnyObject) -> UInt { UInt(bitPattern: Unmanaged.passUnretained(x).toOpaque()) }
        func ivr(_ x: AnyObject, _ nm: String) {
            var c: AnyClass? = type(of: x)
            var k = 0
            let b = ad(x)
            while let cl = c, k < 4 {
                if let p = class_getImageName(cl), RtIn.isy(String(cString: p)) { break }
                var n: UInt32 = 0
                if let l = class_copyIvarList(cl, &n) {
                    for i in 0..<Int(n) {
                        guard let te = ivar_getTypeEncoding(l[i]) else { continue }
                        let t = String(cString: te)
                        guard t.hasPrefix("^") || t.hasPrefix("?") || t.isEmpty else { continue }
                        var w: UInt64 = 0
                        if hrd(UnsafeRawPointer(bitPattern: b + UInt(ivar_getOffset(l[i]))), &w, 8), TrIn.sh.isp(w) {
                            add(nm + "." + (ivar_getName(l[i]).map { String(cString: $0) } ?? "?"), UInt(w))
                        }
                    }
                    free(l)
                }
                c = class_getSuperclass(cl)
                k += 1
            }
        }
        var q = [UIViewController]()
        let ws = VwDm.wins()
        for w in ws { if let r = w.rootViewController { q.append(r) } }
        var k = 0
        while k < q.count && k < 300 {
            let v = q[k]
            k += 1
            q += v.children
            if let p = v.presentedViewController { q.append(p) }
        }
        for v in q {
            let n = NSStringFromClass(type(of: v))
            if n.contains("AppController") || n.contains("GameView") || n.contains("GLView") || n.contains("Unity") || n.contains("Flutter") {
                add(n, ad(v)); ivr(v, n)
            }
        }
        if let d0 = UIApplication.shared.delegate {
            let d = d0 as AnyObject
            let n = NSStringFromClass(type(of: d))
            add(n, ad(d)); ivr(d, n)
        }
        var cnt = 0
        for w in ws {
            var st: [UIView] = [w]
            while let v = st.popLast(), cnt < 4000 {
                cnt += 1
                let ln = NSStringFromClass(type(of: v.layer))
                if ln.contains("Metal") || ln.contains("EAGL") {
                    add(NSStringFromClass(type(of: v)), ad(v)); ivr(v, NSStringFromClass(type(of: v)))
                    if let vc = v.next as? UIViewController { add(NSStringFromClass(type(of: vc)), ad(vc)); ivr(vc, NSStringFromClass(type(of: vc))) }
                }
                st += v.subviews
            }
        }
        if o.isEmpty, let r = q.first { add(NSStringFromClass(type(of: r)), ad(r)) }
        return o
    }
    func tre(_ a: UInt, _ nm: String, _ dp: Int, _ cnt: inout Int, _ seen: inout Set<UInt>) -> [String: Any] {
        let ti = TrIn.sh
        cnt += 1
        seen.insert(a)
        var o: [String: Any] = ["addr": Ut.hex(a), "name": nm]
        guard let rs = ti.pwr(a) else { o["unreadable"] = true; return o }
        var sc = [[String: Any]](), im = [[String: Any]](), ch = [(TrR)]()
        var t: UInt64 = 0
        if hrd(UnsafeRawPointer(bitPattern: a), &t, 8) {
            let u = UInt(t & 0x7fffffffff)
            if u >= ti.bas && u < ti.iend { o["vtable"] = Ut.hex(u - ti.bas) }
        }
        for r in rs {
            switch r.k {
            case "f32", "i32": if sc.count < 48 { sc.append(["off": Ut.hex(UInt(r.off)), "k": r.k, "v": r.v]) }
            case "img": if im.count < 16 { im.append(["off": Ut.hex(UInt(r.off)), "rva": r.v]) }
            default: ch.append(r)
            }
        }
        o["scalars"] = sc
        o["imagePointers"] = im
        if dp > 0 {
            ch.sort { ($0.k == "obj" ? 0 : 1) < ($1.k == "obj" ? 0 : 1) }
            var kids = [[String: Any]]()
            for r in ch where kids.count < 12 && cnt < 700 && !seen.contains(r.p) {
                var d = tre(r.p, "+" + Ut.hex(UInt(r.off)), dp - 1, &cnt, &seen)
                d["kind"] = r.k
                kids.append(d)
            }
            o["children"] = kids
        }
        return o
    }
    func wlk(_ ro: [(String, UInt)]? = nil) {
        guard isOn, bzW.tk() else { return }
        defer { bzW.fr() }
        let ti = TrIn.sh
        final class Bx { var v = [(String, UInt)]() }
        let bx = Bx()
        if let r = ro { bx.v = r } else {
            let sm = DispatchSemaphore(value: 0)
            DispatchQueue.main.async { bx.v = self.rot(); sm.signal() }
            if sm.wait(timeout: .now() + 4) == .timedOut { wn("root discovery timed out"); return }
        }
        let rs = bx.v
        let wk = wlc
        wlc += 1
        let mx = 8000
        var nd = [trwn](repeating: trwn(), count: mx)
        let ra = rs.map { UInt64($0.1) }
        let n = Int(wreg(ra, UInt32(ra.count), 3, UInt64(ti.bas), UInt64(ti.iend), &nd, UInt32(mx)))
        var t1 = [UInt64](), t2 = [UInt64]()
        var vts = [String: Int]()
        var nw = [[String: Any]]()
        var all = [UInt64]()
        for i in 0..<n {
            let o = nd[i]
            if o.fl & 4 != 0 { continue }
            if o.fl & 3 != 0 || (o.fl >> 8) == 0 { t1.append(o.a) } else { t2.append(o.a) }
            if o.vt != 0 { vts[Ut.hex(UInt(o.vt) &- ti.bas), default: 0] += 1 }
            all.append(o.a)
        }
        var adn = UInt32(0)
        adn += fadd(t1, UInt32(min(t1.count, 420)))
        adn += fadd(t2, UInt32(min(t2.count, 100)))
        var hv = 0
        if (wk % 3 == 0 || t1.count < 24) && ti.iend > 0 {
            let hm = 40000
            var hb = [trwn](repeating: trwn(), count: hm)
            let m = Int(whp(UInt64(ti.bas), UInt64(ti.iend), 0x80, 0x2000, &hb, UInt32(hm)))
            var g = [UInt64: [Int]]()
            for i in 0..<m { g[hb[i].vt, default: []].append(i) }
            let gs = g.filter { $0.value.count >= 2 && $0.value.count <= 300 }.sorted { hb[$0.value[0]].sz > hb[$1.value[0]].sz }
            var hs = [UInt64]()
            for (vt, ix) in gs {
                if hs.count >= 300 { break }
                for i in ix.prefix(300 - hs.count) { hs.append(hb[i].a) }
                vts[Ut.hex(UInt(vt) &- ti.bas) + " heap", default: 0] += ix.count
            }
            hv = hs.count
            adn += fadd(hs, UInt32(hs.count))
            all += hs
        }
        lk.lock()
        for a in all where knw.insert(a).inserted && wk > 0 && nw.count < 200 { nw.append(["addr": Ut.hex(UInt(a))]) }
        for (k, v) in vts { vtc[k] = max(vtc[k] ?? 0, v) }
        lk.unlock()
        var w: [String: Any] = ["t": tm(trn()), "walk": wk, "roots": rs.map { ["name": $0.0, "addr": Ut.hex($0.1)] as [String: Any] }, "nodes": n,
                                "tier1": t1.count, "tier2": t2.count, "heapObjects": hv, "tracked": Int(fnum()), "addedToTracker": adn, "newObjects": nw.count]
        if !nw.isEmpty { w["newSample"] = Array(nw.prefix(40)) }
        var tr = [[String: Any]]()
        do {
            var seen = Set<UInt>()
            var cnt = 0
            for (nm, a) in rs.prefix(8) {
                var d = tre(a, nm, 3, &cnt, &seen)
                d["root"] = nm
                tr.append(d)
            }
            lk.lock()
            rts.append(["t": tm(trn()), "walk": wk, "trees": tr])
            if rts.count > 5 { rts.remove(at: 1) }
            lk.unlock()
        }
        lk.lock(); wks.append(w); if wks.count > 200 { wks.removeFirst() }; lk.unlock()
        if t1.isEmpty && hv == 0 { wn("walk \(wk): no C++ objects found from roots") }
    }
    func own() {
        guard isOn, bzW.tk() else { return }
        defer { bzW.fr() }
        lk.lock(); let h = hpL; lk.unlock()
        var tg = [UInt64]()
        for r in h.prefix(12) {
            if let x = r["object"] as? String, let v = UInt64(x.dropFirst(2), radix: 16), !tg.contains(v) { tg.append(v) }
        }
        guard !tg.isEmpty else { return }
        let ti = TrIn.sh
        let mx = 300
        var nd = [trwn](repeating: trwn(), count: mx)
        let n = Int(wref(tg, UInt32(tg.count), &nd, UInt32(mx)))
        var ow = [[String: Any]]()
        var add = [UInt64]()
        var kb = [trwn](repeating: trwn(), count: 24)
        func kd(_ a: UInt64) -> [[String: Any]] {
            let k = Int(wkid(a, &kb, 24))
            var r = [[String: Any]]()
            for j in 0..<k {
                let c = kb[j]
                r.append(["offset": Ut.hex(UInt(c.fl)), "addr": Ut.hex(UInt(c.a)), "vtable": c.vt >= UInt64(ti.bas) && c.vt < UInt64(ti.iend) ? Ut.hex(UInt(c.vt) - ti.bas) : "", "size": c.sz])
                add.append(c.a)
            }
            return r
        }
        func snp(_ a: UInt64, _ tag: String) {
            var b = [UInt8](repeating: 0, count: 0x300)
            if wrd(a, &b, 0x300) != 0 && sns.count < 60 {
                sns.append(["t": tm(trn()), "tag": tag, "object": Ut.hex(UInt(a)), "hex": b.map { String(format: "%02x", $0) }.joined()])
            }
        }
        for t in tg {
            snp(t, "hpObject")
            add.append(t)
        }
        for i in 0..<n {
            let d = nd[i]
            let ti2 = Int(d.fl & 255)
            var o: [String: Any] = ["owner": Ut.hex(UInt(d.a)), "ownerVtable": d.vt >= UInt64(ti.bas) && d.vt < UInt64(ti.iend) ? Ut.hex(UInt(d.vt) - ti.bas) : "", "size": d.sz,
                                    "offsetInOwner": Ut.hex(UInt(d.fl >> 8)), "target": ti2 < tg.count ? Ut.hex(UInt(tg[ti2])) : ""]
            if i < 16 { o["children"] = kd(d.a); snp(d.a, "owner") }
            ow.append(o)
            add.append(d.a)
        }
        var hk = [[String: Any]]()
        for t in tg.prefix(6) { hk.append(["object": Ut.hex(UInt(t)), "children": kd(t)]) }
        let ad = fadd(add, UInt32(add.count))
        lk.lock()
        ows.append(["t": tm(trn()), "pass": owc, "targets": tg.map { Ut.hex(UInt($0)) }, "owners": ow, "hpObjectChildren": hk, "addedToTracker": ad])
        if ows.count > 6 { ows.remove(at: 1) }
        owc += 1
        lk.unlock()
    }
    func ahk() {
        guard isOn, Cfg.sh.ahk else { return }
        let ti = TrIn.sh
        lk.lock()
        var cnt = ahs.values.filter { $0.kd == "spike" }.count
        var oc = ahs.values.filter { $0.kd == "objc" }.count
        lk.unlock()
        func sz(_ r: UInt) -> Bool {
            let a = UInt64(ti.bas + r)
            return sof(a + 16) == a && hsaf(a) != 0
        }
        for (r, sf, _) in ti.hot(80) where cnt < 10 && sf >= 3 {
            lk.lock(); let ex = ahs[r] != nil; lk.unlock()
            if ex || !sz(r) { continue }
            if ti.hok(r, 0, "auto spike") == nil {
                lk.lock(); ahs[r] = AH(nm: "auto spike", kd: "spike", c: 0, hot: 0, off: ""); lk.unlock()
                cnt += 1
            }
        }
        let tk = ["AppController", "GameView", "MetalView", "GLView", "EAGLView", "UnityView", "FlutterView", "RCTBridge", "RCTCxxBridge"]
        let bad = ["dealloc", "retain", "release", "autorelease", ".cxx_destruct", " init", "layoutSubviews", "drawRect", "setNeedsLayout", "setNeedsDisplay", "description", " hash", "isEqual", "supportedInterfaceOrientations", "shouldAutorotate"]
        let hs = tk.contains { objc_lookUpClass($0) != nil }
        for (nm, r) in (hs ? ti.mth() : []) where oc < 24 && tk.contains(where: { nm.contains($0) }) {
            if bad.contains(where: { nm.contains($0) }) { continue }
            lk.lock(); let ex = ahs[r] != nil; lk.unlock()
            if ex || !sz(r) { continue }
            if ti.hok(r, 0, nm) == nil {
                lk.lock(); ahs[r] = AH(nm: nm, kd: "objc", c: 0, hot: 0, off: ""); lk.unlock()
                oc += 1
            }
        }
        if Eng.sh.once("autoeng") {
            let h = UnsafeMutableRawPointer(bitPattern: -2)
            if Eng.sh.use("il2cpp"), let p = dlsym(h, "il2cpp_runtime_invoke"), ti.hka(UInt(bitPattern: p), "il2cpp_runtime_invoke") {
                lk.lock(); ahs[UInt(bitPattern: p)] = AH(nm: "il2cpp_runtime_invoke", kd: "api", c: 0, hot: 0, off: ""); lk.unlock()
            }
            if Eng.sh.use("il2cpp"), let p = dlsym(h, "UnitySendMessage"), ti.hka(UInt(bitPattern: p), "UnitySendMessage") {
                lk.lock(); ahs[UInt(bitPattern: p)] = AH(nm: "UnitySendMessage", kd: "api", c: 0, hot: 0, off: ""); lk.unlock()
            }
            if Eng.sh.use("hermes") || Eng.sh.use("jsc") {
                for n in ["RCTBridge", "RCTCxxBridge", "RCTModuleData", "RCTEventDispatcher"] { if let c = objc_lookUpClass(n) { Hk.ins(c) } }
            }
        }
    }
    func gov() {
        guard isOn else { return }
        let ti = TrIn.sh
        var tot: UInt64 = 0
        var rs = [(UInt, UInt64)]()
        for (r, _, _, on, c) in ti.hks_() {
            lk.lock()
            guard var h = ahs[r] else { lk.unlock(); continue }
            let rate = c >= h.c ? c - h.c : 0
            h.c = c
            if on { tot += rate; rs.append((r, rate)) }
            if on && rate > 2000 { h.hot += 1 } else { h.hot = 0 }
            if on && (rate > 5000 || h.hot >= 2) { h.off = "disabled: \(rate)/s"; ti.unh(r) }
            ahs[r] = h
            lk.unlock()
        }
        if tot > 12000 {
            for (r, _) in rs.sorted(by: { $0.1 > $1.1 }).prefix(3) {
                ti.unh(r)
                lk.lock(); ahs[r]?.off = "disabled: global rate"; lk.unlock()
            }
        }
    }
    func flu() {
        guard isOn, bzF.tk() else { return }
        defer { bzF.fr() }
        lk.lock()
        let o: [String: Any] = ["savedAt": Ut.iso(Date()), "hp": Array(hpL.prefix(40)), "gold": Array(goL.prefix(20)), "cooldown": Array(cdL.prefix(20)), "position": Array(poL.prefix(20)),
                                "damageEvents": Array(dmg.suffix(40)), "purchaseEvents": Array(buy.suffix(20)), "abilityEvents": Array(abl.suffix(20)), "phases": Array(phl.suffix(60))]
        lk.unlock()
        let c1 = cp(cDm), c2 = cp(cBy), c3 = cp(cAb), bb = cp(bsl)
        var m = o
        m["damageFunctions"] = fcs(c1, bb); m["purchaseFunctions"] = fcs(c2, bb); m["abilityFunctions"] = fcs(c3, bb)
        guard let d = try? JSONSerialization.data(withJSONObject: san(m)) else { return }
        let dir = Asv.sh.dir
        try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
        let u = dir.appendingPathComponent("autosave_auto_\(Ut.stp()).json")
        guard (try? d.write(to: u, options: .atomic)) != nil else { return }
        lk.lock(); fls.append(u); let old = fls.count > 2 ? fls.removeFirst() : nil; lk.unlock()
        if let x = old { try? FileManager.default.removeItem(at: x) }
    }
    func brf() -> [String: Any] {
        lk.lock()
        let a = Array(hpL.prefix(5)), b = Array(goL.prefix(5)), c = Array(cdL.prefix(5)), d = Array(poL.prefix(3))
        let r = run
        let de = dmg.count
        lk.unlock()
        let k = cnt()
        return ["running": r, "hp": k.hp, "gold": k.go, "cooldown": k.cd, "entities": k.en, "topHP": a, "topGold": b, "topCooldown": c, "topPosition": d,
                "damageEvents": de, "samples": scnt(), "tracked": Int(fnum())]
    }
}
