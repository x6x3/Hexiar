import Foundation
import MachO
final class IlWr {
    private let h: FileHandle?
    private var buf = Data()
    private let lk = NSLock()
    private let wq = DispatchQueue(label: "il.wr", qos: .utility)
    private var pd = false
    private var sz = 0
    private(set) var drp = 0
    private(set) var tot = 0
    static let mxs = 256 * 1024 * 1024
    static let mxb = 8 * 1024 * 1024
    let path: String
    init(_ u: URL) {
        path = u.path
        FileManager.default.createFile(atPath: u.path, contents: nil)
        h = try? FileHandle(forWritingTo: u)
    }
    func add(_ d: Data) {
        lk.lock()
        if sz + buf.count > IlWr.mxs || buf.count > IlWr.mxb { drp += 1; lk.unlock(); return }
        buf.append(d)
        buf.append(10)
        tot += 1
        let go = buf.count > 524_288 && !pd
        if go { pd = true }
        lk.unlock()
        if go { wq.async { [self] in fl() } }
    }
    private func fl() {
        lk.lock()
        let b = buf
        buf = Data()
        pd = false
        lk.unlock()
        if b.isEmpty { return }
        try? h?.write(contentsOf: b)
        lk.lock(); sz += b.count; lk.unlock()
    }
    func fsh() { wq.async { [self] in fl() } }
    func syn() { wq.sync { fl() } }
    func end() {
        wq.sync {
            fl()
            try? h?.close()
        }
    }
}
enum IlIn {
    static let key = ["libil2cpp", "GameAssembly", "UnityFramework"]
    static let sysA = ["mscorlib", "System", "Mono.", "UnityEngine", "Unity.", "netstandard", "Newtonsoft", "Facades", "I18N", "Boo."]
    static let cap = 100000
    static let mxf = 4000
    static let pri = ["Player", "Network", "Photon", "Weapon", "Camera", "Damage", "Game", "Bullet", "Fire", "Health",
                       "BattleRoyale", "Survival", "Parachute", "Zone", "Loot", "Pickup", "Currency", "Coin", "Gem", "Shop", "Wallet"]
    static func imgs() -> [String] {
        var o = [String]()
        for i in 0..<_dyld_image_count() {
            guard let c = _dyld_get_image_name(i) else { continue }
            let p = String(cString: c)
            if key.contains(where: { p.contains($0) }) { o.append(p) }
        }
        return o
    }
    static func det() -> [String] {
        var o = imgs().map { "image:" + ($0 as NSString).lastPathComponent }
        if FileManager.default.fileExists(atPath: RtIn.adr + "/Data/Managed/Metadata/global-metadata.dat") { o.append("file:global-metadata.dat") }
        if objc_lookUpClass("UnityAppController") != nil { o.append("class:UnityAppController") }
        return o
    }
    static func mta() -> [String: Any] {
        let fm = FileManager.default
        var path: String?
        let dir = RtIn.adr + "/Data/Managed/Metadata/global-metadata.dat"
        if fm.fileExists(atPath: dir) {
            path = dir
        } else if let en = fm.enumerator(atPath: RtIn.adr) {
            while let f = en.nextObject() as? String {
                if en.level > 8 { en.skipDescendants(); continue }
                if (f as NSString).lastPathComponent == "global-metadata.dat" { path = RtIn.adr + "/" + f; break }
            }
        }
        guard let p = path else { return [:] }
        var o: [String: Any] = ["path": p]
        o["size"] = ((try? fm.attributesOfItem(atPath: p))?[.size] as? NSNumber)?.intValue ?? 0
        if let h = FileHandle(forReadingAtPath: p) {
            let b = h.readData(ofLength: 8)
            try? h.close()
            if b.count == 8 {
                let m = b.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 0, as: UInt32.self) }
                let v = b.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 4, as: Int32.self) }
                o["magic"] = Ut.hex(UInt(m))
                o["valid"] = m == 0xFAB11BAF
                o["version"] = Int(v)
            }
        }
        return o
    }
    static func sys(_ n: String) -> Bool { sysA.contains { n.hasPrefix($0) } }
    static func dmp() -> [String: Any] {
        let ims = imgs()
        let md = mta()
        var o: [String: Any] = ["detected": false, "apiReady": false, "images": ims]
        if !md.isEmpty { o["metadata"] = md }
        guard i2ld() else {
            o["detected"] = !ims.isEmpty || !md.isEmpty
            o["assemblies"] = [String]()
            o["classes"] = [[String: Any]]()
            o["totalClasses"] = 0; o["totalMethods"] = 0; o["totalFields"] = 0
            return o
        }
        o["detected"] = true
        for (k, v) in i2if() { o["\(k)"] = v }
        guard i2dm() != nil else {
            o["initialized"] = false
            o["assemblies"] = [String]()
            o["classes"] = [[String: Any]]()
            o["totalClasses"] = 0; o["totalMethods"] = 0; o["totalFields"] = 0
            return o
        }
        o["initialized"] = true
        guard (o["apiReady"] as? Bool) == true else {
            o["assemblies"] = [String]()
            o["classes"] = [[String: Any]]()
            o["totalClasses"] = 0; o["totalMethods"] = 0; o["totalFields"] = 0
            return o
        }
        let th = i2at()
        sgd_on()
        defer { sgd_off(); i2dt(th) }
        let bs = i2bs()
        ixg().pointee.xt = Cfg.sh.dXt ? 1 : 0
        if let sl = o["slide"] as? String, let sv = UInt(sl.dropFirst(2), radix: 16) { o["vmBase"] = Ut.hex(UInt(bs) &- sv) }
        let pfx = Cfg.sh.fPfx
        let all = Cfg.sh.sysC
        let wr = IlWr(FlMg.sh.dir.appendingPathComponent("il2cpp_\(Ut.stp()).jsonl"))
        var nms = [String](), info = [[String: Any]](), cls = [[String: Any]]()
        var tc = 0, dc = 0, tm = 0, tf = 0, tp = 0, fc = 0
        for a in i2as() as? [[String: Any]] ?? [] {
            let n = a["name"] as? String ?? ""
            nms.append(n)
            guard let pn = a["img"] as? NSNumber, let im = UnsafeRawPointer(bitPattern: UInt(truncating: pn)) else { continue }
            let cc = i2ic(im)
            tc += cc
            info.append(["name": n, "classes": cc, "system": sys(n)])
            let hit = pfx.contains { n.localizedCaseInsensitiveContains($0) }
            if pfx.isEmpty && sys(n) && !all { continue }
            for i in 0..<cc {
                autoreleasepool {
                    guard let k = i2ik(im, i) else { return }
                    if !pfx.isEmpty && !hit {
                        let fn = i2kn(k)
                        if !pfx.contains(where: { fn.hasPrefix($0) }) { return }
                    }
                    guard let d = Ut.gd([AnyHashable: Any](), { ixcd(k, bs) }) as? [String: Any], !d.isEmpty else { return }
                    var e = d
                    e["assembly"] = n
                    dc += 1
                    tm += d["nm"] as? Int ?? 0
                    tf += d["nf"] as? Int ?? 0
                    tp += d["np"] as? Int ?? 0
                    if JSONSerialization.isValidJSONObject(e),
                       let x = try? JSONSerialization.data(withJSONObject: e, options: [.withoutEscapingSlashes]) { wr.add(x) }
                    let nn = d["name"] as? String ?? ""
                    let fl = Self.pri.contains { nn.contains($0) } || (!pfx.isEmpty && hit)
                    if fl && fc < Self.mxf {
                        fc += 1
                        cls.append(e)
                    } else {
                        cls.append(["name": nn, "namespace": d["namespace"] ?? "", "parent": d["parent"] ?? "", "assembly": n, "nf": d["nf"] ?? 0, "nm": d["nm"] ?? 0, "np": d["np"] ?? 0, "idx": true])
                    }
                }
            }
        }
        wr.end()
        o["assemblies"] = nms
        o["assemblyInfo"] = info
        o["classes"] = cls
        o["totalClasses"] = dc
        o["allClasses"] = tc
        o["totalMethods"] = tm
        o["totalFields"] = tf
        o["totalProperties"] = tp
        o["truncated"] = false
        o["fullInFile"] = true
        o["fullCount"] = fc
        o["scope"] = !pfx.isEmpty ? "filter" : (all ? "all" : "app")
        o["file"] = wr.path
        return o
    }
}
