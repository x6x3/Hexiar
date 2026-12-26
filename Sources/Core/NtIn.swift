import UIKit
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
    var ecat: String?
    var ecod: Int?
    var chn: [[String: Any]] = []
    var dec: String?
    var dsz = 0
    var pin = false
    var gql: String?
    var did: String?
    var srf: String?
    var cat: String {
        if kind == "ws" || kind == "socket" { return "other" }
        let p = path.lowercased()
        if gql != nil || p.contains("graphql") { return "graphql" }
        let m = (mime ?? NtEx.hv(rsH, "content-type") ?? "").lowercased()
        let h = host.lowercased()
        if m.hasPrefix("image/") || m.hasPrefix("video/") || m.hasPrefix("audio/") { return "media" }
        if h.hasSuffix("fbcdn.net") || h.hasSuffix("cdninstagram.com") || h.hasSuffix("fbsbx.com") { return "media" }
        for x in [".jpg", ".jpeg", ".png", ".webp", ".gif", ".heic", ".mp4", ".m4v", ".mov", ".m4a", ".mp3", ".aac", ".m3u8", ".ts"] where p.hasSuffix(x) { return "media" }
        if p.contains("/api/") || p.hasPrefix("/api") || p.hasPrefix("/v1") || p.hasPrefix("/v2") || m.contains("json") { return "api" }
        return "other"
    }
    var isErr: Bool { error != nil || (code ?? 0) >= 400 }
    var title: String {
        if let g = gql, !g.isEmpty { return g }
        return path.isEmpty ? url : path
    }
    var host: String { URL(string: url)?.host ?? url }
    var path: String {
        guard let u = URL(string: url) else { return url }
        return u.path.isEmpty ? "/" : u.path
    }
    var qry: [[String: String]] {
        guard let c = URLComponents(string: url) else { return [] }
        return (c.queryItems ?? []).map { ["name": $0.name, "value": $0.value ?? ""] }
    }
    mutating func fail(_ x: Error) {
        let n = x as NSError
        ecod = n.code
        error = n.code == NSURLErrorCancelled ? "cancelled" : x.localizedDescription
        let c = NtU.ecat(n)
        ecat = (pin && c == "cancelled") ? "pinning" : c
    }
    mutating func sb(_ d: Data) {
        let en = NtEx.hv(rsH, "content-encoding")
        if let x = NtU.dcmp(d, en) {
            rsB = Ut.bstr(x); dec = en ?? "auto"; dsz = x.count
        } else { rsB = Ut.bstr(d) }
    }
    func dict() -> [String: Any] {
        var d: [String: Any] = [
            "id": id, "correlationId": cid, "kind": kind, "category": cat,
            "timestamp": Ut.iso(beg), "url": url, "host": host, "path": path,
            "method": mtd, "requestHeaders": rqH, "responseHeaders": rsH,
            "requestSize": rqSz, "responseSize": rsSz, "finished": fin
        ]
        if !qry.isEmpty { d["query"] = qry }
        if let v = rqB {
            d["requestBody"] = v
            if let f = NtU.pty(v, NtEx.hv(rqH, "content-type")) { d["requestFormatted"] = f }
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
            else if let f = NtU.pty(v, mime) { d["responseFormatted"] = f }
        }
        if let v = mime { d["mimeType"] = v }
        if let v = dur { d["durationMs"] = Int(v * 1000) }
        if let v = error { d["error"] = v }
        if let v = ecat { d["errorCategory"] = v }
        if let v = ecod { d["errorCode"] = v }
        if let v = dec { d["decompressed"] = ["encoding": v, "decodedSize": dsz] as [String: Any] }
        if pin { d["pinningBlocked"] = true }
        if let v = gql { d["graphqlName"] = v }
        if let v = did { d["graphqlDocId"] = v }
        if let v = srf { d["surface"] = v }
        if !chn.isEmpty { d["chain"] = chn }
        if let p = tm["protocol"] as? String { d["protocol"] = p }
        let rc = NtU.ckp(NtEx.hv(rqH, "cookie")), sc = NtU.rck(rsH, url).map { NtU.cdc($0) }
        if !rc.isEmpty || !sc.isEmpty { d["cookies"] = ["request": rc, "response": sc] as [String: Any] }
        if let v = rdf { d["redirectedFrom"] = v }
        if let v = rdTo { d["redirectTo"] = v }
        if !tm.isEmpty { d["timing"] = tm }
        if !tls.isEmpty { d["tls"] = tls }
        if !ws.isEmpty { d["messages"] = ws }
        if let g = NtEx.grpc(self) { d["grpc"] = g }
        if let k = NtEx.hv(rsH, "keep-alive") { d["keepAlive"] = k }
        if !cll.isEmpty { d["caller"] = cll }
        return d
    }
    func detl() -> String {
        var s = "\(mtd) \(url)\n"
        s += "Started: \(Ut.iso(beg))\nCorrelation: \(cid)\n"
        if let c = code { s += "Status: \(c)\n" }
        if let d = dur { s += "Duration: \(Int(d * 1000)) ms\n" }
        if let e = error { s += "Error: \(e) [\(ecat ?? "?")]\n" }
        if pin { s += "Pinning: blocked by app trust check\n" }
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
        if let b = rqB { s += "\n--- Request Body ---\n\(NtU.pty(b, NtEx.hv(rqH, "content-type")) ?? b)\n" }
        s += "\n--- Response Headers ---\n"
        for k in rsH.keys.sorted() { s += "\(k): \(rsH[k]!)\n" }
        if let b = rsB { s += "\n--- Response Body (\(rsSz) bytes\(dec.map { ", decoded from " + $0 } ?? "")) ---\n\(NtU.pty(b, mime) ?? b)\n" }
        if !chn.isEmpty {
            s += "\n--- Redirect Chain ---\n"
            for (i, h) in chn.enumerated() { s += "#\(i) \(h["method"] ?? "") \(h["url"] ?? "") -> \(h["status"] ?? "-")\n" }
        }
        if !ws.isEmpty {
            s += "\n--- WebSocket Messages ---\n"
            for m in ws { s += "\(m["dir"] ?? "") \(m["type"] ?? "") \(m["data"] ?? "")\n" }
        }
        if !cll.isEmpty { s += "\n--- Caller ---\n" + cll.joined(separator: "\n") + "\n" }
        return s
    }
    func har(hop: Int? = nil) -> [String: Any] {
        func nv(_ h: [String: String]) -> [[String: String]] { h.keys.sorted().map { ["name": $0, "value": h[$0] ?? ""] } }
        let pr = tm["protocol"] as? String ?? ""
        let h2 = pr == "h2" || pr == "h3"
        let ver = tm["httpVersion"] as? String ?? "HTTP/1.1"
        var u = url, m = mtd, rh = rqH, sh = rsH, st = code ?? 0, rd = rdTo ?? "", ms = Double(Int((dur ?? 0) * 1000))
        var beg2 = beg
        if let i = hop, i < chn.count {
            let c = chn[i]
            u = c["url"] as? String ?? url; m = c["method"] as? String ?? mtd
            rh = c["requestHeaders"] as? [String: String] ?? [:]; sh = c["responseHeaders"] as? [String: String] ?? [:]
            st = c["status"] as? Int ?? 0
            rd = i + 1 < chn.count ? (chn[i + 1]["url"] as? String ?? "") : ""
            ms = c["ms"] as? Double ?? 0
            beg2 = beg.addingTimeInterval(Double(i) * 0.001)
        }
        let uu = URL(string: u)
        var rqL = nv(rh), rsL = nv(sh)
        if h2, let x = uu {
            let au = x.host.map { $0 + (x.port.map { ":\($0)" } ?? "") } ?? ""
            let pt = (x.path.isEmpty ? "/" : x.path) + (x.query.map { "?" + $0 } ?? "")
            rqL = [[":method", m], [":authority", au], [":scheme", x.scheme ?? "https"], [":path", pt]].map { ["name": $0[0], "value": $0[1]] } + rqL
            rsL = [["name": ":status", "value": "\(st)"]] + rsL
        }
        let ct = NtEx.hv(rh, "content-type") ?? ""
        let rqC = NtU.ckp(NtEx.hv(rh, "cookie")).map { ["name": $0["name"] ?? "", "value": $0["value"] ?? ""] }
        let rsC: [[String: Any]] = NtU.rck(sh, u).map { c in
            var o: [String: Any] = ["name": c.name, "value": c.value, "path": c.path, "domain": c.domain, "httpOnly": c.isHTTPOnly, "secure": c.isSecure]
            if let x = c.expiresDate { o["expires"] = Ut.iso(x) }
            return o
        }
        var rq: [String: Any] = [
            "method": m, "url": u, "httpVersion": ver, "cookies": rqC, "headers": rqL,
            "queryString": URLComponents(string: u)?.queryItems?.map { ["name": $0.name, "value": $0.value ?? ""] } ?? [],
            "headersSize": hop == nil ? (tm["reqHeaderBytes"] as? Int ?? -1) : -1, "bodySize": hop == nil ? (tm["reqBodyBytes"] as? Int ?? rqSz) : 0
        ]
        if hop == nil, let b = rqB { rq["postData"] = ["mimeType": ct, "text": b] }
        func t(_ k: String) -> Double { hop == nil ? ((tm[k] as? Double) ?? -1) : -1 }
        var cn: [String: Any] = ["size": hop == nil ? rsSz : 0, "mimeType": hop == nil ? (mime ?? "") : ""]
        if hop == nil { cn["text"] = rsB ?? ""; if dec != nil { cn["compression"] = max(0, rsSz - dsz) } }
        let rs: [String: Any] = [
            "status": st, "statusText": HTTPURLResponse.localizedString(forStatusCode: st),
            "httpVersion": ver, "cookies": rsC, "headers": rsL, "content": cn,
            "redirectURL": rd, "headersSize": hop == nil ? (tm["rspHeaderBytes"] as? Int ?? -1) : -1,
            "bodySize": hop == nil ? (tm["rspBodyBytes"] as? Int ?? rsSz) : 0
        ]
        var e: [String: Any] = [
            "startedDateTime": Ut.iso(beg2), "time": ms, "request": rq, "response": rs, "cache": [:] as [String: Any],
            "timings": [
                "blocked": t("blockedMs"), "dns": t("dnsMs"), "connect": t("connectMs"), "ssl": t("tlsMs"),
                "send": t("sendMs"), "wait": t("ttfbMs"), "receive": t("receiveMs")
            ] as [String: Any],
            "_id": id, "_correlationId": cid, "_kind": kind
        ]
        if let i = hop { e["_hop"] = i }
        if let a = tm["remoteAddress"] as? String { e["serverIPAddress"] = a }
        if let p = tm["connId"] as? String { e["connection"] = p }
        if !pr.isEmpty { e["_protocol"] = pr }
        if hop != nil { return e }
        if let r = rdf { e["_redirectedFrom"] = r }
        if !tls.isEmpty { e["_tls"] = tls }
        if !ws.isEmpty { e["_webSocketMessages"] = ws }
        if let g = NtEx.grpc(self) { e["_grpc"] = g }
        if !cll.isEmpty { e["_caller"] = cll }
        if let er = error { e["_error"] = er; e["_errorCategory"] = ecat ?? "other" }
        if pin { e["_pinningBlocked"] = true }
        return e
    }
}
final class NLog {
    static let sh = NLog()
    private let lock = NSLock()
    private var itms: [NEnt] = []
    private var nId = 1
    private let maxE = 1000
    private let bud = 48 * 1024 * 1024
    private var wst = Date.distantPast
    private var wct = 0
    var drp = 0
    private var mwo: NSObjectProtocol?
    init() {
        mwo = NotificationCenter.default.addObserver(forName: UIApplication.didReceiveMemoryWarningNotification, object: nil, queue: nil) { [weak self] _ in self?.shd() }
    }
    private func shd() {
        lock.lock()
        for i in 0..<(itms.count / 2) { itms[i].rqB = nil; itms[i].rsB = nil }
        lock.unlock()
    }
    private func byt() -> Int { itms.reduce(0) { $0 + ($1.rqB?.utf8.count ?? 0) + ($1.rsB?.utf8.count ?? 0) } }
    private func evc() {
        if itms.count > maxE { itms.removeFirst(itms.count - maxE) }
        var b = byt()
        while b > bud, itms.count > 1 {
            b -= (itms[0].rqB?.utf8.count ?? 0) + (itms[0].rsB?.utf8.count ?? 0)
            itms.removeFirst()
        }
    }
    var ents: [NEnt] { lock.lock(); defer { lock.unlock() }; return itms }
    func ents(snc date: Date) -> [NEnt] { ents.filter { $0.beg >= date } }
    func snp(_ date: Date, _ wait: TimeInterval) -> [NEnt]? {
        guard lock.lock(before: Date(timeIntervalSinceNow: wait)) else { return nil }
        defer { lock.unlock() }
        return itms.filter { $0.beg >= date }
    }
    func add(url: String, mtd: String, hdr: [String: String], body: String?, kind: String = "http",
             from: Int? = nil, cll: [String] = [], rqSz: Int = 0) -> Int {
        let now = Date()
        lock.lock()
        if now.timeIntervalSince(wst) >= 1 { wst = now; wct = 0 }
        if wct >= 100 { drp += 1; lock.unlock(); return -1 }
        wct += 1
        let id = nId; nId += 1
        lock.unlock()
        let (gn, gd) = NtGq.scan(url, hdr, body)
        var e = NEnt(id: id, beg: now, url: url, mtd: mtd, rqH: hdr, rqB: body)
        e.kind = kind; e.rdf = from; e.cll = cll; e.rqSz = rqSz; e.gql = gn; e.did = gd
        lock.lock()
        itms.append(e)
        evc()
        lock.unlock()
        ntf()
        return id
    }
    func upd(_ id: Int, _ f: (inout NEnt) -> Void) {
        lock.lock()
        if id > 0, let i = itms.lastIndex(where: { $0.id == id }) { f(&itms[i]); evc() }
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
            "creator": ["name": "Hexiar", "version": Cfg.ver],
            "pages": [], "entries": (list ?? ents).flatMap { e -> [[String: Any]] in
                (0..<max(e.chn.count - 1, 0)).map { e.har(hop: $0) } + [e.har()]
            }
        ] as [String: Any]]
    }
    func exp(_ list: [NEnt]? = nil) -> [String: Any] {
        let l = list ?? ents
        var sg = [String: Int]()
        let rq: [[String: Any]] = l.map { e in
            var d = e.dict()
            if e.kind == "http" || e.kind == "webview" {
                let k = e.mtd + " " + e.url + "|" + String((e.rqB ?? "").prefix(256))
                if let f = sg[k] { d["duplicateOf"] = f } else { sg[k] = e.id }
            }
            return d
        }
        var o: [String: Any] = ["requests": rq, "byDomain": grp(l), "count": l.count, "connections": NtEx.cns(l), "diagnostics": NtIn.sh.diag()]
        for (k, v) in NtU.agg(l) { o[k] = v }
        return o
    }
    private let npl = NSLock()
    private var npd = false
    private func ntf() {
        npl.lock()
        if npd { npl.unlock(); return }
        npd = true
        npl.unlock()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.25) { [self] in
            npl.lock(); npd = false; npl.unlock()
            NotificationCenter.default.post(name: .ntu, object: nil)
        }
    }
}
let kAsc = UnsafeRawPointer(bitPattern: 0x4858)!
final class NtIn {
    static let sh = NtIn()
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
            if DyRc.sh.isr {
                var d: [String: Any] = ["call": name, "url": url, "method": mth, "callStack": st]
                for (k, v) in xtr { d[k] = v }
                DyRc.sh.rec("api", d)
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
        return ["counters": dlg, "log": dln, "mode": Cfg.sh.prx ? "proxy" : "passive", "rateDropped": NLog.sh.drp]
    }
    func gpx() {
        guard prx else { return }
        URLProtocol.registerClass(NPrt.self)
        let c = URLSessionConfiguration.default
        if !(c.protocolClasses ?? []).contains(where: { $0 == NPrt.self }) {
            cnt("proxyMissing")
            log("proxy class missing from default configuration, reinjecting")
            NtIn.inj(into: c)
        }
    }
    static func mtr(_ m: URLSessionTaskMetrics) -> ([String: Any], [String: Any]) {
        guard let t = m.transactionMetrics.last else { return ([:], [:]) }
        func ms(_ a: Date?, _ b: Date?) -> Double? {
            guard let a = a, let b = b else { return nil }
            return (b.timeIntervalSince(a) * 1000 * 10).rounded() / 10
        }
        var d = [String: Any]()
        if let v = ms(t.fetchStartDate, t.domainLookupStartDate ?? t.connectStartDate ?? t.requestStartDate) { d["blockedMs"] = v }
        if let v = ms(t.domainLookupStartDate, t.domainLookupEndDate) { d["dnsMs"] = v }
        if t.domainLookupStartDate != nil { NtU.dns(t.request.url?.host, t.remoteAddress, ms(t.domainLookupStartDate, t.domainLookupEndDate)) }
        else if let a = t.remoteAddress { NtU.dns(t.request.url?.host, a, nil) }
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
        d["cacheHit"] = t.resourceFetchType == .localCache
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
        guard Gate.ok({ [unowned self] in self.ini() }) else { return }
        isIn = true
        let ps = NtPs.sh
        if prx {
            URLProtocol.registerClass(NPrt.self)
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
                    if !l.contains(where: { $0 === NPrt.self }) { l.insert(NPrt.self, at: 0) }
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
                    NtIn.sh.api(n, a)
                    let t = f(me, s, a)
                    ps.mk(t, a)
                    return t
                }
                return b
            }
        }
        func h2(_ n: String, hnd: Bool, dl: Bool = false) {
            let s = NSSelectorFromString(n)
            ps.hook(sc, n) { o in
                let f = unsafeBitCast(o, to: C2.self)
                let b: B2 = { me, a, x in
                    var e = [String: Any]()
                    if hnd {
                        if let sg = hbsg(x) { e["blockSig"] = sg }
                        if let iv = hbin(x), let l = RtIn.loc(iv) { e["blockImage"] = l.img; e["blockOffset"] = Ut.hex(l.off) }
                    }
                    NtIn.sh.api(n, a, xtr: e)
                    if hnd {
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
                    NtIn.sh.api(n, a, xtr: e)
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
        h2("dataTaskWithRequest:completionHandler:", hnd: true)
        h2("dataTaskWithURL:completionHandler:", hnd: true)
        h2("downloadTaskWithRequest:completionHandler:", hnd: true, dl: true)
        h2("downloadTaskWithURL:completionHandler:", hnd: true, dl: true)
        h2("uploadTaskWithRequest:fromData:", hnd: false)
        h2("uploadTaskWithRequest:fromFile:", hnd: false)
        h3("uploadTaskWithRequest:fromData:completionHandler:")
        h3("uploadTaskWithRequest:fromFile:completionHandler:")
        typealias CR0 = @convention(c) (AnyObject, Selector) -> Void
        typealias BR0 = @convention(block) (AnyObject) -> Void
        let rs = NSSelectorFromString("resume")
        for cn in ["NSURLSessionTask", "__NSCFLocalSessionTask", "__NSCFLocalDataTask", "__NSCFLocalDownloadTask", "__NSCFLocalUploadTask"] {
            ps.hook(cn, "resume") { o in
                let f = unsafeBitCast(o, to: CR0.self)
                let b: BR0 = { me in
                    NtPs.sh.res(me)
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
                    NtIn.sh.api(n, a)
                    var url = "", hd = [String: String]()
                    if let r = a as? NSURLRequest { url = r.url?.absoluteString ?? ""; hd = r.allHTTPHeaderFields ?? [:] }
                    else if let u = a as? NSURL { url = u.absoluteString ?? "" }
                    if let t = t, NtIn.sh.on {
                        let id = NLog.sh.add(url: url, mtd: "WS", hdr: hd, body: nil, kind: "ws",
                                                 cll: NtIn.sh.cll(url))
                        objc_setAssociatedObject(t, kAsc, NSNumber(value: id), .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
                    }
                    return t
                }
                return b
            }
        }
        wsh()
        NtEx.ini()
        typealias CQ = @convention(c) (AnyObject, Selector, NSObject, AnyObject?, AnyObject?) -> Void
        typealias BQ = @convention(block) (AnyObject, NSObject, AnyObject?, AnyObject?) -> Void
        let cs = NSSelectorFromString("sendAsynchronousRequest:queue:completionHandler:")
        ps.hook("NSURLConnection", "sendAsynchronousRequest:queue:completionHandler:", meta: true) { o in
            let f = unsafeBitCast(o, to: CQ.self)
            let b: BQ = { me, a, q, h in
                NtIn.sh.api("NSURLConnection sendAsynchronousRequest", a)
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
                    NtIn.sh.api("NSURLConnection " + n, a)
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
                if let d = d { NtPs.sh.del(d) }
                return f(me, ss, c, d, q)
            }
            return b
        }
        ps.web()
        ps.wch()
        NtSk.ini()
        NtTg.ini()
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
                NtIn.sh.wsl(me, "send", m)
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
                    if let m = m { NtIn.sh.wsl(me, "recv", m) }
                    if let x = e {
                        var d: [String: Any] = ["dir": "recv", "type": "error", "error": x.localizedDescription, "errorCode": x.code]
                        if let cc = hkvc(me, "closeCode") as? NSNumber, cc.intValue != 0 { d["closeCode"] = cc.intValue }
                        NtEx.ev(me, d)
                    }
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
        if DyRc.sh.isr { DyRc.sh.rec("websocket", d) }
    }
    static func inj(into c: URLSessionConfiguration) {
        var p = c.protocolClasses ?? []
        if !p.contains(where: { $0 == NPrt.self }) {
            p.insert(NPrt.self, at: 0)
            c.protocolClasses = p
        }
    }
}
extension URLSessionConfiguration {
    @objc(x_dsc) class func xd() -> URLSessionConfiguration {
        let c = xd()
        NtIn.inj(into: c)
        return c
    }
    @objc(x_esc) class func xe() -> URLSessionConfiguration {
        let c = xe()
        NtIn.inj(into: c)
        return c
    }
}
extension URLSession {
    @objc(x_swc:delegate:delegateQueue:)
    class func xs(configuration: URLSessionConfiguration, delegate: URLSessionDelegate?, delegateQueue: OperationQueue?) -> URLSession {
        if configuration.identifier == nil, let copy = configuration.copy() as? URLSessionConfiguration {
            NtIn.inj(into: copy)
            return xs(configuration: copy, delegate: delegate, delegateQueue: delegateQueue)
        }
        return xs(configuration: configuration, delegate: delegate, delegateQueue: delegateQueue)
    }
}
final class NPrt: URLProtocol, URLSessionDataDelegate {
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
        guard NtIn.sh.prx, NtIn.sh.on else { return false }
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
        URLProtocol.setProperty(true, forKey: NPrt.hKey, in: mr)
        if let body = body { mr.httpBodyStream = nil; mr.httpBody = body }
        let u = request.url?.absoluteString ?? ""
        let from = (URLProtocol.property(forKey: NPrt.rKey, in: request) as? NSNumber)?.intValue
        eId = NLog.sh.add(
            url: u, mtd: request.httpMethod ?? "GET",
            hdr: request.allHTTPHeaderFields ?? [:], body: Ut.bstr(body),
            from: from, cll: NtIn.sh.cll(u), rqSz: body?.count ?? 0)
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
    private func wrap(_ rsp: URLResponse?, error: Error?, loc: String? = nil) {
        let http = rsp as? HTTPURLResponse
        let data = rcv
        let stt = self.stt
        let n = tot
        let tl = tls
        NLog.sh.upd(eId) { e in
            e.fin = true
            e.dur = Date().timeIntervalSince(stt)
            e.rsSz = n
            for (k, v) in tl { e.tls[k] = v }
            if let h = http {
                e.code = h.statusCode
                e.rsH = h.allHeaderFields.reduce(into: [String: String]()) { $0["\($1.key)"] = "\($1.value)" }
            }
            e.sb(data)
            e.rdTo = loc
            e.mime = rsp?.mimeType
            if let err = error { e.fail(err) }
        }
        if DyRc.sh.isr, let e = NLog.sh.ent(eId) {
            DyRc.sh.rec("network", [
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
        if rcv.count < 262_144 { rcv.append(data.prefix(262_144 - rcv.count)) }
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
        URLProtocol.setProperty(NSNumber(value: eId), forKey: NPrt.rKey, in: mr)
        client?.urlProtocol(self, wasRedirectedTo: mr as URLRequest, redirectResponse: response)
        completionHandler(nil)
    }
    func urlSession(_ s: URLSession, task: URLSessionTask, didFinishCollecting m: URLSessionTaskMetrics) {
        let (d, tl) = NtIn.mtr(m)
        if d.isEmpty { return }
        let ch = NtU.chn(m)
        NLog.sh.upd(eId) { e in
            e.tm = d
            e.chn = ch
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
            let chn = NtU.cer(tr)
            d["chain"] = chn
            tls = d
        }
        completionHandler(.performDefaultHandling, nil)
    }
}
