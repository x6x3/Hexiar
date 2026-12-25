import Foundation
import MachO
enum XmIn {
    static let sysA = ["mscorlib", "System", "Mono.", "netstandard", "Xamarin.", "Microsoft.", "Newtonsoft", "Facades", "I18N", "SQLitePCL"]
    static func imgs() -> [String] {
        var o = [String]()
        for i in 0..<_dyld_image_count() {
            guard let c = _dyld_get_image_name(i) else { continue }
            let p = String(cString: c)
            if p.contains("libmonosgen") || p.contains("libxamarin") || p.contains("libmono-") { o.append(p) }
        }
        return o
    }
    static func det() -> [String] {
        var o = imgs().map { "image:" + ($0 as NSString).lastPathComponent }
        if dlsym(UnsafeMutableRawPointer(bitPattern: -2), "mono_get_root_domain") != nil { o.append("symbol:mono_get_root_domain") }
        let fm = FileManager.default
        for f in ["Xamarin.iOS.dll", "mscorlib.dll", "Microsoft.iOS.dll"] where fm.fileExists(atPath: RtIn.adr + "/" + f) { o.append("file:" + f) }
        return o
    }
    static func sys(_ n: String) -> Bool { sysA.contains { n.hasPrefix($0) } }
    static func dmp() -> [String: Any] {
        let ev = det()
        var o: [String: Any] = ["detected": !ev.isEmpty, "evidence": ev, "images": imgs(), "apiReady": false]
        guard hmld() else {
            for (k, v) in hmif() { o["\(k)"] = v }
            o["assemblies"] = [String](); o["classes"] = [[String: Any]](); o["totalClasses"] = 0
            return o
        }
        for (k, v) in hmif() { o["\(k)"] = v }
        let th = hmat()
        defer { hmdt(th) }
        let pfx = Cfg.sh.fPfx
        let all = Cfg.sh.sysC
        let wr = IlWr(FlMg.sh.dir.appendingPathComponent("xamarin_\(Ut.stp()).jsonl"))
        var nms = [String](), info = [[String: Any]](), cls = [[String: Any]]()
        var tc = 0, dc = 0, tm = 0, tf = 0
        for a in hmas() as? [[String: Any]] ?? [] {
            let n = a["name"] as? String ?? ""
            nms.append(n)
            guard let pn = a["img"] as? NSNumber, let im = UnsafeRawPointer(bitPattern: UInt(truncating: pn)) else { continue }
            let cc = Int(hmic(im))
            tc += cc
            info.append(["name": n, "classes": cc, "system": sys(n)])
            let hit = pfx.contains { n.localizedCaseInsensitiveContains($0) }
            if pfx.isEmpty && sys(n) && !all { continue }
            for r in stride(from: 1, through: cc, by: 1) {
                autoreleasepool {
                    guard var d = hmcd(im, UInt32(r)) as? [String: Any] else { return }
                    if !pfx.isEmpty && !hit {
                        let fn = ((d["namespace"] as? String).map { $0.isEmpty ? "" : $0 + "." } ?? "") + (d["name"] as? String ?? "")
                        if !pfx.contains(where: { fn.hasPrefix($0) }) { return }
                    }
                    d["assembly"] = n
                    dc += 1
                    tm += d["nm"] as? Int ?? 0
                    tf += d["nf"] as? Int ?? 0
                    if JSONSerialization.isValidJSONObject(d), let x = try? JSONSerialization.data(withJSONObject: d, options: [.withoutEscapingSlashes]) { wr.add(x) }
                    if cls.count < IlIn.cap { cls.append(d) }
                }
            }
        }
        wr.end()
        o["apiReady"] = true
        o["assemblies"] = nms
        o["assemblyInfo"] = info
        o["classes"] = cls
        o["totalClasses"] = dc
        o["allClasses"] = tc
        o["totalMethods"] = tm
        o["totalFields"] = tf
        o["truncated"] = dc > cls.count
        o["scope"] = !pfx.isEmpty ? "filter" : (all ? "all" : "app")
        o["file"] = wr.path
        return o
    }
}
