import Foundation
import MachO
enum CxIn {
    static func det() -> [String] {
        var o = [String]()
        for (i, p) in DpEx.aix() {
            let c = hcxc(i) as? [String: Any] ?? [:]
            let z = c["cpp"] as? Int ?? 0, im = c["cppImports"] as? Int ?? 0, rt = c["cppRuntime"] as? Int ?? 0
            if z > 0 || im > 0 || rt > 0 { o.append("image:" + (p as NSString).lastPathComponent + " cpp:\(z) imports:\(im) runtime:\(rt)") }
        }
        return o
    }
    static func img() -> [(UInt32, String)] {
        var o = [(UInt32, String)]()
        for i in 0..<_dyld_image_count() {
            guard let c = _dyld_get_image_name(i) else { continue }
            let p = String(cString: c)
            if Ut.isMe(p) || RtIn.isy(p) { continue }
            o.append((i, p))
        }
        return o
    }
    static func dmp() -> [String: Any] {
        let ev = det()
        var o: [String: Any] = ["detected": !ev.isEmpty, "evidence": ev, "demangler": dlsym(UnsafeMutableRawPointer(bitPattern: -2), "__cxa_demangle") != nil]
        var mc: UInt32 = 0
        if let l = objc_copyClassNamesForImage(RtIn.aex, &mc) { free(UnsafeMutableRawPointer(mutating: l)) }
        o["mainObjcClasses"] = Int(mc)
        o["pureNative"] = mc == 0
        var ims = [[String: Any]]()
        var tc = 0, tf = 0, tg = 0, ts = 0, tv = 0, tz = 0
        for (i, p) in img() {
            autoreleasepool {
                let r = hcxa(i, 400_000, 1500, 1500, 1500) as? [String: Any] ?? [:]
                let sy = r["symbols"] as? Int ?? 0
                if sy == 0 { return }
                let z = r["cppSymbols"] as? Int ?? 0
                let cc = r["classCount"] as? Int ?? 0
                tc += cc; tf += r["functionCount"] as? Int ?? 0; tg += r["globalCount"] as? Int ?? 0
                ts += sy; tv += r["vtableCount"] as? Int ?? 0; tz += z
                let own = RtIn.isa(p)
                if !own && z == 0 && Cfg.sh.full == false { return }
                var e = r
                e["path"] = p
                e["name"] = (p as NSString).lastPathComponent
                e["app"] = own
                e["base"] = Ut.hex(UInt(bitPattern: _dyld_get_image_header(i)))
                e["stripped"] = z == 0 && (r["cSymbols"] as? Int ?? 0) < 50
                ims.append(e)
            }
        }
        o["images"] = ims
        o["totals"] = ["symbols": ts, "cppSymbols": tz, "classes": tc, "vtables": tv, "functions": tf, "globals": tg]
        if ims.isEmpty { o["note"] = "no symbol tables found, binaries are stripped or no non-system images carry symbols" }
        return o
    }
}
