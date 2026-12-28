import Foundation
enum DpIl {
    private static var g: UnsafeMutablePointer<hi2> { i2g() }
    private static func cn(_ k: UnsafeRawPointer) -> String {
        guard let p = g.pointee.cnm(k) else { return "" }
        return String(cString: p)
    }
    private static func ns(_ k: UnsafeRawPointer) -> String {
        guard let p = g.pointee.cns(k) else { return "" }
        return String(cString: p)
    }
    private static func fn(_ f: UnsafeRawPointer) -> String {
        guard let p = g.pointee.fnm(f) else { return "" }
        return String(cString: p)
    }
    private static func mn(_ m: UnsafeRawPointer) -> String {
        guard let p = g.pointee.mnm(m) else { return "" }
        return String(cString: p)
    }
    static func cls(_ nm: String, _ nsp: String = "") -> UnsafeRawPointer? {
        guard i2ld(), i2dm() != nil else { return nil }
        for a in i2as() as? [[String: Any]] ?? [] {
            guard let pn = a["img"] as? NSNumber,
                  let im = UnsafeRawPointer(bitPattern: UInt(truncating: pn)) else { continue }
            let cc = i2ic(im)
            for j in 0..<cc {
                guard let k = i2ik(im, j) else { continue }
                let kn = cn(k)
                let kns = ns(k)
                if kn == nm && (nsp.isEmpty || kns == nsp) { return k }
            }
        }
        return nil
    }
    static func snp(_ cn: String) -> [[String: Any]] {
        guard i2ld() else { return [] }
        let th = i2at()
        defer { i2dt(th) }
        guard let k = cls(cn) else { return [] }
        let sz = g.pointee.osz != nil ? g.pointee.osz(k) : 0
        guard sz > 0 else { return [] }
        var fds = [(String, Int, String, Bool)]()
        var it: UnsafeMutableRawPointer? = nil
        var n = 0
        while n < 4096 {
            guard let f = g.pointee.cfld(k, &it) else { break }
            n += 1
            let nm = fn(f)
            let off = Int(g.pointee.fof(f))
            let ty = i2tn(g.pointee.fty != nil ? g.pointee.fty(f) : nil) as String
            let fl = g.pointee.ffl != nil ? g.pointee.ffl(f) : 0
            let st = (fl & 0x10) != 0
            fds.append((nm, off, ty, st))
        }
        let ilo: UInt64 = 0x100000000
        let ihi: UInt64 = 0x300000000
        var wn = [trwn](repeating: trwn(), count: 2048)
        let cnt = whp(ilo, ihi, UInt32(sz), UInt32(sz + 256), &wn, 2048)
        var out = [[String: Any]]()
        for i in 0..<Int(cnt) {
            let obj = wn[i].a
            var d: [String: Any] = ["addr": String(format: "0x%llx", obj), "size": sz]
            var flds = [[String: Any]]()
            for (nm, off, ty, st) in fds {
                guard !st else { continue }
                var fd: [String: Any] = ["name": nm, "offset": off, "type": ty]
                let p = UnsafeRawPointer(bitPattern: UInt(obj) + UInt(off))
                if ty.contains("Single") || ty == "System.Single" {
                    var v: Float = 0
                    if hrd(p, &v, 4) { fd["val"] = v }
                } else if ty.contains("Int32") || ty == "System.Int32" {
                    var v: Int32 = 0
                    if hrd(p, &v, 4) { fd["val"] = v }
                } else if ty.contains("Int16") || ty == "System.Int16" {
                    var v: Int16 = 0
                    if hrd(p, &v, 2) { fd["val"] = v }
                } else if ty.contains("Boolean") || ty == "System.Boolean" {
                    var v: UInt8 = 0
                    if hrd(p, &v, 1) { fd["val"] = v != 0 }
                } else if ty.contains("String") {
                    var sp: UInt64 = 0
                    if hrd(p, &sp, 8), sp != 0 {
                        var ln: Int32 = 0
                        if let sb = UnsafeRawPointer(bitPattern: UInt(sp)) {
                            if hrd(sb.advanced(by: 16), &ln, 4), ln > 0, ln < 512 {
                                let bp = sb.advanced(by: 20)
                                var buf = [UInt16](repeating: 0, count: Int(ln))
                                if hrd(bp, &buf, Int(ln) * 2) {
                                    fd["val"] = String(utf16CodeUnits: buf, count: Int(ln))
                                }
                            }
                        }
                    }
                } else {
                    var v: UInt64 = 0
                    if hrd(p, &v, 8) { fd["raw"] = String(format: "0x%llx", v) }
                }
                flds.append(fd)
            }
            d["fields"] = flds
            out.append(d)
            if out.count >= 64 { break }
        }
        return out
    }
    static func trw(_ cn: String) -> [[String: Any]] {
        guard i2ld() else { return [] }
        let th = i2at()
        defer { i2dt(th) }
        guard let k = cls(cn) else { return [] }
        var cmpl = [[String: Any]]()
        var it: UnsafeMutableRawPointer? = nil
        var n = 0
        while n < 4096 {
            guard let f = g.pointee.cfld(k, &it) else { break }
            n += 1
            let nm = fn(f)
            let ty = i2tn(g.pointee.fty != nil ? g.pointee.fty(f) : nil) as String
            if ty.contains("Transform") || ty.contains("Component") || ty.contains("Behaviour") || ty.contains("Renderer") {
                cmpl.append(["name": nm, "type": ty, "offset": Int(g.pointee.fof(f))])
            }
        }
        return cmpl
    }
}
