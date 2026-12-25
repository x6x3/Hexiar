import Foundation
import Security
import CommonCrypto
struct NEnt {
    let id: Int
    let beg: Date
    var cid = UUID().uuidString
    var kind = "http"
    var url: String
    var mtd: String
    var rqH: [String: String]
    var rqB: String?
    var code: Int?
    var rsH: [String: String] = [:]
    var rsB: String?
    var mime: String?
    var rsSz: Int = 0
    var rqSz: Int = 0
    var dur: TimeInterval?
    var error: String?
    var fin = false
    var rdf: Int?
    var rdTo: String?
    var tm: [String: Any] = [:]
    var tls: [String: Any] = [:]
    var ws: [[String: Any]] = []
    var cll: [String] = []
    var host: String { URL(string: url)?.host ?? url }
    var path: String {
        guard let u = URL(string: url) else { return url }
        return u.path.isEmpty ? "/" : u.path
    }
    var qry: [[String: String]] {
        guard let c = URLComponents(string: url) else { return [] }
        return (c.queryItems ?? []).map { ["name": $0.name, "value": $0.value ?? ""] }
    }
    func dict() -> [String: Any] {
        var d: [String: Any] = [
            "id": id, "correlationId": cid, "kind": kind,
            "timestamp": Ut.iso(beg), "url": url, "host": host, "path": path,
            "method": mtd, "requestHeaders": rqH, "responseHeaders": rsH,
            "requestSize": rqSz, "responseSize": rsSz, "finished": fin
        ]
        if !qry.isEmpty { d["query"] = qry }
        if let v = rqB {
            d["requestBody"] = v
            if let j = Ut.jobj(v) { d["requestJSON"] = j }
            else if (rqH.first { $0.key.lowercased() == "content-type" }?.value ?? "").contains("x-www-form-urlencoded") {
                var c = URLComponents(); c.query = v
                d["requestForm"] = (c.queryItems ?? []).map { ["name": $0.name, "value": $0.value ?? ""] }
            }
        }
        if let v = code { d["statusCode"] = v }
        if let v = rsB {
            d["responseBody"] = v
            if let j = Ut.jobj(v) { d["responseJSON"] = j }
        }
        if let v = mime { d["mimeType"] = v }
        if let v = dur { d["durationMs"] = Int(v * 1000) }
        if let v = error { d["error"] = v }
        if let v = rdf { d["redirectedFrom"] = v }
        if let v = rdTo { d["redirectTo"] = v }
        if !tm.isEmpty { d["timing"] = tm }
        if !tls.isEmpty { d["tls"] = tls }
        if !ws.isEmpty { d["messages"] = ws }
        if let g = NetEx.grpc(self) { d["grpc"] = g }
        if let k = NetEx.hv(rsH, "keep-alive") { d["keepAlive"] = k }
        if !cll.isEmpty { d["caller"] = cll }
        return d
    }
    func detl() -> String {
        var s = "\(mtd) \(url)\n"
        s += "Started: \(Ut.iso(beg))\nCorrelation: \(cid)\n"
        if let c = code { s += "Status: \(c)\n" }
        if let d = dur { s += "Duration: \(Int(d * 1000)) ms\n" }
        if let e = error { s += "Error: \(e)\n" }
        if let r = rdf { s += "Redirected from: #\(r)\n" }
        if let r = rdTo { s += "Redirect to: \(r)\n" }
        if !tm.isEmpty {
            s += "\n--- Timing ---\n"
            for k in tm.keys.sorted() { s += "\(k): \(tm[k]!)\n" }
        }
        if !tls.isEmpty {
            s += "\n--- TLS ---\n"
            for k in tls.keys.sorted() { s += "\(k): \(tls[k]!)\n" }
        }
        s += "\n--- Request Headers ---\n"
        for k in rqH.keys.sorted() { s += "\(k): \(rqH[k]!)\n" }
        if let b = rqB { s += "\n--- Request Body ---\n\(b)\n" }
        s += "\n--- Response Headers ---\n"
        for k in rsH.keys.sorted() { s += "\(k): \(rsH[k]!)\n" }
        if let b = rsB { s += "\n--- Response Body (\(rsSz) bytes) ---\n\(b)\n" }
        if !ws.isEmpty {
            s += "\n--- WebSocket Messages ---\n"
            for m in ws { s += "\(m["dir"] ?? "") \(m["type"] ?? "") \(m["data"] ?? "")\n" }
        }
        if !cll.isEmpty { s += "\n--- Caller ---\n" + cll.joined(separator: "\n") + "\n" }
        return s
    }
    func har() -> [String: Any] {
        func nv(_ h: [String: String]) -> [[String: String]] { h.keys.sorted().map { ["name": $0, "value": h[$0]!] } }
        let ct = rqH.first { $0.key.lowercased() == "content-type" }?.value ?? ""
        var rq: [String: Any] = [
            "method": mtd, "url": url, "httpVersion": tm["httpVersion"] as? String ?? "HTTP/1.1",
            "cookies": [], "headers": nv(rqH), "queryString": qry,
            "headersSize": -1, "bodySize": rqSz
        ]
        if let b = rqB { rq["postData"] = ["mimeType": ct, "text": b] }
        let ms = Double(Int((dur ?? 0) * 1000))
        func t(_ k: String) -> Double { (tm[k] as? Double) ?? -1 }
        let rs: [String: Any] = [
            "status": code ?? 0, "statusText": HTTPURLResponse.localizedString(forStatusCode: code ?? 0),
            "httpVersion": tm["httpVersion"] as? String ?? "HTTP/1.1", "cookies": [], "headers": nv(rsH),
            "content": ["size": rsSz, "mimeType": mime ?? "", "text": rsB ?? ""],
            "redirectURL": rdTo ?? "", "headersSize": -1, "bodySize": rsSz
        ]
        var e: [String: Any] = [
            "startedDateTime": Ut.iso(beg), "time": ms, "request": rq, "response": rs, "cache": [:] as [String: Any],
            "timings": [
                "blocked": -1, "dns": t("dnsMs"), "connect": t("connectMs"), "ssl": t("tlsMs"),
                "send": t("sendMs"), "wait": t("ttfbMs"), "receive": t("receiveMs")
            ] as [String: Any],
            "_id": id, "_correlationId": cid, "_kind": kind
        ]
        if let a = tm["remoteAddress"] as? String { e["serverIPAddress"] = a }
        if let r = rdf { e["_redirectedFrom"] = r }
        if !tls.isEmpty { e["_tls"] = tls }
        if !ws.isEmpty { e["_webSocketMessages"] = ws }
        if let g = NetEx.grpc(self) { e["_grpc"] = g }
        if !cll.isEmpty { e["_caller"] = cll }
        if let er = error { e["_error"] = er }
        return e
    }
}
final class NLog {
    static let sh = NLog()
    private let lock = NSLock()
    private var itms: [NEnt] = []
    private var nId = 1
    private let maxE = 5000
    var ents: [NEnt] { lock.lock(); defer { lock.unlock() }; return itms }
    func ents(snc date: Date) -> [NEnt] { ents.filter { $0.beg >= date } }
    func add(url: String, mtd: String, hdr: [String: String], body: String?, kind: String = "http",
             from: Int? = nil, cll: [String] = [], rqSz: Int = 0) -> Int {
        lock.lock()
        let id = nId; nId += 1
        var e = NEnt(id: id, beg: Date(), url: url, mtd: mtd, rqH: hdr, rqB: body)
        e.kind = kind; e.rdf = from; e.cll = cll; e.rqSz = rqSz
        itms.append(e)
        if itms.count > maxE { itms.removeFirst(itms.count - maxE) }
        lock.unlock()
        ntf()
        return id
    }
    func upd(_ id: Int, _ f: (inout NEnt) -> Void) {
        lock.lock()
        if let i = itms.lastIndex(where: { $0.id == id }) { f(&itms[i]) }
        lock.unlock()
        ntf()
    }
    func ent(_ id: Int) -> NEnt? { ents.first { $0.id == id } }
    func wipe() { lock.lock(); itms.removeAll(); lock.unlock(); ntf() }
    func grp(_ list: [NEnt]? = nil) -> [[String: Any]] {
        var g = [String: [NEnt]]()
        for e in list ?? ents { g[e.host, default: []].append(e) }
        return g.map { k, v in
            let durs = v.compactMap { $0.dur }
            return [
                "host": k, "count": v.count,
                "bytes": v.reduce(0) { $0 + $1.rsSz },
                "errors": v.filter { $0.error != nil || ($0.code ?? 0) >= 400 }.count,
                "avgMs": durs.isEmpty ? 0 : Int(durs.reduce(0, +) / Double(durs.count) * 1000),
                "ids": v.map { $0.id }
            ] as [String: Any]
        }.sorted { ($0["count"] as? Int ?? 0) > ($1["count"] as? Int ?? 0) }
    }
    func har(_ list: [NEnt]? = nil) -> [String: Any] {
        ["log": [
            "version": "1.2",
            "creator": ["name": "Hexiar", "version": "1.0"],
            "pages": [], "entries": (list ?? ents).map { $0.har() }
        ] as [String: Any]]
    }
    func exp(_ list: [NEnt]? = nil) -> [String: Any] {
        let l = list ?? ents
        return ["requests": l.map { $0.dict() }, "byDomain": grp(l), "count": l.count, "connections": NetEx.cns(l), "diagnostics": NetIn.sh.diag()]
    }
    private func ntf() {
        DispatchQueue.main.async { NotificationCenter.default.post(name: .ntu, object: nil) }
    }
}
let kAsc = UnsafeRawPointer(bitPattern: 0x4858)!
final class NetIn {
    static let sh = NetIn()
    private var isIn = false
    private let lock = NSLock()
    private var _fr = false
    private var cal = [String: [String]]()
    var frc: Bool {
        get { lock.lock(); defer { lock.unlock() }; return _fr }
        set { lock.lock(); _fr = newValue; lock.unlock() }
    }
    var on: Bool { frc || Cfg.sh.non }
    func cll(_ u: String) -> [String] {
        lock.lock(); defer { lock.unlock() }
        return cal.removeValue(forKey: u) ?? []
    }
    func api(_ name: String, _ a: NSObject?, xtr: [String: Any] = [:]) {
        var url = "", mth = ""
        if let r = a as? NSURLRequest { url = r.url?.absoluteString ?? ""; mth = r.httpMethod ?? "GET" }
        else if let u = a as? NSURL { url = u.absoluteString ?? ""; mth = "GET" }
        if url.hasPrefix("http") || url.hasPrefix("ws") {
            let st = Thread.callStackSymbols.dropFirst(2).prefix(8).map { $0 }
            lock.lock()
            if cal.count > 400 { cal.removeAll() }
            cal[url] = st
            lock.unlock()
            if DyRec.sh.isr {
                var d: [String: Any] = ["call": name, "url": url, "method": mth, "callStack": st]
                for (k, v) in xtr { d[k] = v }
                DyRec.sh.rec("api", d)
            }
        }
    }
    var prx: Bool { Cfg.sh.prx }
    private var dlg = [String: Int]()
    private var dln = [String]()
    func log(_ s: String) {
        lock.lock()
        dln.append(Ut.iso(Date()) + " " + s)
        if dln.count > 400 { dln.removeFirst(100) }
        lock.unlock()
    }
    func cnt(_ k: String) {
        lock.lock(); dlg[k, default: 0] += 1; lock.unlock()
    }
    func diag() -> [String: Any] {
        lock.lock(); defer { lock.unlock() }
        return ["counters": dlg, "log": dln, "mode": Cfg.sh.prx ? "proxy" : "passive"]
    }
    func gpx() {
        guard prx else { return }
        URLProtocol.registerClass(NProt.self)
        let c = URLSessionConfiguration.default
        if !(c.protocolClasses ?? []).contains(where: { $0 == NProt.self }) {
            cnt("proxyMissing")
            log("proxy class missing from default configuration, reinjecting")
            NetIn.inj(into: c)
        }
    }
    static func mtr(_ m: URLSessionTaskMetrics) -> ([String: Any], [String: Any]) {
        guard let t = m.transactionMetrics.last else { return ([:], [:]) }
        func ms(_ a: Date?, _ b: Date?) -> Double? {
            guard let a = a, let b = b else { return nil }
            return (b.timeIntervalSince(a) * 1000 * 10).rounded() / 10
        }
        var d = [String: Any]()
        if let v = ms(t.domainLookupStartDate, t.domainLookupEndDate) { d["dnsMs"] = v }
        if let v = ms(t.connectStartDate, t.connectEndDate) { d["connectMs"] = v }
        if let v = ms(t.secureConnectionStartDate, t.secureConnectionEndDate) { d["tlsMs"] = v }
        if let v = ms(t.requestStartDate, t.requestEndDate) { d["sendMs"] = v }
        if let v = ms(t.requestEndDate, t.responseStartDate) { d["ttfbMs"] = v }
        if let v = ms(t.requestStartDate, t.responseStartDate) { d["ttfbFromSendMs"] = v }
        if let v = ms(t.responseStartDate, t.responseEndDate) { d["receiveMs"] = v }
        if let v = ms(t.fetchStartDate, t.responseEndDate) { d["totalMs"] = v }
        if let p = t.networkProtocolName {
            d["protocol"] = p
            d["httpVersion"] = p == "h2" ? "HTTP/2" : (p == "h3" ? "HTTP/3" : p.uppercased())
        }
        d["reused"] = t.isReusedConnection
        d["proxy"] = t.isProxyConnection
        d["cellular"] = t.isCellular
        d["expensive"] = t.isExpensive
        d["resourceFetchType"] = t.resourceFetchType.rawValue
        d["redirectCount"] = m.redirectCount
        if let a = t.remoteAddress { d["remoteAddress"] = a }
        if let p = t.remotePort { d["remotePort"] = p }
        if let a = t.localAddress { d["localAddress"] = a }
        if let p = t.localPort { d["localPort"] = p }
        if let a = t.remoteAddress, let b = t.localAddress {
            d["connId"] = "\(b):\(t.localPort ?? 0)>\(a):\(t.remotePort ?? 0)"
        }
        d["multipath"] = t.isMultipath
        d["transactions"] = m.transactionMetrics.count
        d["reqHeaderBytes"] = Int(t.countOfRequestHeaderBytesSent)
        d["reqBodyBytes"] = Int(t.countOfRequestBodyBytesSent)
        d["rspHeaderBytes"] = Int(t.countOfResponseHeaderBytesReceived)
        d["rspBodyBytes"] = Int(t.countOfResponseBodyBytesReceived)
        var tl = [String: Any]()
        if let v = t.negotiatedTLSProtocolVersion { tl["version"] = Ut.hex(UInt(v.rawValue)) }
        if let v = t.negotiatedTLSCipherSuite { tl["cipher"] = Ut.hex(UInt(v.rawValue)) }
        return (d, tl)
    }
    func ini() {
        guard !isIn else { return }
        isIn = true
        let ps = NetPs.sh
        if prx {
            URLProtocol.registerClass(NProt.self)
            let cfg: AnyClass = URLSessionConfiguration.self
            Swzl.sw(cfg, NSSelectorFromString("defaultSessionConfiguration"), NSSelectorFromString("x_dsc"), cm: true)
            Swzl.sw(cfg, NSSelectorFromString("ephemeralSessionConfiguration"), NSSelectorFromString("x_esc"), cm: true)
            Swzl.sw(URLSession.self, NSSelectorFromString("sessionWithConfiguration:delegate:delegateQueue:"),
                    NSSelectorFromString("x_swc:delegate:delegateQueue:"), cm: true)
            typealias CP = @convention(c) (AnyObject, Selector, NSArray?) -> Void
            typealias BP = @convention(block) (AnyObject, NSArray?) -> Void
            let sp = NSSelectorFromString("setProtocolClasses:")
            ps.hook("NSURLSessionConfiguration", "setProtocolClasses:") { o in
                let f = unsafeBitCast(o, to: CP.self)
                let b: BP = { me, a in
                    var l = (a as? [AnyObject]) ?? []
                    if !l.contains(where: { $0 === NProt.self }) { l.insert(NProt.self, at: 0) }
                    f(me, sp, l as NSArray)
                }
                return b
            }
        }
        typealias C1 = @convention(c) (AnyObject, Selector, NSObject) -> AnyObject?
        typealias B1 = @convention(block) (AnyObject, NSObject) -> AnyObject?
        typealias C2 = @convention(c) (AnyObject, Selector, NSObject, AnyObject?) -> AnyObject?
        typealias B2 = @convention(block) (AnyObject, NSObject, AnyObject?) -> AnyObject?
        typealias C3 = @convention(c) (AnyObject, Selector, NSObject, AnyObject?, AnyObject?) -> AnyObject?
        typealias B3 = @convention(block) (AnyObject, NSObject, AnyObject?, AnyObject?) -> AnyObject?
        let sc = "NSURLSession"
        func h1(_ n: String) {
            let s = NSSelectorFromString(n)
            ps.hook(sc, n) { o in
                let f = unsafeBitCast(o, to: C1.self)
                let b: B1 = { me, a in
                    NetIn.sh.api(n, a)
                    let t = f(me, s, a)
                    ps.mk(t, a)
                    return t
                }
                return b
            }
        }
        func h2(_ n: String, handler: Bool, dl: Bool = false) {
            let s = NSSelectorFromString(n)
            ps.hook(sc, n) { o in
                let f = unsafeBitCast(o, to: C2.self)
                let b: B2 = { me, a, x in
                    var e = [String: Any]()
                    if handler {
                        if let sg = hbsg(x) { e["blockSig"] = sg }
                        if let iv = hbin(x), let l = RtIns.loc(iv) { e["blockImage"] = l.img; e["blockOffset"] = Ut.hex(l.off) }
                    }
                    NetIn.sh.api(n, a, xtr: e)
                    if handler {
                        let bx = Bx()
                        if let r = a as? NSURLRequest { bx.req = r as URLRequest } else if let u = a as? NSURL { bx.req = URLRequest(url: u as URL) }
                        let t = f(me, s, a, ps.wrap(x, bx, dl: dl) ?? x)
                        ps.att(t, bx)
                        return t
                    }
                    let t = f(me, s, a, x)
                    ps.mk(t, a, up: x as? Data)
                    return t
                }
                return b
            }
        }
        func h3(_ n: String) {
            let s = NSSelectorFromString(n)
            ps.hook(sc, n) { o in
                let f = unsafeBitCast(o, to: C3.self)
                let b: B3 = { me, a, x, y in
                    var e = [String: Any]()
                    if let sg = hbsg(y) { e["blockSig"] = sg }
                    NetIn.sh.api(n, a, xtr: e)
                    let bx = Bx()
                    if let r = a as? NSURLRequest { bx.req = r as URLRequest }
                    bx.up = x as? Data
                    let t = f(me, s, a, x, ps.wrap(y, bx) ?? y)
                    ps.att(t, bx)
                    return t
                }
                return b
            }
        }
        h1("dataTaskWithRequest:")
        h1("dataTaskWithURL:")
        h1("downloadTaskWithRequest:")
        h1("downloadTaskWithURL:")
        h1("uploadTaskWithStreamedRequest:")
        h1("downloadTaskWithResumeData:")
        h2("dataTaskWithRequest:completionHandler:", handler: true)
        h2("dataTaskWithURL:completionHandler:", handler: true)
        h2("downloadTaskWithRequest:completionHandler:", handler: true, dl: true)
        h2("downloadTaskWithURL:completionHandler:", handler: true, dl: true)
        h2("uploadTaskWithRequest:fromData:", handler: false)
        h2("uploadTaskWithRequest:fromFile:", handler: false)
        h3("uploadTaskWithRequest:fromData:completionHandler:")
        h3("uploadTaskWithRequest:fromFile:completionHandler:")
        typealias CR0 = @convention(c) (AnyObject, Selector) -> Void
        typealias BR0 = @convention(block) (AnyObject) -> Void
        let rs = NSSelectorFromString("resume")
        for cn in ["NSURLSessionTask", "__NSCFLocalSessionTask", "__NSCFLocalDataTask", "__NSCFLocalDownloadTask", "__NSCFLocalUploadTask"] {
            ps.hook(cn, "resume") { o in
                let f = unsafeBitCast(o, to: CR0.self)
                let b: BR0 = { me in
                    NetPs.sh.res(me)
                    f(me, rs)
                }
                return b
            }
        }
        for n in ["webSocketTaskWithURL:", "webSocketTaskWithRequest:"] {
            let s = NSSelectorFromString(n)
            ps.hook(sc, n) { o in
                let f = unsafeBitCast(o, to: C1.self)
                let b: B1 = { me, a in
                    let t = f(me, s, a)
                    NetIn.sh.api(n, a)
                    var url = "", hd = [String: String]()
                    if let r = a as? NSURLRequest { url = r.url?.absoluteString ?? ""; hd = r.allHTTPHeaderFields ?? [:] }
                    else if let u = a as? NSURL { url = u.absoluteString ?? "" }
                    if let t = t, NetIn.sh.on {
                        let id = NLog.sh.add(url: url, mtd: "WS", hdr: hd, body: nil, kind: "ws",
                                                 cll: NetIn.sh.cll(url))
                        objc_setAssociatedObject(t, kAsc, NSNumber(value: id), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    }
                    return t
                }
                return b
            }
        }
        wsh()
        NetEx.ini()
        typealias CQ = @convention(c) (AnyObject, Selector, NSObject, AnyObject?, AnyObject?) -> Void
        typealias BQ = @convention(block) (AnyObject, NSObject, AnyObject?, AnyObject?) -> Void
        let cs = NSSelectorFromString("sendAsynchronousRequest:queue:completionHandler:")
        ps.hook("NSURLConnection", "sendAsynchronousRequest:queue:completionHandler:", meta: true) { o in
            let f = unsafeBitCast(o, to: CQ.self)
            let b: BQ = { me, a, q, h in
                NetIn.sh.api("NSURLConnection sendAsynchronousRequest", a)
                let bx = Bx()
                if let r = a as? NSURLRequest { bx.req = r as URLRequest }
                f(me, cs, a, q, ps.wrap(h, bx, conn: true) ?? h)
            }
            return b
        }
        typealias CC = @convention(c) (AnyObject, Selector, NSObject, AnyObject?, AnyObject?) -> AnyObject?
        typealias BB = @convention(block) (AnyObject, NSObject, AnyObject?, AnyObject?) -> AnyObject?
        for (n, meta) in [("connectionWithRequest:delegate:", true), ("initWithRequest:delegate:startImmediately:", false), ("initWithRequest:delegate:", false)] {
            let s = NSSelectorFromString(n)
            ps.hook("NSURLConnection", n, meta: meta) { o in
                let f = unsafeBitCast(o, to: CC.self)
                let b: BB = { me, a, x, y in
                    NetIn.sh.api("NSURLConnection " + n, a)
                    return f(me, s, a, x, y)
                }
                return b
            }
        }
        typealias CS5 = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?, AnyObject?) -> AnyObject?
        typealias BS5 = @convention(block) (AnyObject, AnyObject?, AnyObject?, AnyObject?) -> AnyObject?
        let ss = NSSelectorFromString("sessionWithConfiguration:delegate:delegateQueue:")
        ps.hook(sc, "sessionWithConfiguration:delegate:delegateQueue:", meta: true) { o in
            let f = unsafeBitCast(o, to: CS5.self)
            let b: BS5 = { me, c, d, q in
                if let d = d { NetPs.sh.del(d) }
                return f(me, ss, c, d, q)
            }
            return b
        }
        ps.web()
        ps.wch()
        log("setup done mode=\(prx ? "proxy" : "passive")")
    }
    private func wsh() {
        guard let wc: AnyClass = NSClassFromString("NSURLSessionWebSocketTask") else { return }
        typealias CS = @convention(c) (AnyObject, Selector, AnyObject, AnyObject) -> Void
        typealias BS = @convention(block) (AnyObject, AnyObject, AnyObject) -> Void
        let ss = NSSelectorFromString("sendMessage:completionHandler:")
        Swzl.hk(wc, ss) { o in
            let f = unsafeBitCast(o, to: CS.self)
            let b: BS = { me, m, h in
                NetIn.sh.wsl(me, "send", m)
                f(me, ss, m, h)
            }
            return b
        }
        typealias CR = @convention(c) (AnyObject, Selector, @escaping @convention(block) (AnyObject?, NSError?) -> Void) -> Void
        typealias BR = @convention(block) (AnyObject, @escaping @convention(block) (AnyObject?, NSError?) -> Void) -> Void
        let rs = NSSelectorFromString("receiveMessageWithCompletionHandler:")
        Swzl.hk(wc, rs) { o in
            let f = unsafeBitCast(o, to: CR.self)
            let b: BR = { me, h in
                let w: @convention(block) (AnyObject?, NSError?) -> Void = { m, e in
                    if let m = m { NetIn.sh.wsl(me, "recv", m) }
                    h(m, e)
                }
                f(me, rs, w)
            }
            return b
        }
    }
    func wsl(_ t: AnyObject, _ dir: String, _ m: AnyObject) {
        var d: [String: Any] = ["dir": dir, "t": Ut.iso(Date())]
        if let o = m as? NSObject {
            let ks = NSSelectorFromString("string"), kd = NSSelectorFromString("data")
            if o.responds(to: ks), let s = o.value(forKey: "string") as? String { d["type"] = "text"; d["data"] = String(s.prefix(65536)) }
            else if o.responds(to: kd), let x = o.value(forKey: "data") as? Data {
                d["type"] = "binary"; d["size"] = x.count
                d["data"] = Ut.bstr(x, lim: 65536) ?? ""
            }
        }
        if let x = d["data"] as? String { d["size"] = d["size"] ?? x.utf8.count; d["opcode"] = (d["type"] as? String) == "text" ? 1 : 2 }
        if let o = m as? NSObject, o.responds(to: NSSelectorFromString("data")), let x = o.value(forKey: "data") as? Data {
            d["hex"] = x.prefix(64).map { String(format: "%02x", $0) }.joined()
            if let pb = Pb.dec([UInt8](x.prefix(65536))), !pb.isEmpty { d["protobuf"] = pb }
        }
        if let n = objc_getAssociatedObject(t, kAsc) as? NSNumber {
            NLog.sh.upd(n.intValue) { e in
                e.ws.append(d)
                if e.ws.count > 2000 { e.ws.removeFirst() }
                e.fin = false
            }
        }
        if DyRec.sh.isr { DyRec.sh.rec("websocket", d) }
    }
    static func inj(into c: URLSessionConfiguration) {
        var p = c.protocolClasses ?? []
        if !p.contains(where: { $0 == NProt.self }) {
            p.insert(NProt.self, at: 0)
            c.protocolClasses = p
        }
    }
}
extension URLSessionConfiguration {
    @objc(x_dsc) class func xd() -> URLSessionConfiguration {
        let c = xd()
        NetIn.inj(into: c)
        return c
    }
    @objc(x_esc) class func xe() -> URLSessionConfiguration {
        let c = xe()
        NetIn.inj(into: c)
        return c
    }
}
extension URLSession {
    @objc(x_swc:delegate:delegateQueue:)
    class func xs(configuration: URLSessionConfiguration, delegate: URLSessionDelegate?, delegateQueue: OperationQueue?) -> URLSession {
        if configuration.identifier == nil, let copy = configuration.copy() as? URLSessionConfiguration {
            NetIn.inj(into: copy)
            return xs(configuration: copy, delegate: delegate, delegateQueue: delegateQueue)
        }
        return xs(configuration: configuration, delegate: delegate, delegateQueue: delegateQueue)
    }
}
final class NProt: URLProtocol, URLSessionDataDelegate {
    private static let hKey = "Hexiar.handled"
    private static let rKey = "Hexiar.from"
    private var ses: URLSession?
    private var tsk: URLSessionDataTask?
    private var eId = 0
    private var rcv = Data()
    private var tot = 0
    private var rdr = false
    private var stt = Date()
    private var tls = [String: Any]()
    override class func canInit(with request: URLRequest) -> Bool {
        guard NetIn.sh.prx, NetIn.sh.on else { return false }
        guard let scheme = request.url?.scheme?.lowercased(), scheme == "http" || scheme == "https" else { return false }
        return URLProtocol.property(forKey: hKey, in: request) == nil
    }
    override class func canonicalRequest(for request: URLRequest) -> URLRequest { request }
    private func rbd(_ req: URLRequest) -> Data? {
        if let b = req.httpBody { return b }
        guard let stm = req.httpBodyStream else { return nil }
        var data = Data()
        stm.open()
        defer { stm.close() }
        var buf = [UInt8](repeating: 0, count: 16 * 1024)
        while stm.hasBytesAvailable {
            let n = stm.read(&buf, maxLength: buf.count)
            if n <= 0 { break }
            data.append(buf, count: n)
        }
        return data
    }
    override func startLoading() {
        stt = Date()
        let body = rbd(request)
        guard let mr = (request as NSURLRequest).mutableCopy() as? NSMutableURLRequest else {
            client?.urlProtocol(self, didFailWithError: URLError(.badURL))
            return
        }
        URLProtocol.setProperty(true, forKey: NProt.hKey, in: mr)
        if let body = body { mr.httpBodyStream = nil; mr.httpBody = body }
        let u = request.url?.absoluteString ?? ""
        let from = (URLProtocol.property(forKey: NProt.rKey, in: request) as? NSNumber)?.intValue
        eId = NLog.sh.add(
            url: u, mtd: request.httpMethod ?? "GET",
            hdr: request.allHTTPHeaderFields ?? [:], body: Ut.bstr(body),
            from: from, cll: NetIn.sh.cll(u), rqSz: body?.count ?? 0)
        let cfg = URLSessionConfiguration.default
        cfg.protocolClasses = []
        cfg.timeoutIntervalForRequest = request.timeoutInterval
        let q = OperationQueue(); q.maxConcurrentOperationCount = 1
        ses = URLSession(configuration: cfg, delegate: self, delegateQueue: q)
        tsk = ses?.dataTask(with: mr as URLRequest)
        tsk?.resume()
    }
    override func stopLoading() {
        tsk?.cancel()
        ses?.invalidateAndCancel()
        tsk = nil
        ses = nil
    }
    private func wrap(_ response: URLResponse?, error: Error?, loc: String? = nil) {
        let http = response as? HTTPURLResponse
        let data = rcv
        let stt = self.stt
        let n = tot
        let tl = tls
        NLog.sh.upd(eId) { e in
            e.fin = true
            e.dur = Date().timeIntervalSince(stt)
            e.rsSz = n
            e.rsB = Ut.bstr(data)
            for (k, v) in tl { e.tls[k] = v }
            if let h = http {
                e.code = h.statusCode
                e.rsH = h.allHeaderFields.reduce(into: [String: String]()) { $0["\($1.key)"] = "\($1.value)" }
            }
            e.rdTo = loc
            e.mime = response?.mimeType
            if let err = error { e.error = err.localizedDescription }
        }
        if DyRec.sh.isr, let e = NLog.sh.ent(eId) {
            DyRec.sh.rec("network", [
                "id": e.id, "correlationId": e.cid, "method": e.mtd, "url": e.url, "host": e.host,
                "status": e.code ?? 0, "durationMs": Int((e.dur ?? 0) * 1000),
                "ttfbMs": e.tm["ttfbMs"] ?? 0, "bytes": e.rsSz, "error": e.error ?? "",
                "redirectedFrom": e.rdf ?? 0
            ])
        }
    }
    func urlSession(_ s: URLSession, dataTask: URLSessionDataTask, didReceive response: URLResponse,
                    completionHandler: @escaping (URLSession.ResponseDisposition) -> Void) {
        client?.urlProtocol(self, didReceive: response, cacheStoragePolicy: .notAllowed)
        if let h = response as? HTTPURLResponse {
            NLog.sh.upd(eId) { $0.code = h.statusCode }
        }
        completionHandler(.allow)
    }
    func urlSession(_ s: URLSession, dataTask: URLSessionDataTask, didReceive data: Data) {
        tot += data.count
        if rcv.count < 4_000_000 { rcv.append(data) }
        client?.urlProtocol(self, didLoad: data)
    }
    func urlSession(_ s: URLSession, task: URLSessionTask, willPerformHTTPRedirection response: HTTPURLResponse,
                    newRequest request: URLRequest, completionHandler: @escaping (URLRequest?) -> Void) {
        rdr = true
        wrap(response, error: nil, loc: request.url?.absoluteString)
        guard let mr = (request as NSURLRequest).mutableCopy() as? NSMutableURLRequest else {
            completionHandler(nil)
            return
        }
        URLProtocol.setProperty(NSNumber(value: eId), forKey: NProt.rKey, in: mr)
        client?.urlProtocol(self, wasRedirectedTo: mr as URLRequest, redirectResponse: response)
        completionHandler(nil)
    }
    func urlSession(_ s: URLSession, task: URLSessionTask, didFinishCollecting m: URLSessionTaskMetrics) {
        let (d, tl) = NetIn.mtr(m)
        if d.isEmpty { return }
        NLog.sh.upd(eId) { e in
            e.tm = d
            for (k, v) in tl { e.tls[k] = v }
        }
    }
    func urlSession(_ s: URLSession, task: URLSessionTask, didCompleteWithError error: Error?) {
        if rdr { return }
        wrap(task.response, error: error)
        if let e = error as NSError?, e.code == NSURLErrorCancelled { return }
        if let e = error { client?.urlProtocol(self, didFailWithError: e) }
        else { client?.urlProtocolDidFinishLoading(self) }
    }
    func urlSession(_ s: URLSession, didReceive chl: URLAuthenticationChallenge,
                    completionHandler: @escaping (URLSession.AuthChallengeDisposition, URLCredential?) -> Void) {
        let ps = chl.protectionSpace
        if ps.authenticationMethod == NSURLAuthenticationMethodServerTrust, let tr = ps.serverTrust {
            var d: [String: Any] = ["host": ps.host, "port": ps.port, "proto": ps.protocol ?? ""]
            var err: CFError?
            d["trusted"] = SecTrustEvaluateWithError(tr, &err)
            if let e = err { d["trustError"] = CFErrorCopyDescription(e) as String? ?? "" }
            var chn = [[String: Any]]()
            for c in (SecTrustCopyCertificateChain(tr) as? [SecCertificate]) ?? [] {
                var ci: [String: Any] = ["subject": SecCertificateCopySubjectSummary(c) as String? ?? ""]
                let data = SecCertificateCopyData(c) as Data
                var h = [UInt8](repeating: 0, count: Int(CC_SHA256_DIGEST_LENGTH))
                data.withUnsafeBytes { _ = CC_SHA256($0.baseAddress, CC_LONG(data.count), &h) }
                ci["sha256"] = h.map { String(format: "%02x", $0) }.joined()
                ci["size"] = data.count
                if let k = SecCertificateCopyKey(c), let a = SecKeyCopyAttributes(k) as? [String: Any] {
                    ci["keySize"] = a[kSecAttrKeySizeInBits as String] ?? 0
                    ci["keyType"] = "\(a[kSecAttrKeyType as String] ?? "")"
                }
                chn.append(ci)
            }
            d["chain"] = chn
            tls = d
        }
        completionHandler(.performDefaultHandling, nil)
    }
}
