import Foundation
enum Clk {
    static var t0: UInt64 = trn()
    static func rst() { t0 = trn() }
    static func sec(_ t: UInt64) -> Double { t >= t0 ? (Double(t - t0) / 1e6).rounded() / 1000 : 0 }
    static var now: Double { sec(trn()) }
}
final class IlPf {
    static let sh = IlPf()
    private var rw: [(k: String, ms: Double, n: Int)] = []
    private let lk = NSLock()
    func tm<T>(_ k: String, _ f: () -> T) -> T {
        let a = trn()
        let r = f()
        let d = Double(trn() - a) / 1e6
        lk.lock()
        if let i = rw.firstIndex(where: { $0.k == k }) { rw[i].ms += d; rw[i].n += 1 } else { rw.append((k, d, 1)) }
        lk.unlock()
        return r
    }
    func rst() { lk.lock(); rw.removeAll(); lk.unlock() }
    func rep() -> [[String: Any]] {
        lk.lock(); defer { lk.unlock() }
        let t = rw.reduce(0.0) { $0 + $1.ms }
        return rw.sorted { $0.ms > $1.ms }.map { ["op": $0.k, "ms": ($0.ms * 10).rounded() / 10, "n": $0.n, "pct": t > 0 ? ($0.ms / t * 1000).rounded() / 10 : 0] }
    }
    func txt() -> String {
        rep().map { "\($0["op"] ?? "")  \($0["ms"] ?? 0) ms  x\($0["n"] ?? 0)  \($0["pct"] ?? 0)%" }.joined(separator: "\n")
    }
}
final class IlCx {
    static let sh = IlCx()
    struct En {
        let nm: String
        let fu: String
        let k: UnsafeRawPointer
        let am: String
    }
    private(set) var all: [En] = []
    private var fu: [String: Int] = [:]
    private var sn: [String: [Int]] = [:]
    private var cn = -1
    private let lk = NSLock()
    private func cnt() -> Int {
        var t = 0
        for a in i2as() as? [[String: Any]] ?? [] {
            guard !IlIn.sys(a["name"] as? String ?? ""), let p = a["img"] as? NSNumber, let im = UnsafeRawPointer(bitPattern: UInt(truncating: p)) else { continue }
            t += i2ic(im)
        }
        return t
    }
    @discardableResult func idx(_ force: Bool = false) -> Int {
        guard ixld(), i2dm() != nil else { return 0 }
        let c = cnt()
        lk.lock()
        if !force && c == cn && !all.isEmpty { lk.unlock(); return all.count }
        lk.unlock()
        var o = [En]()
        o.reserveCapacity(c)
        IlPf.sh.tm("index") {
            for a in i2as() as? [[String: Any]] ?? [] {
                let n = a["name"] as? String ?? ""
                guard !IlIn.sys(n), let p = a["img"] as? NSNumber, let im = UnsafeRawPointer(bitPattern: UInt(truncating: p)) else { continue }
                for i in 0..<i2ic(im) {
                    guard let k = i2ik(im, i) else { continue }
                    let nm = i2s(i2g().pointee.cnm(k))
                    o.append(En(nm: nm, fu: i2kn(k), k: k, am: n))
                }
            }
        }
        var f = [String: Int](), s = [String: [Int]]()
        for (i, e) in o.enumerated() { f[e.fu] = i; s[e.nm, default: []].append(i) }
        lk.lock(); all = o; fu = f; sn = s; cn = c; lk.unlock()
        return o.count
    }
    func cls(_ n: String) -> UnsafeRawPointer? {
        idx()
        lk.lock(); defer { lk.unlock() }
        if let i = fu[n] { return all[i].k }
        if let i = sn[n]?.first { return all[i].k }
        return nil
    }
    func ent(_ n: String) -> En? {
        idx()
        lk.lock(); defer { lk.unlock() }
        if let i = fu[n] { return all[i] }
        if let i = sn[n]?.first { return all[i] }
        return nil
    }
    func mat(_ ps: [String]) -> [En] {
        idx()
        lk.lock(); let a = all; lk.unlock()
        if ps.contains("*") { return a }
        return a.filter { e in ps.contains { e.nm.contains($0) || e.fu.contains($0) } }
    }
    func ix(_ n: String) -> Int? {
        lk.lock(); defer { lk.unlock() }
        if let i = fu[n] { return i }
        if n.contains("/"), let i = fu[n.replacingOccurrences(of: "/", with: "+")] { return i }
        return sn[n]?.first
    }
    func lst() -> [En] { idx(); lk.lock(); defer { lk.unlock() }; return all }
}
