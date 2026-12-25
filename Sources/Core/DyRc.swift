import UIKit
import ObjectiveC
final class DyRc {
    static let sh = DyRc()
    private let lock = NSLock()
    private var evts: [[String: Any]] = []
    private var _rec = false
    private var drp = 0
    private let mxe = 500_000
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
    private var nms = Set<String>()
    private var qu = [String]()
    private var cur = 0
    private var scn = false
    private var scnd = 0
    private let bg = DispatchQueue(label: "hexiar.scan", qos: .utility)
    static let cats: [String: String] = [
        "touch": "input", "event": "input", "control": "input", "gesture": "input",
        "topViewController": "screen", "viewDelta": "screen",
        "method": "method", "api": "api", "network": "network", "websocket": "network",
        "notification": "notification", "classesLoaded": "class", "imageLoaded": "class",
        "classScan": "scan", "hermes": "scan", "memory": "resource", "threads": "resource", "lifecycle": "lifecycle",
        "start": "meta", "stop": "meta"
    ]
    var isr: Bool { lock.lock(); defer { lock.unlock() }; return _rec }
    var evc: Int { lock.lock(); defer { lock.unlock() }; return evts.count }
    var elp: TimeInterval { isr ? ProcessInfo.processInfo.systemUptime - sUp : 0 }
    func rec(_ type: String, _ dtl: [String: Any], cat: String? = nil) {
        lock.lock(); defer { lock.unlock() }
        guard _rec else { return }
        if evts.count >= mxe { drp += 1; return }
        let t = (ProcessInfo.processInfo.systemUptime - sUp)
        evts.append(["t": (t * 1000).rounded() / 1000, "type": type, "cat": cat ?? DyRc.cats[type] ?? "other", "detail": dtl])
    }
    func sRec() {
        guard !isr else { return }
        Trc.ini()
        NtIn.sh.ini()
        NtIn.sh.frc = true
        lock.lock()
        evts.removeAll(); drp = 0
        sdt = Date()
        sUp = ProcessInfo.processInfo.systemUptime
        _rec = true
        lock.unlock()
        Hk.act = true
        lsn = nil; tks = 0; lTop = ""; lMem = 0; lThr = 0
        lCnt = Int(objc_getClassList(nil, 0))
        itr = VwDm.tree()
        let deep = Cfg.sh.deep
        bg.async { [weak self] in
            guard let self = self else { return }
            self.cur = 0; self.scnd = 0
            self.nms = hcnm() as? Set<String> ?? []
            var q = [String]()
            if deep {
                for (p, _) in RtIn.scp() { q += hicl(p) as? [String] ?? [] }
            }
            self.qu = q
            if Eng.sh.use("hermes") { self.rec("hermes", HmIn.brf(), cat: "scan") }
            self.rec("scanPlan", ["queued": q.count, "hookCap": Cfg.sh.hCap, "hooking": Cfg.sh.hook], cat: "scan")
        }
        rec("start", ["interval": Cfg.sh.ivl, "classes": lCnt,
                         "images": Int(_dyld_image_count()), "app": RtIn.aInf(),
                         "malloc": hmal(), "threads": hthr()])
        let t = DispatchSource.makeTimerSource(queue: .main)
        let iv = Cfg.sh.ivl
        t.schedule(deadline: .now() + iv, repeating: iv, leeway: .milliseconds(5))
        t.setEventHandler { [weak self] in self?.tick() }
        t.resume()
        tmr = t
        NotificationCenter.default.post(name: .rcc, object: nil)
    }
    func eRec(cpl: @escaping (URL?, String?) -> Void) {
        guard isr else { cpl(nil, nil); return }
        tmr?.cancel(); tmr = nil
        rec("stop", ["ticks": tks])
        lock.lock()
        _rec = false
        let evs = evts
        let drc = drp
        evts.removeAll()
        lock.unlock()
        Hk.act = false
        NtIn.sh.frc = false
        NotificationCenter.default.post(name: .rcc, object: nil)
        let beg = sdt, tree = itr
        let end = Date()
        let tk = tks, iv = Cfg.sh.ivl
        DispatchQueue.global(qos: .userInitiated).async { [self] in
            bg.sync {}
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
                let b = Int(t / iv)
                bkt[b, default: [:]][c, default: 0] += 1
            }
            let tml = bkt.keys.sorted().prefix(50_000).map { b -> [String: Any] in
                let cc = bkt[b]!
                return ["t": (Double(b) * iv * 1000).rounded() / 1000, "count": cc.values.reduce(0, +), "cats": cc]
            }
            var dump: [String: Any] = [
                "meta": [
                    "tool": "Hexiar", "type": "dynamic",
                    "startedAt": Ut.iso(beg), "endedAt": Ut.iso(end),
                    "durationSeconds": end.timeIntervalSince(beg),
                    "interval": iv, "ticks": tk,
                    "eventCount": evs.count, "droppedEvents": drc,
                    "networkRequests": net.count,
                    "classesScanned": sc, "hooksInstalled": Hk.cnt
                ] as [String: Any],
                "engines": Eng.sh.eng(),
                "app": RtIn.aInf(),
                "initialViewHierarchy": tree,
                "categories": cats,
                "timeline": tml,
                "events": evs,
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
            for (k, v) in Eng.sh.live() where k != "engines" { dump[k] = v }
            dump["summary"] = ["events": evs.count, "network": net.count, "categories": cats.mapValues { $0["count"] ?? 0 }]
            let fmt = Cfg.sh.fmt
            let text = Rndr.rnd(dump, fmt: fmt)
            let url = FlMg.sh.save(pfx: "recording", cont: text, ext: fmt.ext)
            if !nl.isEmpty { FlMg.sh.save(pfx: "network", cont: Rndr.js(NLog.sh.har(nl)), ext: "har") }
            DispatchQueue.main.async { cpl(url, String(text.prefix(200_000))) }
        }
    }
    private func scan() {
        lock.lock()
        if scn { lock.unlock(); return }
        scn = true
        lock.unlock()
        bg.async { [weak self] in
            guard let self = self else { return }
            defer { self.lock.lock(); self.scn = false; self.lock.unlock() }
            let t0 = CFAbsoluteTimeGetCurrent()
            let hook = Cfg.sh.hook
            while self.cur < self.qu.count, CFAbsoluteTimeGetCurrent() - t0 < 0.03, self.isr {
                let n = self.qu[self.cur]; self.cur += 1
                guard let cls = objc_lookUpClass(n), hsfc(cls) else { continue }
                autoreleasepool {
                    var d = RtIn.dCl(cls)
                    d["level"] = self.tks
                    self.rec("classScan", d)
                    if hook && hcin(cls) { Hk.ins(cls) }
                }
                self.scnd += 1
            }
        }
    }
    private func tick() {
        guard isr else { return }
        tks += 1
        let snp = VwDm.snf()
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
                "totalViews": snp.count
            ])
        }
        lsn = snp
        if let vc = VwDm.tvc() {
            let n = NSStringFromClass(type(of: vc))
            if n != lTop { lTop = n; rec("topViewController", ["class": n, "title": vc.title ?? "", "address": Ut.ptr(vc)]) }
        }
        let cc = Int(objc_getClassList(nil, 0))
        if cc != lCnt {
            let diff = cc - lCnt
            lCnt = cc
            bg.async { [weak self] in
                guard let self = self else { return }
                let now = hcnm() as? Set<String> ?? []
                let frs = now.subtracting(self.nms).sorted()
                self.nms = now
                var det: [[String: Any]] = []
                for n in frs.prefix(300) {
                    var e: [String: Any] = ["name": n]
                    if let c = objc_lookUpClass(n) {
                        if let i = class_getImageName(c) { e["image"] = String(cString: i) }
                        if let s = class_getSuperclass(c) { e["superclass"] = NSStringFromClass(s) }
                    }
                    det.append(e)
                }
                self.rec("classesLoaded", ["newCount": diff, "totalClasses": cc, "classes": det])
                if Cfg.sh.deep { self.qu += frs.filter { hsfn($0) } }
            }
        }
        let mem = Ut.mem()
        if mem > lMem + 262_144 || mem + 262_144 < lMem {
            lMem = mem
            var m = hmal() as? [String: Any] ?? [:]
            m["residentBytes"] = NSNumber(value: mem)
            rec("memory", m)
        }
        if tks % 5 == 0 {
            let th = hthr() as? [[String: Any]] ?? []
            let busy = th.filter { ($0["cpu"] as? Double ?? 0) > 1 }.count
            if th.count != lThr || busy > 0 {
                lThr = th.count
                rec("threads", ["count": th.count, "busy": busy, "threads": th])
            }
        }
        if Cfg.sh.deep { scan() }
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
    final class Cn { var n = 0 }
    static func hit(_ me: AnyObject, _ nm: String, _ meta: Bool, _ cn: Cn, _ a: [Any]) {
        guard act, cn.n < 60 else { return }
        cn.n += 1
        let rn = meta ? ((me as? AnyClass).map { NSStringFromClass($0) } ?? "?") : NSStringFromClass(type(of: me))
        var d: [String: Any] = ["call": "\(meta ? "+" : "-")[\(rn) \(nm)]", "main": Thread.isMainThread]
        if !meta { d["self"] = Ut.ptr(me) }
        if !a.isEmpty { d["args"] = a.map { "\($0)".prefix(160).description } }
        if cn.n == 1 { d["stack"] = Thread.callStackSymbols.dropFirst(2).prefix(6).map { $0 } }
        DyRc.sh.rec("method", d)
    }
    static func ins(_ cls: AnyClass) {
        for meta in [false, true] {
            guard let t: AnyClass = meta ? object_getClass(cls) : cls else { continue }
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
        switch enc {
        case "v@:":
            typealias C = @convention(c) (AnyObject, Selector) -> Void
            Swzl.hk(cls, sel, meta: meta) { o in
                let f = unsafeBitCast(o, to: C.self)
                let b: @convention(block) (AnyObject) -> Void = { me in hit(me, nm, meta, cn, []); f(me, sel) }
                return b
            }
        case "v@:@":
            typealias C = @convention(c) (AnyObject, Selector, AnyObject?) -> Void
            Swzl.hk(cls, sel, meta: meta) { o in
                let f = unsafeBitCast(o, to: C.self)
                let b: @convention(block) (AnyObject, AnyObject?) -> Void = { me, a in
                    hit(me, nm, meta, cn, [a.map { Ut.ptr($0) + " " + NSStringFromClass(type(of: $0)) } ?? "nil"]); f(me, sel, a)
                }
                return b
            }
        case "v@:@@":
            typealias C = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?) -> Void
            Swzl.hk(cls, sel, meta: meta) { o in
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
                let f = unsafeBitCast(o, to: C.self)
                let b: @convention(block) (AnyObject, Bool) -> Void = { me, a in hit(me, nm, meta, cn, [a]); f(me, sel, a) }
                return b
            }
        case "v@:q":
            typealias C = @convention(c) (AnyObject, Selector, Int) -> Void
            Swzl.hk(cls, sel, meta: meta) { o in
                let f = unsafeBitCast(o, to: C.self)
                let b: @convention(block) (AnyObject, Int) -> Void = { me, a in hit(me, nm, meta, cn, [a]); f(me, sel, a) }
                return b
            }
        case "v@:d":
            typealias C = @convention(c) (AnyObject, Selector, Double) -> Void
            Swzl.hk(cls, sel, meta: meta) { o in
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
                if Thread.current.threadDictionary["hxP"] == nil { note(n.name.rawValue, n.object, n.userInfo) }
                f(me, nf, n)
            }
            return b
        }
        let nn = NSSelectorFromString("postNotificationName:object:userInfo:")
        Swzl.hk(NotificationCenter.self, nn) { o in
            typealias C = @convention(c) (AnyObject, Selector, NSString, AnyObject?, NSDictionary?) -> Void
            let f = unsafeBitCast(o, to: C.self)
            let b: @convention(block) (AnyObject, NSString, AnyObject?, NSDictionary?) -> Void = { me, n, ob, ui in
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
        if gn.hasPrefix("_UISystemGesture") || gn.hasPrefix("_UIKeyboard") { return }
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
        guard DyRc.sh.isr, !name.hasPrefix("Hexiar.") else { return }
        var d: [String: Any] = ["name": name]
        if let o = obj { d["object"] = String(describing: type(of: o)) }
        if let i = info, !i.isEmpty {
            var m = [String: String]()
            for (k, v) in i.prefix(20) { m["\(k)"] = String("\(v)".prefix(120)) }
            d["userInfo"] = m
        }
        DyRc.sh.rec("notification", d)
    }
}
