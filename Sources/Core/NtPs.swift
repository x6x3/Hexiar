import Foundation
import ObjectiveC
private let kTb = UnsafeRawPointer(bitPattern: 0x4859)!
private let kSs = UnsafeRawPointer(bitPattern: 0x485A)!
private let kAs = UnsafeRawPointer(bitPattern: 0x4858)!
final class Bx {
    var id = 0
    var req: URLRequest?
    var up: Data?
    var data = Data()
    var tot = 0
    weak var tk: AnyObject?
    var kind = "http"
}
private struct HSp {
    let cn: String
    let sel: String
    let meta: Bool
    let mk: (IMP) -> Any
    var imp: IMP?
    var trs = 0
}
typealias HB = @convention(block) (AnyObject?, AnyObject?, AnyObject?) -> Void
private typealias C4 = @convention(c) (AnyObject, Selector, AnyObject, AnyObject, AnyObject?) -> Void
private typealias B4 = @convention(block) (AnyObject, AnyObject, AnyObject, AnyObject?) -> Void
private typealias CW = @convention(c) (AnyObject, Selector, AnyObject?) -> AnyObject?
private typealias BW = @convention(block) (AnyObject, AnyObject?) -> AnyObject?
final class NtPs {
    static let sh = NtPs()
    private let lk = NSLock()
    private var spc = [HSp]()
    private var hkd = Set<String>()
    private var wkp = [String: Int]()
    private var tmr: DispatchSourceTimer?
    private var kvb = false
    func hook(_ cn: String, _ sel: String, meta: Bool = false, _ mk: @escaping (IMP) -> Any) {
        var sp = HSp(cn: cn, sel: sel, meta: meta, mk: mk)
        if !inst(&sp) { NtIn.sh.log("hook pending \(cn) \(sel)") }
        lk.lock(); spc.append(sp); lk.unlock()
    }
    private func inst(_ sp: inout HSp) -> Bool {
        guard let c = NSClassFromString(sp.cn) else { return false }
        let s = NSSelectorFromString(sp.sel)
        guard Swzl.hk(c, s, meta: sp.meta, sp.mk) else { return false }
        let t: AnyClass? = sp.meta ? object_getClass(c) : c
        if let t = t, let m = class_getInstanceMethod(t, s) { sp.imp = method_getImplementation(m) }
        NtIn.sh.cnt("hooks")
        return true
    }
    func wch() {
        guard tmr == nil else { return }
        let t = DispatchSource.makeTimerSource(queue: DispatchQueue.global(qos: .utility))
        t.schedule(deadline: .now() + 2, repeating: 3, leeway: .milliseconds(200))
        t.setEventHandler { [weak self] in self?.chk() }
        t.resume()
        tmr = t
    }
    private func chk() {
        lk.lock()
        var l = spc
        lk.unlock()
        for i in 0..<l.count {
            var sp = l[i]
            if sp.imp == nil {
                if sp.trs < 30 { sp.trs += 1; if inst(&sp) { NtIn.sh.log("hook retried ok \(sp.cn) \(sp.sel)"); NtIn.sh.cnt("retried") } }
            } else if let c = NSClassFromString(sp.cn) {
                let t: AnyClass? = sp.meta ? object_getClass(c) : c
                if let t = t, let m = class_getInstanceMethod(t, NSSelectorFromString(sp.sel)), method_getImplementation(m) != sp.imp {
                    NtIn.sh.log("hook drift \(sp.cn) \(sp.sel)")
                    NtIn.sh.cnt("drift")
                    _ = inst(&sp)
                    NtIn.sh.cnt("reinject")
                }
            }
            l[i] = sp
        }
        lk.lock()
        for i in 0..<min(l.count, spc.count) { spc[i] = l[i] }
        lk.unlock()
        NtIn.sh.gpx()
    }
    func ses(_ t: URLSessionTask) {
        let o = t as NSObject
        if #available(iOS 15.0, *), let d = t.delegate as AnyObject? { del(d) }
        if kvb { return }
        guard let s = hkvc(o, "session") as? URLSession else { kvb = true; NtIn.sh.log("session kvc unavailable"); return }
        if objc_getAssociatedObject(s, kSs) != nil { return }
        objc_setAssociatedObject(s, kSs, NSNumber(value: 1), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        if let d = s.delegate { del(d as AnyObject) }
    }
    private func own(_ c: AnyClass, _ s: Selector) -> AnyClass {
        var cur: AnyClass = c
        guard let m = class_getInstanceMethod(c, s) else { return c }
        var n = 0
        while let sup = class_getSuperclass(cur), n < 64, class_getInstanceMethod(sup, s) == m { cur = sup; n += 1 }
        return cur
    }
    private func dh(_ c0: AnyClass, _ n: String, add: Bool = true, _ fn: @escaping (AnyObject, AnyObject?) -> Void) {
        let s = NSSelectorFromString(n)
        let has = class_getInstanceMethod(c0, s) != nil
        if !has && !add { return }
        let c: AnyClass = has ? own(c0, s) : c0
        let key = NSStringFromClass(c) + "|" + n
        lk.lock()
        if hkd.contains(key) { lk.unlock(); return }
        hkd.insert(key)
        lk.unlock()
        let mk = "hx" + n
        if has {
            Swzl.hk(c, s) { o in
                let f = unsafeBitCast(o, to: C4.self)
                let b: B4 = { me, ses, t, x in
                    let td = Thread.current.threadDictionary
                    let p = NSNumber(value: Int(bitPattern: Unmanaged.passUnretained(t).toOpaque()))
                    if let q = td[mk] as? NSNumber, q == p { f(me, s, ses, t, x); return }
                    td[mk] = p
                    fn(t, x)
                    f(me, s, ses, t, x)
                    td.removeObject(forKey: mk)
                }
                return b
            }
        } else {
            let b: B4 = { _, _, t, x in fn(t, x) }
            class_addMethod(c, s, imp_implementationWithBlock(b), "v@:@@@")
        }
        NtIn.sh.cnt("delegateHooks")
        NtIn.sh.log("delegate hook \(NSStringFromClass(c)) \(n) \(has ? "wrap" : "add")")
    }
    func del(_ d: AnyObject) {
        guard let c = object_getClass(d), hcin(c), hsfc(c) else { return }
        let nm = NSStringFromClass(c)
        lk.lock()
        let seen = hkd.contains("D|" + nm)
        hkd.insert("D|" + nm)
        lk.unlock()
        if seen { return }
        dh(c, "URLSession:dataTask:didReceiveData:") { t, x in NtPs.sh.rcv(t, x) }
        dh(c, "URLSession:task:didCompleteWithError:") { t, x in NtPs.sh.cmp(t, x as? Error) }
        dh(c, "URLSession:task:didFinishCollectingMetrics:") { t, x in NtPs.sh.mtr(t, x) }
        dh(c, "URLSession:downloadTask:didFinishDownloadingToURL:") { t, x in NtPs.sh.dlf(t, x) }
        chl(c)
        wsd(c)
    }
    private func chl(_ c0: AnyClass) {
        let s = NSSelectorFromString("URLSession:task:didReceiveChallenge:completionHandler:")
        guard class_getInstanceMethod(c0, s) != nil else { return }
        let c: AnyClass = own(c0, s)
        let key = NSStringFromClass(c) + "|chl"
        lk.lock()
        if hkd.contains(key) { lk.unlock(); return }
        hkd.insert(key)
        lk.unlock()
        typealias C = @convention(c) (AnyObject, Selector, AnyObject, AnyObject, AnyObject, AnyObject) -> Void
        typealias B = @convention(block) (AnyObject, AnyObject, AnyObject, AnyObject, AnyObject) -> Void
        typealias H = @convention(block) (Int, AnyObject?) -> Void
        Swzl.hk(c, s) { o in
            let f = unsafeBitCast(o, to: C.self)
            let b: B = { me, ses, t, ch, h in
                guard let ac = ch as? URLAuthenticationChallenge,
                      ac.protectionSpace.authenticationMethod == NSURLAuthenticationMethodServerTrust,
                      let tr = ac.protectionSpace.serverTrust else { f(me, s, ses, t, ch, h); return }
                let hs = ac.protectionSpace.host
                var er: CFError?
                let ok = SecTrustEvaluateWithError(tr, &er)
                let cr = NtU.cer(tr)
                let orig = unsafeBitCast(h, to: H.self)
                let w: H = { dp, cd in
                    let bl = dp == 2 || dp == 3
                    let vd = bl ? (ok ? "pinned-reject" : "invalid-reject") : (cd != nil ? (ok ? "accepted-custom" : "bypass-accepted") : "default")
                    var o: [String: Any] = ["t": Ut.iso(Date()), "host": hs, "systemTrusted": ok, "disposition": dp, "verdict": vd,
                                            "chain": cr.map { $0["sha256"] ?? "" }]
                    if let e = er { o["trustError"] = CFErrorCopyDescription(e) as String? ?? "" }
                    NtU.pnr(o)
                    NtIn.sh.cnt(bl ? "pinBlocked" : "pinPassed")
                    if let id = NtPs.sh.box(t, make: false)?.id, id != 0 {
                        NLog.sh.upd(id) { e in
                            e.pin = vd == "pinned-reject"
                            e.tls["pinning"] = vd
                            e.tls["systemTrusted"] = ok
                            e.tls["chain"] = cr
                        }
                    }
                    orig(dp, cd)
                }
                f(me, s, ses, t, ch, unsafeBitCast(w, to: AnyObject.self))
            }
            return b
        }
        NtIn.sh.log("pin hook \(NSStringFromClass(c))")
    }
    private func wsd(_ c0: AnyClass) {
        let s = NSSelectorFromString("URLSession:webSocketTask:didCloseWithCode:reason:")
        guard class_getInstanceMethod(c0, s) != nil else { return }
        let c: AnyClass = own(c0, s)
        let key = NSStringFromClass(c) + "|wsc"
        lk.lock()
        if hkd.contains(key) { lk.unlock(); return }
        hkd.insert(key)
        lk.unlock()
        typealias C = @convention(c) (AnyObject, Selector, AnyObject, AnyObject, Int, AnyObject?) -> Void
        typealias B = @convention(block) (AnyObject, AnyObject, AnyObject, Int, AnyObject?) -> Void
        Swzl.hk(c, s) { o in
            let f = unsafeBitCast(o, to: C.self)
            let b: B = { me, ses, t, code, r in
                var d: [String: Any] = ["dir": "recv", "type": "close", "opcode": 8, "code": code]
                if let r = r as? Data { d["reason"] = String(data: r, encoding: .utf8) ?? "" }
                NtEx.ev(t, d)
                f(me, s, ses, t, code, r)
            }
            return b
        }
    }
    func box(_ t: AnyObject, make: Bool = true) -> Bx? {
        if let b = objc_getAssociatedObject(t, kTb) as? Bx { return b }
        guard make else { return nil }
        let b = Bx()
        b.tk = t
        objc_setAssociatedObject(t, kTb, b, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
        return b
    }
    func att(_ t: AnyObject?, _ b: Bx) {
        guard let t = t else { return }
        b.tk = t
        if let ob = box(t, make: false) { if b.id == 0 { b.id = ob.id }; if ob.req == nil { ob.req = b.req }; return }
        objc_setAssociatedObject(t, kTb, b, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
    }
    func mk(_ t: AnyObject?, _ a: NSObject?, up: Data? = nil) {
        guard let t = t, let b = box(t) else { return }
        if let r = a as? NSURLRequest { b.req = r as URLRequest }
        else if let u = a as? NSURL { b.req = URLRequest(url: u as URL) }
        if let u = up { b.up = u }
    }
    @discardableResult
    func ens(_ b: Bx, _ t: URLSessionTask?) -> Int {
        if b.id != 0 { return b.id }
        if let o = b.tk, let ob = objc_getAssociatedObject(o, kTb) as? Bx, ob !== b, ob.id != 0 { b.id = ob.id; return b.id }
        guard NtIn.sh.on, !NtIn.sh.prx else { NtIn.sh.cnt("skippedOff"); return 0 }
        guard let req = t?.currentRequest ?? t?.originalRequest ?? b.req, let u = req.url else { NtIn.sh.cnt("noReq"); return 0 }
        let sc = u.scheme?.lowercased() ?? ""
        guard sc == "http" || sc == "https" || sc == "ws" || sc == "wss" else { return 0 }
        let us = u.absoluteString
        var body = req.httpBody ?? b.up
        if let x = body, x.count > 4_000_000 { body = x.prefix(4_000_000) }
        let ws = (t is URLSessionWebSocketTask) || sc == "ws" || sc == "wss"
        b.id = NLog.sh.add(url: us, mtd: ws ? "WS" : (req.httpMethod ?? "GET"), hdr: req.allHTTPHeaderFields ?? [:],
                               body: Ut.bstr(body), kind: ws ? "ws" : "http", cll: NtIn.sh.cll(us), rqSz: body?.count ?? 0)
        if ws, let o = b.tk { objc_setAssociatedObject(o, kAs, NSNumber(value: b.id), .OBJC_ASSOCIATION_RETAIN_NONATOMIC) }
        NtIn.sh.cnt("entries")
        return b.id
    }
    func res(_ me: AnyObject) {
        guard NtIn.sh.on, !NtIn.sh.prx, let t = me as? URLSessionTask else { return }
        NtIn.sh.cnt("resume")
        guard let b = box(t) else { return }
        if b.id != 0 { return }
        if t is URLSessionWebSocketTask, objc_getAssociatedObject(t, kAs) != nil { return }
        ses(t)
        ens(b, t)
    }
    func rcv(_ t: AnyObject, _ x: AnyObject?) {
        guard let b = box(t, make: false) else { NtIn.sh.cnt("orphanData"); return }
        guard let d = x as? Data else { return }
        b.tot += d.count
        if b.data.count < 4_000_000 { b.data.append(d) }
    }
    func dlf(_ t: AnyObject, _ x: AnyObject?) {
        guard let b = box(t, make: false), let u = x as? URL else { return }
        b.data = Self.rd(u) ?? b.data
        b.tot = ((try? FileManager.default.attributesOfItem(atPath: u.path))?[.size] as? NSNumber)?.intValue ?? b.data.count
    }
    static func rd(_ u: URL) -> Data? {
        guard let h = try? FileHandle(forReadingFrom: u) else { return nil }
        defer { try? h.close() }
        return try? h.read(upToCount: 512 * 1024)
    }
    func cmp(_ t: AnyObject, _ e: Error?) {
        guard let st = t as? URLSessionTask, let b = box(t, make: false) else { NtIn.sh.cnt("orphanComplete"); return }
        fin(b, st, nil, e, body: nil)
    }
    func fin(_ b: Bx, _ t: URLSessionTask?, _ r: URLResponse?, _ er: Error?, body: Data?) {
        let id = ens(b, t)
        guard id != 0 else { return }
        let resp = r ?? t?.response
        let http = resp as? HTTPURLResponse
        let bd: Data? = body ?? (b.data.isEmpty ? nil : b.data)
        let cur = t?.currentRequest
        let orig = t?.originalRequest ?? b.req
        NLog.sh.upd(id) { e in
            e.fin = true
            if e.dur == nil { e.dur = Date().timeIntervalSince(e.beg) }
            if let h = http {
                e.code = h.statusCode
                e.rsH = h.allHeaderFields.reduce(into: [String: String]()) { $0["\($1.key)"] = "\($1.value)" }
            }
            if let m = resp?.mimeType { e.mime = m }
            if let d = bd { e.sb(d); e.rsSz = max(b.tot, d.count) } else if b.tot > 0 { e.rsSz = b.tot }
            if http == nil, let l = resp?.expectedContentLength, l > 0, e.rsSz == 0 { e.rsSz = Int(l) }
            if let c = cur?.allHTTPHeaderFields, !c.isEmpty { e.rqH = c }
            if let cu = cur?.url?.absoluteString, let ou = orig?.url?.absoluteString, cu != ou { e.rdTo = cu }
            if let x = er { e.fail(x) }
        }
        if DyRc.sh.isr, let e = NLog.sh.ent(id) {
            DyRc.sh.rec("network", [
                "id": e.id, "correlationId": e.cid, "method": e.mtd, "url": e.url, "host": e.host,
                "status": e.code ?? 0, "durationMs": Int((e.dur ?? 0) * 1000),
                "ttfbMs": e.tm["ttfbMs"] ?? 0, "bytes": e.rsSz, "error": e.error ?? "", "redirectedFrom": e.rdf ?? 0
            ])
        }
    }
    func mtr(_ t: AnyObject, _ x: AnyObject?) {
        guard let b = box(t, make: false), let m = x as? URLSessionTaskMetrics else { return }
        let (d, tl) = NtIn.mtr(m)
        let st = t as? URLSessionTask
        let id = ens(b, st)
        guard id != 0 else { return }
        let ch = NtU.chn(m)
        NLog.sh.upd(id) { e in
            e.tm = d
            e.chn = ch
            for (k, v) in tl { e.tls[k] = v }
        }
        if let st = st, st.response != nil || st.error != nil, st.state == .completed || b.tot > 0 {
            fin(b, st, nil, st.error, body: nil)
        }
    }
    func wrap(_ h: AnyObject?, _ b: Bx, dl: Bool = false, conn: Bool = false) -> AnyObject? {
        guard let h = h else { return nil }
        let f = unsafeBitCast(h, to: HB.self)
        let w: HB = { x, r, e in
            var d: Data?
            var rs = r, er = e
            var xx = x
            if conn { rs = x; xx = r; er = e }
            if dl { if let u = xx as? URL { d = NtPs.rd(u) } } else { d = xx as? Data }
            NtPs.sh.fin(b, b.tk as? URLSessionTask, rs as? URLResponse, er as? Error, body: d)
            f(x, r, e)
        }
        NtIn.sh.cnt("wrapped")
        return unsafeBitCast(w, to: AnyObject.self)
    }
    func web() {
        guard NSClassFromString("WKWebView") != nil else { return }
        hook("WKWebView", "loadRequest:") { o in
            let f = unsafeBitCast(o, to: CW.self)
            let s = NSSelectorFromString("loadRequest:")
            let b: BW = { me, a in
                if let r = a as? NSURLRequest { NtPs.sh.wkq(r as URLRequest, "load") }
                if let d = hkvc(me, "navigationDelegate") { NtPs.sh.wk(d as AnyObject) }
                return f(me, s, a)
            }
            return b
        }
        hook("WKWebView", "setNavigationDelegate:") { o in
            typealias CD = @convention(c) (AnyObject, Selector, AnyObject?) -> Void
            typealias BD = @convention(block) (AnyObject, AnyObject?) -> Void
            let f = unsafeBitCast(o, to: CD.self)
            let s = NSSelectorFromString("setNavigationDelegate:")
            let b: BD = { me, d in
                if let d = d { NtPs.sh.wk(d) }
                f(me, s, d)
            }
            return b
        }
    }
    func wk(_ d: AnyObject) {
        guard let c = object_getClass(d), hcin(c), hsfc(c) else { return }
        let nm = "W|" + NSStringFromClass(c)
        lk.lock(); let seen = hkd.contains(nm); hkd.insert(nm); lk.unlock()
        if seen { return }
        dh(c, "webView:decidePolicyForNavigationAction:decisionHandler:", add: false) { a, _ in
            if let r = hkvc(a, "request") as? NSURLRequest { NtPs.sh.wkq(r as URLRequest, "nav") }
        }
        dh(c, "webView:decidePolicyForNavigationResponse:decisionHandler:", add: false) { a, _ in
            if let r = hkvc(a, "response") as? URLResponse { NtPs.sh.wks(r) }
        }
    }
    func wkq(_ r: URLRequest, _ why: String) {
        guard NtIn.sh.on, let u = r.url?.absoluteString, u.hasPrefix("http") else { return }
        lk.lock()
        if wkp[u] != nil { lk.unlock(); return }
        lk.unlock()
        let id = NLog.sh.add(url: u, mtd: r.httpMethod ?? "GET", hdr: r.allHTTPHeaderFields ?? [:],
                                 body: Ut.bstr(r.httpBody), kind: "webview", cll: [why])
        lk.lock()
        if wkp.count > 300 { wkp.removeAll() }
        wkp[u] = id
        lk.unlock()
        NtIn.sh.cnt("webview")
    }
    func wks(_ r: URLResponse) {
        guard NtIn.sh.on, let u = r.url?.absoluteString, u.hasPrefix("http") else { return }
        lk.lock(); let id = wkp.removeValue(forKey: u); lk.unlock()
        let h = r as? HTTPURLResponse
        let ap: (inout NEnt) -> Void = { e in
            e.fin = true
            e.mime = r.mimeType
            if let h = h {
                e.code = h.statusCode
                e.rsH = h.allHeaderFields.reduce(into: [String: String]()) { $0["\($1.key)"] = "\($1.value)" }
            }
            if r.expectedContentLength > 0 { e.rsSz = Int(r.expectedContentLength) }
            e.dur = Date().timeIntervalSince(e.beg)
        }
        if let id = id { NLog.sh.upd(id, ap) }
        else {
            let n = NLog.sh.add(url: u, mtd: "GET", hdr: [:], body: nil, kind: "webview", cll: ["response"])
            NLog.sh.upd(n, ap)
        }
    }
}
