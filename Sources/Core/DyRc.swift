import UIKit
import ObjectiveC
struct DSn {
    var evs: [[String: Any]]
    var tot: Int
    var drp: Int
    var tks: Int
    var beg: Date
    var el: TimeInterval
    var app: [String: Any]
    var tree: [[String: Any]]
    var iv: Double
    var lt: Bool
}
final class DyRc {
    static let sh = DyRc()
    private let lock = NSLock()
    private var evts: [[String: Any]] = []
    private let lv: UnsafeMutablePointer<Bool> = {
        let p = UnsafeMutablePointer<Bool>.allocate(capacity: 1)
        p.initialize(to: false)
        return p
    }()
    private var drp = 0
    private var bgn = 0
    private static let bgt: Set<String> = ["classScan", "memory", "threads"]
    private var byt = 0
    private let mxe = 150_000
    private let mxb = 64 * 1024 * 1024
    private var mw: TimeInterval = 0
    private var lor = ""
    func mwn() { mw = ProcessInfo.processInfo.systemUptime + 6 }
    private(set) var sdt = Date()
    private var sUp: TimeInterval = 0
    private var tmr: DispatchSourceTimer?
    private var lsn: [String: String]?
    private var lCnt = 0
    private var lTop = ""
    private var lMem: UInt64 = 0
    private var lThr = 0
    private var tks = 0
    private var itr: [[String: Any]] = []
    private var app: [String: Any] = [:]
    private var ivl = 0.1
    private var lt = true
    private var knw = Set<UInt>()
    private var qu = [String]()
    private var cur = 0
    private var scn = false
    private var scnd = 0
    private var vpd = false
    private var vst = 1
    private var vlt = 0
    private let bg = DispatchQueue(label: "hexiar.scan", qos: .utility)
    private let tq = DispatchQueue(label: "hexiar.tick", qos: .utility)
    static let cats: [String: String] = [
        "touch": "input", "event": "input", "control": "input", "gesture": "input",
        "topViewController": "screen", "viewDelta": "screen",
        "method": "method", "watch": "watch", "api": "api", "network": "network", "websocket": "network",
        "notification": "notification", "classesLoaded": "class", "imageLoaded": "class",
        "classScan": "scan", "hermes": "scan", "memory": "resource", "threads": "resource", "lifecycle": "lifecycle",
                "start": "meta", "stop": "meta"
    ]
    var isr: Bool { lv.pointee }
    var evc: Int { lock.lock(); defer { lock.unlock() }; return evts.count - bgn }
    var elp: TimeInterval { isr ? ProcessInfo.processInfo.systemUptime - sUp : 0 }
    func rec(_ type: String, _ dtl: [String: Any], cat: String? = nil) {
        guard lv.pointee else { return }
        let sz = Ut.est(dtl) + 96
        let c = cat ?? DyRc.cats[type] ?? "other"
        lock.lock()
        let up = ProcessInfo.processInfo.systemUptime
        if !lv.pointee || evts.count >= mxe || byt + sz > mxb || up < mw { drp += 1; lock.unlock(); return }
        let t = (up - sUp)
        evts.append(["t": (t * 1000).rounded() / 1000, "type": type, "cat": c, "detail": dtl])
        byt += sz
        if DyRc.bgt.contains(type) { bgn += 1 }
        lock.unlock()
    }
    func snp(_ from: Int, _ wait: TimeInterval) -> DSn? {
        guard lock.lock(before: Date(timeIntervalSinceNow: wait)) else { return nil }
        defer { lock.unlock() }
        let n = evts.count
        let s = from < n ? Array(evts[from...]) : []
        return DSn(evs: s, tot: n, drp: drp, tks: tks, beg: sdt, el: ProcessInfo.processInfo.systemUptime - sUp,
                   app: app, tree: itr, iv: ivl, lt: lt)
    }
    private static func cps() -> [UInt] {
        let n = Int(objc_getClassList(nil, 0))
        guard n > 0 else { return [] }
        let b = UnsafeMutablePointer<AnyClass?>.allocate(capacity: n)
        defer { b.deallocate() }
        let m = Int(objc_getClassList(AutoreleasingUnsafeMutablePointer<AnyClass>(b), Int32(n)))
        let r = UnsafeMutableRawPointer(b).assumingMemoryBound(to: UInt.self)
        return (0..<min(m, n)).map { r[$0] }
    }
    static func dev() -> [String: Any] {
        var u = utsname()
        uname(&u)
        let m = withUnsafePointer(to: &u.machine) { $0.withMemoryRebound(to: CChar.self, capacity: 64) { String(cString: $0) } }
        return ["model": m, "os": UIDevice.current.systemVersion, "name": "redacted", "cores": ProcessInfo.processInfo.activeProcessorCount, "ramMB": ProcessInfo.processInfo.physicalMemory / 1_048_576]
    }
    private var trm = false
    func die() {
        guard isr else { return }
        tmr?.cancel(); tmr = nil
        lv.pointee = false
        Hk.act = false
        Asv.sh.end()
        DyAl.sh.die()
        IlLv.sh.die()
        IlTc.sh.una()
        IlLc.sh.fin()
        Aut.sh.die()
    }
    func sRec() {
        guard !isr else { return }
        guard Gate.ok({ [unowned self] in self.sRec() }) else { return }
        _ = saf { Trc.ini() }
        _ = saf { NtIn.sh.ini() }
        _ = saf { Eng.sh.beg() }
        NtIn.sh.frc = true
        if !trm {
            trm = true
            NotificationCenter.default.addObserver(forName: UIApplication.willTerminateNotification, object: nil, queue: nil) { [weak self] _ in self?.die() }
            NotificationCenter.default.addObserver(forName: UIApplication.didReceiveMemoryWarningNotification, object: nil, queue: nil) { [weak self] _ in self?.mwn() }
            NotificationCenter.default.addObserver(forName: UIApplication.didEnterBackgroundNotification, object: nil, queue: nil) { [weak self] _ in
                guard let _ = self else { return }
                IlLv.sh.wrr?.syn()
            }
        }
        let iv = Cfg.sh.ivl
        let lit = Cfg.sh.lit
        let deep = Cfg.sh.deep
        lock.lock()
        evts.removeAll(); drp = 0; byt = 0; tks = 0; bgn = 0
        sdt = Date()
        sUp = ProcessInfo.processInfo.systemUptime
        ivl = iv; lt = lit
        app = RtIn.aInf()
        itr = VwDm.tree()
        lv.pointee = true
        lock.unlock()
        Hk.act = true
        Aut.sh.beg()
        DyAl.sh.beg()
        let cc = Int(objc_getClassList(nil, 0))
        bg.async { [weak self] in
            guard let self = self else { return }
            self.cur = 0; self.scnd = 0
            self.knw = Set(DyRc.cps())
            var q = [String]()
            if deep {
                for (p, _) in RtIn.scp() {
                    guard self.isr else { return }
                    q += hicl(p) as? [String] ?? []
                }
            }
            self.qu = q
            if Eng.sh.use("hermes") { self.rec("hermes", HmIn.brf(), cat: "scan") }
            self.rec("scanPlan", ["queued": q.count, "hookCap": Cfg.sh.hCap, "hooking": Cfg.sh.hook, "lite": lit], cat: "scan")
        }
        rec("start", ["interval": iv, "classes": cc, "lite": lit, "autoSave": Cfg.sh.asv, "autoSaveSec": Cfg.sh.asi,
                         "images": Int(_dyld_image_count()), "app": app,
                         "malloc": hmal(), "threads": hthr()])
        let t = DispatchSource.makeTimerSource(queue: tq)
        t.schedule(deadline: .now() + iv, repeating: iv, leeway: .milliseconds(5))
        t.setEventHandler { [weak self] in self?.tick() }
        tq.async { [weak self] in
            guard let self = self else { return }
            self.lsn = nil; self.lTop = ""; self.lMem = 0; self.lThr = 0; self.lCnt = cc
            self.vpd = false; self.vlt = 0; self.vst = lit ? 3 : 1
        }
        t.resume()
        tmr = t
        Asv.sh.beg()
        Ut.mp(.rcc)
    }
    func eRec(cpl: @escaping (URL?, String?) -> Void) {
        guard isr else { cpl(nil, nil); return }
        Xp.beg("Saving recording")
        let cpl: (URL?, String?) -> Void = { u, p in
            Xp.end(u == nil ? "Export failed" : "Recording saved", u != nil)
            cpl(u, p)
        }
        tmr?.cancel(); tmr = nil
        Asv.sh.end()
        let au = Aut.sh.isOn
        Aut.sh.stp()
        lock.lock()
        let tk = tks
        lock.unlock()
        rec("stop", ["ticks": tk])
        lock.lock()
        lv.pointee = false
        let evs = evts
        let drc = drp
        evts.removeAll()
        byt = 0
        let tree = itr, apd = app
        lock.unlock()
        Hk.act = false
        NtIn.sh.frc = false
        Ut.mp(.rcc)
        let beg = sdt
        let end = Date()
        let iv = ivl, lit = lt
        DispatchQueue.global(qos: .userInitiated).async { [self] in
            bg.sync {}
            tq.sync {}
            let hks = Hk.top()
            let wts = au ? Aut.sh.wts() : []
            Hk.uns()
            let sc = scnd
            let nl = NLog.sh.ents(snc: beg)
            let net = nl.map { $0.dict() }
            var cats = [String: [String: Any]]()
            var bkt = [Int: [String: Int]]()
            for e in evs {
                let c = e["cat"] as? String ?? "other"
                let t = e["t"] as? Double ?? 0
                var m = cats[c] ?? ["count": 0, "first": t, "last": t]
                m["count"] = (m["count"] as? Int ?? 0) + 1
                m["last"] = t
                cats[c] = m
                let qd = t / iv
                let b = qd.isFinite ? Int(max(-1e9, min(1e9, qd))) : 0
                bkt[b, default: [:]][c, default: 0] += 1
            }
            let tml = bkt.keys.sorted().prefix(50_000).map { b -> [String: Any] in
                let cc = bkt[b] ?? [:]
                return ["t": (Double(b) * iv * 1000).rounded() / 1000, "count": cc.values.reduce(0, +), "cats": cc]
            }
            var dump: [String: Any] = [
                "meta": [
                    "tool": "Hexiar", "type": "dynamic", "version": Cfg.ver, "schema": 2,
                    "epochStartMs": Int64(beg.timeIntervalSince1970 * 1000), "epochEndMs": Int64(end.timeIntervalSince1970 * 1000),
                    "device": DyRc.dev(), "orientation": CpSt.ori(),
                    "confidencePrior": ["il2cpp": Eng.sh.peek()?["il2cpp"] != nil ? 0.95 : 0.0, "uiCapture": 0.9, "fieldAccess": Cfg.sh.dFa ? 0.7 : 0.0, "deobf": 0.6],
                    "startedAt": Ut.iso(beg), "endedAt": Ut.iso(end),
                    "durationSeconds": end.timeIntervalSince(beg),
                    "interval": iv, "ticks": tk, "lite": lit,
                    "eventCount": evs.count, "droppedEvents": drc,
                    "networkRequests": net.count,
                    "classesScanned": sc, "hooksInstalled": Hk.cnt
                ] as [String: Any],
                "engines": Eng.sh.eng(),
                "app": apd,
                "initialViewHierarchy": tree,
                "categories": cats,
                "timeline": tml,
                "events": evs.filter { !DyRc.bgt.contains($0["type"] as? String ?? "") },
                "classes": evs.filter { $0["type"] as? String == "classScan" },
                "samples": evs.filter { let t = $0["type"] as? String; return t == "memory" || t == "threads" },
                "hooks": hks,
                "watches": wts,
                "network": net,
                "byDomain": NLog.sh.grp(nl),
                "networkDiag": NtIn.sh.diag(),
                "networkExtra": NtU.agg(nl),
                "endViewHierarchy": VwDm.tree(),
                "endState": [
                    "classes": Int(objc_getClassList(nil, 0)),
                    "images": RtIn.imgs(),
                    "malloc": hmal(),
                    "threads": hthr()
                ] as [String: Any]
            ]
            for (k, v) in Eng.sh.live() where k != "engines" && !(au && k == "trace") { dump[k] = v }
            Xp.set(0.1, "Capturing screen")
            dump["captureEnd"] = CpSt.snp(6000)
            Xp.set(0.15, "Writing recording")
            dump["summary"] = ["events": evs.count, "network": net.count, "categories": cats.mapValues { $0["count"] ?? 0 }]
            if au, let r = self.zex(dump, nl, net, beg, end, apd) {
                Asv.sh.clr()
                DispatchQueue.main.async { cpl(r.0, r.1) }
                return
            }
            let fmt = Cfg.sh.fmt
            let text = Rndr.rnd(dump, fmt: fmt)
            if DyAl.sh.on {
                let dir = Asv.sh.dir.appendingPathComponent("zip_\(Ut.stp())", isDirectory: true)
                try? FileManager.default.removeItem(at: dir)
                try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)
                var fl = [(String, URL)]()
                let ru = dir.appendingPathComponent("recording." + fmt.ext)
                if (try? text.write(to: ru, atomically: true, encoding: .utf8)) != nil { fl.append(("recording." + fmt.ext, ru)) }
                if !nl.isEmpty {
                    let hu = dir.appendingPathComponent("network.har")
                    if (try? Rndr.js(NLog.sh.har(nl)).write(to: hu, atomically: true, encoding: .utf8)) != nil { fl.append(("network.har", hu)) }
                }
                fl += DyAl.sh.end(dir)
                let zu = FlMg.sh.dir.appendingPathComponent("hexiar_dump_\(Ut.stp(end)).zip")
                let ok = Zp.mk(fl, to: zu) { Xp.set(0.65 + 0.35 * $0, "Compressing") }
                try? FileManager.default.removeItem(at: dir)
                if ok { Asv.sh.clr() }
                DispatchQueue.main.async { cpl(ok ? zu : nil, String(text.prefix(200_000))) }
                return
            }
            let url = FlMg.sh.save(pfx: "recording", cont: text, ext: fmt.ext)
            if !nl.isEmpty { FlMg.sh.save(pfx: "network", cont: Rndr.js(NLog.sh.har(nl)), ext: "har") }
            if url != nil { Asv.sh.clr() }
            DispatchQueue.main.async { cpl(url, String(text.prefix(200_000))) }
        }
    }
    func zex(_ dump: [String: Any], _ nl: [NEnt], _ net: [[String: Any]], _ beg: Date, _ end: Date, _ apd: [String: Any]) -> (URL, String)? {
        let au = Aut.sh
        let dir = Asv.sh.dir.appendingPathComponent("zip_\(Ut.stp())", isDirectory: true)
        try? FileManager.default.removeItem(at: dir)
        guard (try? FileManager.default.createDirectory(at: dir, withIntermediateDirectories: true)) != nil else { return nil }
        var fl = [(String, URL)]()
        var rc = dump
        for k in ["network", "byDomain", "networkDiag", "networkExtra", "trace"] { rc.removeValue(forKey: k) }
        rc["autoTrace"] = au.brf()
        au.put("recording.json", rc, dir, &fl)
        Xp.set(0.22, "Writing network")
        var nj = NLog.sh.exp(nl)
        nj["socketTraffic"] = NtSk.pkt()
        au.put("network.json", nj, dir, &fl)
        au.put("network.har", NLog.sh.har(nl), dir, &fl)
        Xp.set(0.28, "Collecting traces")
        let il = DyAl.sh.end(dir)
        Xp.set(0.35)
        var md = (dump["meta"] as? [String: Any]) ?? [:]
        md["engines"] = Eng.sh.eng()
        md["networkRequests"] = net.count
        md["toolVersion"] = Cfg.ver
        let r = au.fin(dir, md, apd, end)
        fl += r.fls
        fl += il
        let ord = ["recording.json", "network.json", "network.har", "static.json", "summary.json", "methods.jsonl", "fields.jsonl", "pointers.json", "rpc.json", "graph.json", "deobf.json", "deobf_conf.json", "dump.txt", "profile.json", "trace.json", "frequency.json", "hp_analysis.json", "gold_analysis.json",
                   "cooldown_analysis.json", "position_analysis.json", "pointer_tree.json", "memory_watches.json", "summary.txt", "metadata.json"]
        fl.sort { (ord.firstIndex(of: $0.0) ?? 99) < (ord.firstIndex(of: $1.0) ?? 99) }
        let zu = FlMg.sh.dir.appendingPathComponent("hexiar_dump_\(Ut.stp(end)).zip")
        let ok = Zp.mk(fl, to: zu) { Xp.set(0.65 + 0.35 * $0, "Compressing") }
        try? FileManager.default.removeItem(at: dir)
        return ok ? (zu, r.text) : nil
    }
    private func scan(_ bud: Double) {
        lock.lock()
        if scn { lock.unlock(); return }
        scn = true
        lock.unlock()
        bg.async { [weak self] in
            guard let self = self else { return }
            defer { self.lock.lock(); self.scn = false; self.lock.unlock() }
            let t0 = CFAbsoluteTimeGetCurrent()
            let hook = Cfg.sh.hook
            let tk = self.tks
            while self.cur < self.qu.count, CFAbsoluteTimeGetCurrent() - t0 < bud, self.isr {
                let n = self.qu[self.cur]; self.cur += 1
                guard let cls = objc_lookUpClass(n), hsfc(cls) else { continue }
                autoreleasepool {
                    var d = RtIn.dCl(cls)
                    d["level"] = tk
                    for k in ["methods", "properties", "ivars", "protocols"] {
                        if let a = d[k] as? [Any], a.count > 20 { d[k] = Array(a.prefix(20)); d[k + "T"] = a.count }
                    }
                    self.rec("classScan", d)
                    if hook && hcin(cls) { Hk.ins(cls) }
                }
                self.scnd += 1
            }
        }
    }
    private func vsn() {
        let t0 = DispatchTime.now().uptimeNanoseconds
        guard isr else { tq.async { [weak self] in self?.vpd = false }; return }
        let s = VwDm.snf()
        let sc = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }.first
        let ok = "\(sc?.interfaceOrientation.rawValue ?? 0)|\(Int(UIScreen.main.bounds.width))x\(Int(UIScreen.main.bounds.height))"
        if ok != lor {
            lor = ok
            rec("orientation", CpSt.ori(), cat: "screen")
        }
        var top: (String, String, String)?
        if let vc = VwDm.tvc() { top = (NSStringFromClass(type(of: vc)), vc.title ?? "", Ut.ptr(vc)) }
        let ms = Double(DispatchTime.now().uptimeNanoseconds - t0) / 1_000_000
        tq.async { [weak self] in self?.vdf(s, top, ms) }
    }
    private func vdf(_ snp: [String: String], _ top: (String, String, String)?, _ ms: Double) {
        vpd = false
        let base = lt ? 3 : 1
        if ms > 6 { vst = min(vst * 2, 60) } else if ms < 2, vst > base { vst -= 1 }
        guard isr else { return }
        if let prev = lsn, prev != snp {
            var add = [String](), rmv = [String](), chg = [[String: String]]()
            for (k, v) in snp {
                if let o = prev[k] { if o != v { chg.append(["path": k, "old": o, "new": v]) } }
                else { add.append("\(k) => \(v)") }
            }
            for k in prev.keys where snp[k] == nil { rmv.append(k) }
            rec("viewDelta", [
                "added": Array(add.prefix(100)), "addedCount": add.count,
                "removed": Array(rmv.prefix(100)), "removedCount": rmv.count,
                "changed": Array(chg.prefix(100)), "changedCount": chg.count,
                "totalViews": snp.count, "snapshotMs": (ms * 100).rounded() / 100, "stride": vst
            ])
            Aut.sh.scr(top?.0 ?? lTop, add, rmv)
        }
        lsn = snp
        if let (n, t, a) = top, n != lTop {
            lTop = n
            Aut.sh.scr(n, [], [])
            rec("topViewController", ["class": n, "title": t, "address": a])
        }
    }
    private func tick() {
        guard isr else { return }
        lock.lock(); tks += 1; let n = tks; lock.unlock()
        let full = !lt || n == 1 || n % 30 == 0
        if !vpd, n - vlt >= vst {
            vpd = true; vlt = n
            DispatchQueue.main.async { [weak self] in self?.vsn() }
        }
        let cc = Int(objc_getClassList(nil, 0))
        if cc != lCnt {
            let diff = cc - lCnt
            lCnt = cc
            bg.async { [weak self] in
                guard let self = self, self.isr else { return }
                var nw = [UInt]()
                for p in DyRc.cps() where self.knw.insert(p).inserted { nw.append(p) }
                var nms = [String]()
                for p in nw {
                    let c: AnyClass = unsafeBitCast(p, to: AnyClass.self)
                    nms.append(NSStringFromClass(c))
                }
                nms.sort()
                var det: [[String: Any]] = []
                for n in nms.prefix(300) {
                    var e: [String: Any] = ["name": n]
                    if let c = objc_lookUpClass(n) {
                        if let i = class_getImageName(c) { e["image"] = String(cString: i) }
                        if let s = class_getSuperclass(c) { e["superclass"] = NSStringFromClass(s) }
                    }
                    det.append(e)
                }
                self.rec("classesLoaded", ["newCount": diff, "totalClasses": cc, "classes": det])
                if Cfg.sh.deep {
                    let all = Cfg.sh.sysC
                    self.qu += nms.filter { n in
                        guard hsfn(n) else { return false }
                        if all { return true }
                        guard let c = objc_lookUpClass(n), let i = class_getImageName(c) else { return true }
                        return !RtIn.isy(String(cString: i))
                    }
                }
            }
        }
        let mem = Ut.mem()
        let th = lt ? 2_097_152 : 262_144
        if mem > lMem + UInt64(th) || mem + UInt64(th) < lMem {
            lMem = mem
            var m = hmal() as? [String: Any] ?? [:]
            m["residentBytes"] = NSNumber(value: mem)
            rec("memory", m)
        }
        if n % (lt ? 10 : 5) == 0 {
            let ts = hthr() as? [[String: Any]] ?? []
            let busy = ts.filter { ($0["cpu"] as? Double ?? 0) > 1 }.count
            if ts.count != lThr || busy > 0 {
                lThr = ts.count
                rec("threads", ["count": ts.count, "busy": busy, "threads": ts.filter { ($0["cpu"] as? Double ?? 0) > 1 }])
            }
        }
        if Cfg.sh.deep, !lt || full { scan(lt ? 0.05 : 0.03) }
    }
}
enum Hk {
    static var act = false
    static var cnt = 0
    private static let lock = NSLock()
    private static var seen = Set<String>()
    private static let skip: Set<String> = [
        "layoutSubviews", "drawRect:", "setNeedsLayout", "setNeedsDisplay", "display", "updateConstraints",
        "setNeedsUpdateConstraints", "layoutIfNeeded", "dealloc", "retain", "release", "autorelease",
        "load", "initialize", ".cxx_destruct", "viewDidLoad", "viewWillAppear:", "viewDidAppear:",
        "viewWillDisappear:", "viewDidDisappear:", "setState:", "sendEvent:"
    ]
    final class Cn {
        var n = 0
        var org: IMP?
        var tgt: AnyClass?
        var sel: Selector?
        var ty: UnsafePointer<CChar>?
        var off = false
        func rst() {
            guard !off else { return }
            off = true
            if let t = tgt, let s = sel, let o = org, let y = ty { class_replaceMethod(t, s, o, y) }
        }
    }
    private static var all = [Cn]()
    private static let sdk = ["SafeDK", "AppLovin", "ALSdk", "ALAd", "MAAd", "AppsFlyer", "FIR", "GAD", "GUL", "Vungle", "BUAd", "MTG", "UADS", "FBSDK", "FBAd", "ADJ", "ISAd", "IronSource", "OMID"]
    static func top() -> [[String: Any]] {
        lock.lock()
        let l = all
        lock.unlock()
        return l.filter { $0.n > 0 }.sorted { $0.n > $1.n }.prefix(500).compactMap { c in
            guard let t = c.tgt, let s = c.sel else { return nil }
            return ["call": "\(class_isMetaClass(t) ? "+" : "-")[\(NSStringFromClass(t)) \(NSStringFromSelector(s))]", "hits": c.n, "capped": c.off]
        }
    }
    static func uns() {
        lock.lock()
        let l = all
        all.removeAll(); seen.removeAll(); cnt = 0
        lock.unlock()
        for c in l { c.rst() }
    }
    static func hit(_ me: AnyObject, _ nm: String, _ meta: Bool, _ cn: Cn, _ a: @autoclosure () -> [Any]) {
        guard act else { return }
        guard cn.n < 60 else { cn.rst(); return }
        guard Grd.ent() else { return }
        defer { Grd.lv() }
        cn.n += 1
        let rn = meta ? ((me as? AnyClass).map { NSStringFromClass($0) } ?? "?") : NSStringFromClass(type(of: me))
        var d: [String: Any] = ["call": "\(meta ? "+" : "-")[\(rn) \(nm)]", "main": Thread.isMainThread]
        if !meta { d["self"] = Ut.ptr(me) }
        let ar = a()
        if !ar.isEmpty { d["args"] = ar.map { "\($0)".prefix(160).description } }
        if cn.n == 1 { d["stack"] = Thread.callStackSymbols.dropFirst(2).prefix(6).map { $0 } }
        DyRc.sh.rec("method", d)
    }
    static func ins(_ cls: AnyClass) {
        if let p = class_getImageName(cls), RtIn.isy(String(cString: p)) { return }
        let cnm = NSStringFromClass(cls)
        if sdk.contains(where: { cnm.hasPrefix($0) }) { return }
        for meta in [false, true] {
            guard let t: AnyClass = meta ? hmcl(cls) : cls else { continue }
            var n: UInt32 = 0
            guard let l = class_copyMethodList(t, &n) else { continue }
            defer { free(l) }
            for i in 0..<Int(n) {
                lock.lock()
                let full = cnt >= Cfg.sh.hCap
                lock.unlock()
                if full { return }
                hook(cls, t, l[i], meta)
            }
        }
    }
    private static func hook(_ cls: AnyClass, _ t: AnyClass, _ m: Method, _ meta: Bool) {
        let sel = method_getName(m)
        let nm = NSStringFromSelector(sel)
        if skip.contains(nm) || nm.hasPrefix("init") || nm.hasPrefix("_") || nm.hasPrefix(".") { return }
        guard let te = method_getTypeEncoding(m) else { return }
        let enc = String(cString: te).filter { !$0.isNumber }
        let key = "\(meta ? "+" : "-")\(NSStringFromClass(cls)) \(nm)"
        lock.lock()
        if seen.contains(key) { lock.unlock(); return }
        seen.insert(key); cnt += 1
        lock.unlock()
        let cn = Cn()
        cn.tgt = t; cn.sel = sel; cn.ty = te
        lock.lock(); all.append(cn); lock.unlock()
        switch enc {
        case "v@:":
            typealias C = @convention(c) (AnyObject, Selector) -> Void
            Swzl.hk(cls, sel, meta: meta) { o in
                cn.org = o
                let f = unsafeBitCast(o, to: C.self)
                let b: @convention(block) (AnyObject) -> Void = { me in hit(me, nm, meta, cn, []); f(me, sel) }
                return b
            }
        case "v@:@":
            typealias C = @convention(c) (AnyObject, Selector, AnyObject?) -> Void
            Swzl.hk(cls, sel, meta: meta) { o in
                cn.org = o
                let f = unsafeBitCast(o, to: C.self)
                let b: @convention(block) (AnyObject, AnyObject?) -> Void = { me, a in
                    hit(me, nm, meta, cn, [a.map { Ut.ptr($0) + " " + NSStringFromClass(type(of: $0)) } ?? "nil"]); f(me, sel, a)
                }
                return b
            }
        case "v@:@@":
            typealias C = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?) -> Void
            Swzl.hk(cls, sel, meta: meta) { o in
                cn.org = o
                let f = unsafeBitCast(o, to: C.self)
                let b: @convention(block) (AnyObject, AnyObject?, AnyObject?) -> Void = { me, a, c in
                    hit(me, nm, meta, cn, [a.map { NSStringFromClass(type(of: $0)) } ?? "nil", c.map { NSStringFromClass(type(of: $0)) } ?? "nil"])
                    f(me, sel, a, c)
                }
                return b
            }
        case "v@:B":
            typealias C = @convention(c) (AnyObject, Selector, Bool) -> Void
            Swzl.hk(cls, sel, meta: meta) { o in
                cn.org = o
                let f = unsafeBitCast(o, to: C.self)
                let b: @convention(block) (AnyObject, Bool) -> Void = { me, a in hit(me, nm, meta, cn, [a]); f(me, sel, a) }
                return b
            }
        case "v@:q":
            typealias C = @convention(c) (AnyObject, Selector, Int) -> Void
            Swzl.hk(cls, sel, meta: meta) { o in
                cn.org = o
                let f = unsafeBitCast(o, to: C.self)
                let b: @convention(block) (AnyObject, Int) -> Void = { me, a in hit(me, nm, meta, cn, [a]); f(me, sel, a) }
                return b
            }
        case "v@:d":
            typealias C = @convention(c) (AnyObject, Selector, Double) -> Void
            Swzl.hk(cls, sel, meta: meta) { o in
                cn.org = o
                let f = unsafeBitCast(o, to: C.self)
                let b: @convention(block) (AnyObject, Double) -> Void = { me, a in hit(me, nm, meta, cn, [a]); f(me, sel, a) }
                return b
            }
        default:
            lock.lock(); cnt -= 1; seen.remove(key); lock.unlock()
        }
    }
}
enum Trc {
    private static var isIn = false
    private static var mvt = [UInt: TimeInterval]()
    static func ini() {
        guard !isIn else { return }
        isIn = true
        func life(_ n: String, anim: Bool) {
            let s = NSSelectorFromString(n)
            if anim {
                typealias C = @convention(c) (UIViewController, Selector, Bool) -> Void
                Swzl.hk(UIViewController.self, s) { o in
                    let f = unsafeBitCast(o, to: C.self)
                    let b: @convention(block) (UIViewController, Bool) -> Void = { me, a in lc(n, me); f(me, s, a) }
                    return b
                }
            } else {
                typealias C = @convention(c) (UIViewController, Selector) -> Void
                Swzl.hk(UIViewController.self, s) { o in
                    let f = unsafeBitCast(o, to: C.self)
                    let b: @convention(block) (UIViewController) -> Void = { me in lc(n, me); f(me, s) }
                    return b
                }
            }
        }
        life("viewDidLoad", anim: false)
        for n in ["viewWillAppear:", "viewDidAppear:", "viewWillDisappear:", "viewDidDisappear:"] { life(n, anim: true) }
        let es = NSSelectorFromString("sendEvent:")
        Swzl.hk(UIApplication.self, es) { o in
            typealias C = @convention(c) (UIApplication, Selector, UIEvent) -> Void
            let f = unsafeBitCast(o, to: C.self)
            let b: @convention(block) (UIApplication, UIEvent) -> Void = { a, e in ev(e); f(a, es, e) }
            return b
        }
        let cs = NSSelectorFromString("sendAction:to:forEvent:")
        Swzl.hk(UIControl.self, cs) { o in
            typealias C = @convention(c) (UIControl, Selector, Selector, AnyObject?, UIEvent?) -> Void
            let f = unsafeBitCast(o, to: C.self)
            let b: @convention(block) (UIControl, Selector, AnyObject?, UIEvent?) -> Void = { me, a, t, e in
                ctl(me, a, t); f(me, cs, a, t, e)
            }
            return b
        }
        let gs = NSSelectorFromString("setState:")
        Swzl.hk(UIGestureRecognizer.self, gs) { o in
            typealias C = @convention(c) (UIGestureRecognizer, Selector, Int) -> Void
            let f = unsafeBitCast(o, to: C.self)
            let b: @convention(block) (UIGestureRecognizer, Int) -> Void = { me, s in gest(me, s); f(me, gs, s) }
            return b
        }
        let nf = NSSelectorFromString("postNotification:")
        Swzl.hk(NotificationCenter.self, nf) { o in
            typealias C = @convention(c) (AnyObject, Selector, NSNotification) -> Void
            let f = unsafeBitCast(o, to: C.self)
            let b: @convention(block) (AnyObject, NSNotification) -> Void = { me, n in
                if DyRc.sh.isr, Thread.current.threadDictionary["hxP"] == nil { note(n.name.rawValue, n.object, n.userInfo) }
                f(me, nf, n)
            }
            return b
        }
        let nn = NSSelectorFromString("postNotificationName:object:userInfo:")
        Swzl.hk(NotificationCenter.self, nn) { o in
            typealias C = @convention(c) (AnyObject, Selector, NSString, AnyObject?, NSDictionary?) -> Void
            let f = unsafeBitCast(o, to: C.self)
            let b: @convention(block) (AnyObject, NSString, AnyObject?, NSDictionary?) -> Void = { me, n, ob, ui in
                guard DyRc.sh.isr else { f(me, nn, n, ob, ui); return }
                note(n as String, ob, ui as? [AnyHashable: Any])
                let d = Thread.current.threadDictionary
                d["hxP"] = true
                f(me, nn, n, ob, ui)
                d.removeObject(forKey: "hxP")
            }
            return b
        }
        _dyld_register_func_for_add_image { h, _ in
            guard DyRc.sh.isr, let h = h else { return }
            var i = Dl_info()
            guard dladdr(h, &i) != 0, let p = i.dli_fname else { return }
            DyRc.sh.rec("imageLoaded", ["path": String(cString: p), "base": Ut.hex(UInt(bitPattern: h))])
        }
    }
    static func lc(_ evnt: String, _ vc: UIViewController) {
        guard DyRc.sh.isr else { return }
        let n = NSStringFromClass(type(of: vc))
        if n.hasPrefix("Hexiar.") { return }
        var d: [String: Any] = ["call": "-[\(n) \(evnt)]", "title": vc.title ?? "", "address": Ut.ptr(vc)]
        if let p = vc.parent { d["parent"] = NSStringFromClass(type(of: p)) }
        DyRc.sh.rec("method", d, cat: "lifecycle")
    }
    static func ev(_ e: UIEvent) {
        guard DyRc.sh.isr else { return }
        if e.type == .touches {
            for t in e.allTouches ?? [] {
                if let w = t.window, w is OvWn { continue }
                let p = t.location(in: nil)
                let tid = UInt(bitPattern: Unmanaged.passUnretained(t).toOpaque())
                Aut.sh.tch(t.phase, Double(p.x), Double(p.y), tid)
                if t.phase == .stationary { continue }
                if t.phase == .moved {
                    let now = ProcessInfo.processInfo.systemUptime
                    if now - (mvt[tid] ?? 0) < 0.1 { continue }
                    mvt[tid] = now
                } else if t.phase == .ended || t.phase == .cancelled { mvt[tid] = nil }
                var d: [String: Any] = [
                    "phase": ["began", "moved", "stationary", "ended", "cancelled", "regionEntered", "regionMoved", "regionExited"][min(t.phase.rawValue, 7)],
                    "x": Double(p.x).rounded(), "y": Double(p.y).rounded(),
                    "taps": t.tapCount, "id": Ut.ptr(t)
                ]
                if let v = t.view { d["view"] = NSStringFromClass(type(of: v)); d["viewAddr"] = Ut.ptr(v) }
                if t.maximumPossibleForce > 0 { d["force"] = Double(t.force) }
                DyRc.sh.rec("touch", d)
            }
        } else {
            DyRc.sh.rec("event", ["type": e.type.rawValue, "subtype": e.subtype.rawValue])
        }
    }
    static func ctl(_ c: UIControl, _ a: Selector, _ t: AnyObject?) {
        guard DyRc.sh.isr, !(c.window is OvWn) else { return }
        var d: [String: Any] = [
            "class": NSStringFromClass(type(of: c)), "address": Ut.ptr(c),
            "action": NSStringFromSelector(a), "tag": c.tag, "state": Int(c.state.rawValue)
        ]
        if let t = t { d["target"] = NSStringFromClass(type(of: t)) }
        if let s = VwDm.txt(of: c), !s.isEmpty { d["text"] = String(s.prefix(100)) }
        if let id = c.accessibilityIdentifier { d["id"] = id }
        DyRc.sh.rec("control", d)
    }
    static func gest(_ g: UIGestureRecognizer, _ s: Int) {
        guard DyRc.sh.isr, !(g.view is OvWn), !(g.view?.window is OvWn) else { return }
        let gn = NSStringFromClass(type(of: g))
        if gn.hasPrefix("_UISystemGesture") || gn.hasPrefix("_UIKeyboard") || s == 0 || s == 5 { return }
        var d: [String: Any] = [
            "class": NSStringFromClass(type(of: g)), "address": Ut.ptr(g),
            "state": ["possible", "began", "changed", "ended", "cancelled", "failed"][max(0, min(s, 5))],
            "touches": g.numberOfTouches
        ]
        if let v = g.view {
            d["view"] = NSStringFromClass(type(of: v))
            let p = g.location(in: v)
            d["x"] = Double(p.x).rounded(); d["y"] = Double(p.y).rounded()
        }
        DyRc.sh.rec("gesture", d)
    }
    static func note(_ name: String, _ obj: Any?, _ info: [AnyHashable: Any]?) {
        guard DyRc.sh.isr, !name.hasPrefix("Hexiar."), name != "NSUserDefaultsDidChangeNotification", !name.hasPrefix("UIViewAnimationDid"), !name.hasPrefix("_UIWindowSystemGesture") else { return }
        if let o = obj, o is OvWn { return }
        var d: [String: Any] = ["name": name]
        if let o = obj { d["object"] = String(describing: type(of: o)) }
        if let i = info, !i.isEmpty {
            var m = [String: String]()
            for (k, v) in i.prefix(20) { m["\(k)"] = Ut.sdc(v) }
            d["userInfo"] = m
        }
        DyRc.sh.rec("notification", d)
    }
}
