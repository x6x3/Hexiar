import Foundation
enum IlWk {
    static func rot(_ s: String) -> UInt? {
        let t = s.trimmingCharacters(in: .whitespaces)
        if t.isEmpty || t == "local" {
            let a = IlLc.sh.adr != 0 ? IlLc.sh.adr : IlLc.sh.lst
            return a != 0 && ixok(UnsafeRawPointer(bitPattern: a)) != nil ? a : nil
        }
        if t.hasPrefix("0x"), let v = UInt(t.dropFirst(2), radix: 16) { return v }
        guard let e = IlCx.sh.ent(t) else { return nil }
        if IlLc.sh.cn.hasSuffix(e.nm), IlLc.sh.adr != 0 { return IlLc.sh.adr }
        return ixfi(e.k, 1).first.flatMap { ($0 as? NSNumber).map { UInt(truncating: $0) } }
    }
    static func run(_ s: String, _ dp: Int) -> [String: Any] {
        guard ixld(), i2dm() != nil else { return ["error": "IL2CPP not ready"] }
        guard let a = rot(s), let p = UnsafeMutableRawPointer(bitPattern: a) else { return ["error": "no instance for " + s] }
        guard ixok(UnsafeRawPointer(p)) != nil else { return ["error": "stale instance for " + s] }
        let dd = min(dp, 6)
        let w: [Any] = IlPf.sh.tm("walk") { Ut.gd([Any]()) { ixwk(p, Int32(dd), 800) } }
        var ch = [String]()
        var tr = [[String: Any]]()
        for x in w {
            guard let d = x as? [String: Any] else { continue }
            let pa = d["p"] as? String ?? ""
            ch.append(pa)
            var e = d
            e["a"] = Ut.hex(UInt(truncating: (d["a"] as? NSNumber) ?? 0))
            e["o"] = Ut.hex(UInt(truncating: (d["o"] as? NSNumber) ?? 0))
            e["p"] = nil
            tr.append(e)
        }
        return ["root": Ut.hex(a), "depth": dp, "nodes": w.count, "chains": ch, "tree": tr]
    }
    static func txt(_ r: [String: Any]) -> String {
        if let e = r["error"] as? String { return e }
        return "root \(r["root"] ?? "")  nodes \(r["nodes"] ?? 0)\n\n" + ((r["chains"] as? [String]) ?? []).joined(separator: "\n")
    }
}
