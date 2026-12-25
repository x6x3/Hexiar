import Foundation
import Compression
import Security
import CommonCrypto
enum NtU {
    private static let lk = NSLock()
    private static var dnm = [String: [String: Any]]()
    private static var i2h = [String: String]()
    private static var pns = [[String: Any]]()
    private static func dcd(_ d: Data, _ alg: compression_algorithm) -> Data? {
        if d.isEmpty { return nil }
        var cap = max(65536, d.count * 8)
        let lim = 64 * 1024 * 1024
        while cap <= lim {
            let buf = UnsafeMutablePointer<UInt8>.allocate(capacity: cap)
            defer { buf.deallocate() }
            let n = d.withUnsafeBytes { p -> Int in
                guard let b = p.bindMemory(to: UInt8.self).baseAddress else { return 0 }
                return compression_decode_buffer(buf, cap, b, d.count, nil, alg)
            }
            if n == 0 { return nil }
            if n < cap { return Data(bytes: buf, count: n) }
            cap *= 4
        }
        return nil
    }
    static func dcmp(_ d: Data, _ enc: String?) -> Data? {
        guard d.count > 2 else { return nil }
        let e = (enc ?? "").lowercased()
        let b = [UInt8](d.prefix(4))
        if b[0] == 0x1f, b[1] == 0x8b, d.count > 18 {
            let x = [UInt8](d)
            let fl = x[3]
            var i = 10
            if fl & 4 != 0 { guard i + 2 <= x.count else { return nil }; i += 2 + Int(x[i]) + Int(x[i + 1]) << 8 }
            if fl & 8 != 0 { while i < x.count, x[i] != 0 { i += 1 }; i += 1 }
            if fl & 16 != 0 { while i < x.count, x[i] != 0 { i += 1 }; i += 1 }
            if fl & 2 != 0 { i += 2 }
            guard i < x.count - 8 else { return nil }
            return dcd(Data(x[i..<(x.count - 8)]), COMPRESSION_ZLIB)
        }
        if e.contains("deflate") || (b[0] & 0x0f == 8 && (Int(b[0]) * 256 + Int(b[1])) % 31 == 0 && e.contains("zlib")) {
            if b[0] & 0x0f == 8, (Int(b[0]) * 256 + Int(b[1])) % 31 == 0, let r = dcd(d.dropFirst(2), COMPRESSION_ZLIB) { return r }
            return dcd(d, COMPRESSION_ZLIB)
        }
        if e.contains("br"), String(data: d.prefix(64), encoding: .utf8) == nil {
            return dcd(d, COMPRESSION_BROTLI)
        }
        return nil
    }
    static func pty(_ s: String?, _ mime: String?) -> String? {
        guard let s = s, !s.isEmpty, s.count < 2_000_000, !s.hasPrefix("<binary ") else { return nil }
        let m = (mime ?? "").lowercased()
        let f = s.first
        if f == "{" || f == "[", let d = s.data(using: .utf8),
           let o = try? JSONSerialization.jsonObject(with: d, options: [.fragmentsAllowed]),
           let p = try? JSONSerialization.data(withJSONObject: o, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]),
           let t = String(data: p, encoding: .utf8), t != s { return t }
        if m.contains("xml") || m.contains("html") || f == "<" {
            var lv = 0, out = "", i = s.startIndex
            while i < s.endIndex {
                if s[i] == "<" {
                    guard let e = s[i...].firstIndex(of: ">") else { out += s[i...]; break }
                    let tg = String(s[i...e])
                    let cl = tg.hasPrefix("</")
                    let sf = tg.hasSuffix("/>") || tg.hasPrefix("<?") || tg.hasPrefix("<!")
                    if cl { lv = max(0, lv - 1) }
                    out += String(repeating: "  ", count: lv) + tg + "\n"
                    if !cl && !sf { lv += 1 }
                    i = s.index(after: e)
                } else {
                    let e = s[i...].firstIndex(of: "<") ?? s.endIndex
                    let tx = s[i..<e].trimmingCharacters(in: .whitespacesAndNewlines)
                    if !tx.isEmpty { out += String(repeating: "  ", count: lv) + tx + "\n" }
                    i = e
                }
            }
            return out == s ? nil : out
        }
        if m.contains("x-www-form-urlencoded") {
            var c = URLComponents(); c.query = s
            let q = (c.queryItems ?? []).map { "\($0.name) = \($0.value ?? "")" }
            return q.isEmpty ? nil : q.joined(separator: "\n")
        }
        return nil
    }
    static func ecat(_ e: NSError) -> String {
        if e.domain == NSURLErrorDomain {
            switch e.code {
            case -1001: return "timeout"
            case -1003, -1006: return "dns"
            case -1004: return "refused"
            case -1005, -1017: return "connection-lost"
            case -1009: return "offline"
            case -1206 ... -1200: return "ssl"
            case -999: return "cancelled"
            case -1022: return "ats"
            case -1002, -1000: return "bad-url"
            case -1007: return "redirect-loop"
            case -1011, -1015, -1016: return "bad-response"
            case -1008, -1013, -1014: return "auth"
            default: return "other"
            }
        }
        if e.domain == NSPOSIXErrorDomain {
            switch e.code {
            case 60: return "timeout"
            case 61: return "refused"
            case 54, 32: return "connection-lost"
            case 50, 51, 65: return "offline"
            default: return "posix"
            }
        }
        return e.domain == "kCFErrorDomainCFNetwork" ? "cfnet" : "other"
    }
    static func ckp(_ h: String?) -> [[String: String]] {
        guard let h = h else { return [] }
        return h.split(separator: ";").compactMap { p in
            let kv = p.split(separator: "=", maxSplits: 1).map { $0.trimmingCharacters(in: .whitespaces) }
            guard let k = kv.first, !k.isEmpty else { return nil }
            return ["name": k, "value": kv.count > 1 ? kv[1] : ""]
        }
    }
    static func rck(_ h: [String: String], _ u: String) -> [HTTPCookie] {
        guard let url = URL(string: u) else { return [] }
        return HTTPCookie.cookies(withResponseHeaderFields: h, for: url)
    }
    static func cdc(_ c: HTTPCookie, full: Bool = false) -> [String: Any] {
        var o: [String: Any] = ["name": c.name, "value": full ? c.value : String(c.value.prefix(200)), "domain": c.domain, "path": c.path,
                                "secure": c.isSecure, "httpOnly": c.isHTTPOnly, "session": c.isSessionOnly]
        if let x = c.expiresDate { o["expires"] = Ut.iso(x) }
        if let s = c.sameSitePolicy { o["sameSite"] = s.rawValue }
        return o
    }
    static func jar() -> [[String: Any]] {
        var g = [String: [[String: Any]]]()
        for c in HTTPCookieStorage.shared.cookies ?? [] {
            let d = c.domain.hasPrefix(".") ? String(c.domain.dropFirst()) : c.domain
            g[d, default: []].append(cdc(c))
        }
        return g.keys.sorted().map { ["domain": $0, "count": g[$0]!.count, "cookies": g[$0]!] }
    }
    static func dns(_ h: String?, _ ip: String?, _ ms: Double?, ok: Bool = true) {
        guard let h = h, !h.isEmpty else { return }
        lk.lock(); defer { lk.unlock() }
        var o = dnm[h] ?? ["host": h, "count": 0, "failures": 0, "totalMs": 0.0, "ips": [String]()]
        o["count"] = ((o["count"] as? Int) ?? 0) + 1
        if !ok { o["failures"] = ((o["failures"] as? Int) ?? 0) + 1 }
        if let m = ms { o["totalMs"] = ((o["totalMs"] as? Double) ?? 0) + m; o["lastMs"] = m }
        if let ip = ip, !ip.isEmpty {
            var l = (o["ips"] as? [String]) ?? []
            if !l.contains(ip), l.count < 16 { l.append(ip) }
            o["ips"] = l
            i2h[ip] = h
        }
        o["last"] = Ut.iso(Date())
        dnm[h] = o
    }
    static func hst(_ ip: String) -> String? { lk.lock(); defer { lk.unlock() }; return i2h[ip] }
    static func dnl() -> [[String: Any]] {
        lk.lock(); defer { lk.unlock() }
        return dnm.values.map { v in
            var o = v
            let n = v["count"] as? Int ?? 1
            o["avgMs"] = ((v["totalMs"] as? Double ?? 0) / Double(max(n, 1)) * 10).rounded() / 10
            o.removeValue(forKey: "totalMs")
            return o
        }.sorted { ($0["count"] as? Int ?? 0) > ($1["count"] as? Int ?? 0) }
    }
    static func pnl() -> [[String: Any]] { lk.lock(); defer { lk.unlock() }; return pns }
    static func pnr(_ o: [String: Any]) {
        lk.lock()
        pns.append(o)
        if pns.count > 300 { pns.removeFirst(100) }
        lk.unlock()
    }
    static func cer(_ tr: SecTrust) -> [[String: Any]] {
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
        return chn
    }
    static func chn(_ m: URLSessionTaskMetrics) -> [[String: Any]] {
        guard m.transactionMetrics.count > 1 else { return [] }
        return m.transactionMetrics.map { t in
            var o = [String: Any]()
            o["url"] = t.request.url?.absoluteString ?? ""
            o["method"] = t.request.httpMethod ?? "GET"
            o["requestHeaders"] = t.request.allHTTPHeaderFields ?? [:]
            if let h = t.response as? HTTPURLResponse {
                o["status"] = h.statusCode
                o["responseHeaders"] = h.allHeaderFields.reduce(into: [String: String]()) { $0["\($1.key)"] = "\($1.value)" }
            }
            if let p = t.networkProtocolName { o["protocol"] = p }
            o["reused"] = t.isReusedConnection
            o["fetchType"] = t.resourceFetchType.rawValue
            if let a = t.fetchStartDate, let b = t.responseEndDate { o["ms"] = (b.timeIntervalSince(a) * 10000).rounded() / 10 }
            if let a = t.remoteAddress { o["remoteAddress"] = a }
            return o
        }
    }
    static func agg(_ l: [NEnt]) -> [String: Any] {
        var o = [String: Any]()
        var ec = [String: [String: Any]]()
        for e in l where e.error != nil || (e.code ?? 0) >= 400 {
            let k = e.ecat ?? ((e.code ?? 0) >= 500 ? "http-5xx" : "http-4xx")
            var v = ec[k] ?? ["category": k, "count": 0, "ids": [Int](), "hosts": [String]()]
            v["count"] = ((v["count"] as? Int) ?? 0) + 1
            var ids = (v["ids"] as? [Int]) ?? []; if ids.count < 50 { ids.append(e.id) }; v["ids"] = ids
            var hs = (v["hosts"] as? [String]) ?? []; if !hs.contains(e.host), hs.count < 20 { hs.append(e.host) }; v["hosts"] = hs
            ec[k] = v
        }
        o["errors"] = ec.values.sorted { ($0["count"] as? Int ?? 0) > ($1["count"] as? Int ?? 0) }
        var sg = [String: Int](), dp = [[String: Any]]()
        for e in l where e.kind == "http" || e.kind == "webview" {
            let k = e.mtd + " " + e.url + "|" + String((e.rqB ?? "").prefix(256))
            if let f = sg[k] { dp.append(["id": e.id, "of": f, "method": e.mtd, "url": e.url]) } else { sg[k] = e.id }
        }
        o["duplicates"] = dp
        let t0 = l.first?.beg ?? Date()
        var bw = [String: [Int: (Int, Int)]]()
        var tot = (0, 0)
        for e in l {
            let b = Int(e.beg.timeIntervalSince(t0) / 10)
            let s = e.rqSz + (e.tm["reqHeaderBytes"] as? Int ?? 0)
            let r = max(e.rsSz, (e.tm["rspBodyBytes"] as? Int ?? 0)) + (e.tm["rspHeaderBytes"] as? Int ?? 0)
            var x = bw[e.host, default: [:]][b] ?? (0, 0)
            x.0 += s; x.1 += r
            bw[e.host, default: [:]][b] = x
            tot.0 += s; tot.1 += r
        }
        let hs: [[String: Any]] = bw.map { k, v in
            let ser = v.keys.sorted().map { ["t": $0 * 10, "sent": v[$0]!.0, "recv": v[$0]!.1] as [String: Any] }
            return ["host": k, "sent": v.values.reduce(0) { $0 + $1.0 }, "recv": v.values.reduce(0) { $0 + $1.1 }, "series": ser]
        }.sorted { ($0["recv"] as? Int ?? 0) > ($1["recv"] as? Int ?? 0) }
        o["bandwidth"] = ["bucketSec": 10, "sent": tot.0, "recv": tot.1, "hosts": hs] as [String: Any]
        var pr = [String: Int]()
        for e in l { if let p = e.tm["protocol"] as? String { pr[p, default: 0] += 1 } }
        o["protocols"] = pr
        o["dns"] = dnl()
        o["pinning"] = pnl()
        o["cookieJar"] = jar()
        return o
    }
}
