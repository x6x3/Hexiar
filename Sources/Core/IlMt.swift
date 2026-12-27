import Foundation
struct Sg {
    var c: String
    var n: String
    var m: UInt
    var a: UInt
    var st: Bool
    var rk: Int
    var rt: Int
    var rn: String
    var ps: [(t: String, k: Int, s: Int)]
    var ab: Bool
    var gn: Bool
    var vt: Bool
}
enum IlMt {
    static let skp: Set<String> = ["Update", "LateUpdate", "FixedUpdate", "OnGUI", ".cctor", "OnRenderObject", "OnWillRenderObject"]
    static func get(_ cn: String, _ k: UnsafeRawPointer, _ nm: String?, _ pc: Int) -> [Sg] {
        var o = [Sg]()
        for x in Ut.gd([Any](), { ixms(k, nm, Int32(pc)) }) {
            guard let d = x as? [String: Any], let n = d["n"] as? String else { continue }
            let ps = (d["ps"] as? [[String: Any]] ?? []).map { (t: $0["t"] as? String ?? "", k: $0["k"] as? Int ?? 0, s: $0["s"] as? Int ?? 1) }
            o.append(Sg(c: cn, n: n, m: UInt((d["m"] as? NSNumber)?.uint64Value ?? 0), a: UInt((d["a"] as? NSNumber)?.uint64Value ?? 0),
                        st: d["st"] as? Bool ?? false, rk: d["ks"] as? Int ?? 1, rt: d["rt"] as? Int ?? 0, rn: d["rn"] as? String ?? "",
                        ps: ps, ab: d["ab"] as? Bool ?? false, gn: d["gn"] as? Bool ?? false, vt: d["vt"] as? Bool ?? false))
        }
        return o
    }
    static func ptr(_ r: UInt64) -> UnsafeMutableRawPointer? { UnsafeMutableRawPointer(bitPattern: UInt(r)) }
    static func vv(_ k: Int, _ tn: String, _ r: UInt64) -> String {
        switch k {
        case 2: return r & 255 != 0 ? "true" : "false"
        case 3: return String(UInt16(truncatingIfNeeded: r))
        case 4: return String(Int8(truncatingIfNeeded: r))
        case 5: return String(UInt8(truncatingIfNeeded: r))
        case 6: return String(Int16(truncatingIfNeeded: r))
        case 7: return String(UInt16(truncatingIfNeeded: r))
        case 8: return String(Int32(truncatingIfNeeded: r))
        case 9: return String(UInt32(truncatingIfNeeded: r))
        case 10: return String(Int64(bitPattern: r))
        case 11: return String(r)
        case 14: return ixst(ptr(r)).map { "\"" + $0 + "\"" } ?? Ut.hex(UInt(r))
        case 0x1d: return ixba(ptr(r))
        case 0x12, 0x1c, 0x15: return ixbn(ptr(r))
        case 0x11: return String(Int32(truncatingIfNeeded: r))
        default: return Ut.hex(UInt(r))
        }
    }
    static func dec(_ g: Sg, _ x: [UInt64], _ f: [Double], _ rt: UInt64, _ rd: Double) -> (a: [String], r: String?) {
        var xi = g.st ? 0 : 1, fi = 0
        var a = [String]()
        var lost = false
        func fl(_ i: Int) -> String {
            guard i < f.count else { return "?" }
            return String(Float(bitPattern: UInt32(truncatingIfNeeded: f[i].bitPattern)))
        }
        for p in g.ps {
            if lost { a.append("?"); continue }
            if p.k == 12 { a.append(fl(fi)); fi += 1; continue }
            if p.k == 13 { a.append(fi < f.count ? String(f[fi]) : "?"); fi += 1; continue }
            if p.k == 0x11 && p.s == 3 {
                let n = p.t.hasSuffix("Vector3") ? 3 : (p.t.hasSuffix("Vector2") ? 2 : (p.t.hasSuffix("Vector4") || p.t.hasSuffix("Quaternion") || p.t.hasSuffix("Color") ? 4 : 0))
                if n == 0 { lost = true; a.append("?"); continue }
                a.append("(" + (0..<n).map { fl(fi + $0) }.joined(separator: ",") + ")")
                fi += n
                continue
            }
            guard xi < 8 else { a.append("?"); continue }
            a.append(vv(p.k, p.t, x[xi]))
            xi += 1
        }
        var r: String?
        if g.rk == 1 { r = vv(g.rt, g.rn, rt) } else if g.rk == 2 { r = g.rt == 12 ? String(Float(bitPattern: UInt32(truncatingIfNeeded: rt))) : String(rd) }
        return (a, r)
    }
    static func sig(_ g: Sg) -> String {
        g.rn + " " + g.c + "." + g.n + "(" + g.ps.map { $0.t }.joined(separator: ", ") + ")"
    }
}
