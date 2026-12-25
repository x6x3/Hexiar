import Foundation
import MachO
enum SwIn {
    static func det() -> [String] {
        var o = [String]()
        for (i, p) in DpEx.aix() where hsec(i, "__TEXT", "__swift5_types") > 0 || hsec(i, "__TEXT", "__swift5_protos") > 0 {
            o.append("image:" + (p as NSString).lastPathComponent)
        }
        return o
    }
    static func fix(_ t: [String: Any]) -> [String: Any] {
        var t = t
        if let fs = t["fields"] as? [[String: Any]] {
            t["fields"] = fs.map { f -> [String: Any] in
                var f = f
                if let ty = f["type"] as? String, !ty.isEmpty, !ty.contains("<"), !ty.contains("?"), let d = Ut.dem("$s" + ty) { f["demangled"] = d }
                return f
            }
        }
        if let vt = t["vtable"] as? [[String: Any]] {
            t["vtable"] = vt.map { v -> [String: Any] in
                var v = v
                if let s = v["symbol"] as? String, let d = Ut.dem(s) { v["demangled"] = d }
                return v
            }
        }
        return t
    }
    static func dmp() -> [[String: Any]] {
        var out = [[String: Any]]()
        for (i, p) in DpEx.aix() {
            guard let d = hswf(i, 8000) as? [String: Any] else { continue }
            let t = (d["types"] as? [[String: Any]] ?? []).map { fix($0) }
            let pr = d["protocols"] as? [String] ?? []
            let cf = d["conformances"] as? [[String: Any]] ?? []
            if t.isEmpty && pr.isEmpty && cf.isEmpty { continue }
            let cl = t.filter { ($0["kind"] as? String) == "class" }
            var e: [String: Any] = ["image": p, "typeCount": t.count, "protocolCount": pr.count, "conformanceCount": cf.count,
                                    "classCount": cl.count, "structCount": t.filter { ($0["kind"] as? String) == "struct" }.count,
                                    "enumCount": t.filter { ($0["kind"] as? String) == "enum" }.count,
                                    "vtableClasses": cl.filter { $0["vtable"] != nil }.count,
                                    "types": t, "protocols": pr, "conformances": cf]
            e["sections"] = ["__swift5_types": hsec(i, "__TEXT", "__swift5_types"), "__swift5_protos": hsec(i, "__TEXT", "__swift5_protos"),
                             "__swift5_proto": hsec(i, "__TEXT", "__swift5_proto"), "__swift5_fieldmd": hsec(i, "__TEXT", "__swift5_fieldmd")]
            out.append(e)
        }
        return out
    }
}
