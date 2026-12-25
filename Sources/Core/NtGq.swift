import Foundation
enum NtGq {
    private static let rx = try? NSRegularExpression(pattern: "(?:query|mutation|subscription)\\s+([A-Za-z_][A-Za-z0-9_]*)", options: [])
    private static func hv(_ h: [String: String], _ k: String) -> String? {
        h.first { $0.key.lowercased() == k }?.value
    }
    private static func dec(_ s: String) -> String {
        let p = s.replacingOccurrences(of: "+", with: " ")
        return p.removingPercentEncoding ?? p
    }
    private static func frm(_ s: String) -> [String: String] {
        var o = [String: String]()
        for c in s.split(separator: "&", omittingEmptySubsequences: true).prefix(64) {
            let r = c.split(separator: "=", maxSplits: 1, omittingEmptySubsequences: false)
            guard let k = r.first else { continue }
            o[dec(String(k))] = r.count > 1 ? dec(String(r[1])) : ""
        }
        return o
    }
    private static func qn(_ q: String) -> String? {
        guard let r = rx else { return nil }
        let ns = q as NSString
        let m = r.firstMatch(in: q, options: [], range: NSRange(location: 0, length: min(ns.length, 4096)))
        guard let g = m, g.numberOfRanges > 1 else { return nil }
        return ns.substring(with: g.range(at: 1))
    }
    private static func jsn(_ o: Any, _ nm: inout String?, _ id: inout String?) {
        guard let d = o as? [String: Any] else { return }
        if nm == nil, let v = d["operationName"] as? String, !v.isEmpty { nm = v }
        if nm == nil, let v = d["fb_api_req_friendly_name"] as? String, !v.isEmpty { nm = v }
        if nm == nil, let q = d["query"] as? String { nm = qn(q) }
        for k in ["doc_id", "client_doc_id", "documentId", "id", "queryId"] where id == nil {
            if let v = d[k] as? String, !v.isEmpty { id = v } else if let n = d[k] as? NSNumber { id = n.stringValue }
        }
        if id == nil, let e = d["extensions"] as? [String: Any], let p = e["persistedQuery"] as? [String: Any], let h = p["sha256Hash"] as? String { id = h }
    }
    static func scan(_ url: String, _ h: [String: String], _ b: String?) -> (String?, String?) {
        var nm = hv(h, "x-fb-friendly-name") ?? hv(h, "x-apollo-operation-name")
        var id = hv(h, "x-client-doc-id") ?? hv(h, "x-fb-doc-id")
        if let c = URLComponents(string: url), let q = c.queryItems {
            for i in q {
                guard let v = i.value, !v.isEmpty else { continue }
                if nm == nil, i.name == "operationName" || i.name == "fb_api_req_friendly_name" || i.name == "query_name" { nm = v }
                if id == nil, i.name == "doc_id" || i.name == "client_doc_id" || i.name == "id" && url.lowercased().contains("graphql") { id = v }
                if nm == nil, i.name == "query" { nm = qn(v) }
            }
        }
        if (nm == nil || id == nil), let b = b, !b.isEmpty, b.utf8.count < 262_144, !b.hasPrefix("<binary ") {
            let f = b.first
            if f == "{" || f == "[", let d = b.data(using: .utf8), let o = try? JSONSerialization.jsonObject(with: d, options: []) {
                if let a = o as? [Any] { for x in a.prefix(4) { jsn(x, &nm, &id) } } else { jsn(o, &nm, &id) }
            } else if b.contains("=") {
                let p = frm(String(b.prefix(65_536)))
                if nm == nil { nm = p["fb_api_req_friendly_name"] ?? p["operationName"] ?? p["query_name"] ?? p["friendly_name"] }
                if id == nil { id = p["client_doc_id"] ?? p["doc_id"] }
                if nm == nil, let q = p["query"] { nm = qn(q) }
            } else if nm == nil, b.hasPrefix("query") || b.hasPrefix("mutation") {
                nm = qn(b)
            }
        }
        return (nm, id)
    }
}
