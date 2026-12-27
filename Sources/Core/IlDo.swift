import Foundation
enum IlDo {
    static let fn = "deobf_conf.json"
    private static var st: [String: [String: Any]] = {
        guard let d = try? Data(contentsOf: FlMg.sh.dir.appendingPathComponent(fn)), let o = try? JSONSerialization.jsonObject(with: d) as? [String: [String: Any]] else { return [:] }
        return o
    }()
    private static let lk = NSLock()
    static func cf(_ c: String, _ f: String) -> Double {
        lk.lock(); defer { lk.unlock() }
        return st[c + "|" + f]?["cf"] as? Double ?? 0
    }
    @discardableResult static func put(_ c: String, _ f: String, _ l: String, _ cf: Double, _ s: String) -> Bool {
        lk.lock(); defer { lk.unlock() }
        let k = c + "|" + f
        if let o = st[k], let x = o["cf"] as? Double, x > cf { return false }
        st[k] = ["l": l, "cf": (cf * 100).rounded() / 100, "s": s]
        return true
    }
    static func sav() {
        lk.lock()
        let o = st
        lk.unlock()
        if let x = try? JSONSerialization.data(withJSONObject: o, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]) {
            try? x.write(to: FlMg.sh.dir.appendingPathComponent(fn))
        }
        var m = IlLv.map()
        for (k, v) in o {
            guard let c = v["cf"] as? Double, c >= 0.85, let l = v["l"] as? String else { continue }
            let p = k.split(separator: "|", maxSplits: 1).map(String.init)
            guard p.count == 2, m[p[0]]?[p[1]] == nil else { continue }
            m[p[0], default: [:]][p[1]] = l
        }
        if let x = try? JSONSerialization.data(withJSONObject: m, options: [.prettyPrinted, .sortedKeys]) {
            try? x.write(to: FlMg.sh.dir.appendingPathComponent("deobfuscation_map.json"))
        }
    }
    static func low(_ s: String) -> String {
        guard let f = s.first else { return s }
        return f.lowercased() + s.dropFirst()
    }
    static func bse(_ t: String) -> (String, Bool)? {
        var s = t.replacingOccurrences(of: "&", with: "")
        var ls = false
        if s.hasSuffix("[]") { s = String(s.dropLast(2)); ls = true }
        if let a = s.firstIndex(of: "<"), let b = s.lastIndex(of: ">"), a < b {
            let outer = String(s[..<a])
            let inner = String(s[s.index(after: a)..<b])
            if outer.contains("List") || outer.contains("HashSet") || outer.contains("Queue") { ls = true; s = inner } else { return nil }
        }
        let last = s.split(whereSeparator: { $0 == "." || $0 == "/" }).last.map(String.init) ?? s
        guard IlDo.ascii(last), last.count > 2, !["String", "Int32", "Single", "Boolean", "Object", "Double", "Int64", "Byte", "Void"].contains(last) else { return nil }
        return (last, ls)
    }
    static func obf(_ s: String) -> Bool {
        if s.isEmpty { return false }
        for u in s.unicodeScalars where u.value > 127 || u.value < 32 { return true }
        return s.count >= 4 && s.allSatisfy { "Il1O0_".contains($0) }
    }
    static func uni(_ s: String) -> String {
        var h: UInt32 = 2166136261
        for u in s.unicodeScalars { h = (h ^ u.value) &* 16777619 }
        return String(h, radix: 36).prefix(4).description
    }
    static func ascii(_ s: String) -> Bool { !s.isEmpty && s.unicodeScalars.allSatisfy { $0.value < 128 } }
    static let kw: [(String, [String])] = [
        ("character", ["health", "hp", "damage", "respawn", "alive", "dead"]),
        ("weapon", ["ammo", "reload", "fire", "shoot", "bullet", "recoil"]),
        ("manager", ["manager", "controller", "singleton", "instance"]),
        ("network", ["photon", "rpc", "sync", "room"]),
        ("shop", ["item", "price", "buy", "store", "inventory"])
    ]
    static func rol(_ par: String, _ ifs: [String], _ lbs: [String], _ mns: [String]) -> (String, Double, [String])? {
        let beh = ["MonoBehaviour", "NetworkBehaviour", "MonoBehaviourPun", "Photon.MonoBehaviour", "ScriptableObject"].contains { par.hasSuffix($0) }
        var best: (String, Double, [String])?
        for (r, ks) in kw {
            var ev = [String]()
            for x in lbs + mns {
                let l = x.lowercased()
                if ks.contains(where: { l.contains($0) }) { ev.append(x) }
            }
            if ev.isEmpty { continue }
            let c = min(0.9, 0.25 + 0.12 * Double(Set(ev).count) + (beh ? 0.1 : 0))
            if best == nil || c > best!.1 { best = (r, c, Array(Set(ev).prefix(6))) }
        }
        _ = ifs
        return best
    }
}
