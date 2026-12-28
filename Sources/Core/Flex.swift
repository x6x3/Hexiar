import UIKit
struct FRow {
    var t: String
    var s: String
    var key: String? = nil
    var typ: String = ""
}
struct FNod {
    let v: UIView
    let dep: Int
    let kid: Bool
    let open: Bool
}
final class Flex {
    static let sh = Flex()
    weak var sel: UIView? { didSet { post() } }
    weak var ref: UIView?
    var on = false { didSet { post() } }
    var xp = Set<ObjectIdentifier>()
    private func post() { Ut.mp(.fxc) }
    func pick(_ p: CGPoint) {
        let ws = VwDm.wins().sorted { $0.windowLevel.rawValue > $1.windowLevel.rawValue }
        for w in ws where !w.isHidden {
            if let v = top(w, p), v !== w {
                ref = sel
                sel = v
                return
            }
        }
    }
    private func top(_ v: UIView, _ p: CGPoint) -> UIView? {
        guard !v.isHidden, v.alpha > 0.01 else { return nil }
        let q = v.convert(p, from: nil), hit = v.point(inside: q, with: nil)
        if v.clipsToBounds && !hit { return nil }
        for s in v.subviews.reversed() { if let r = top(s, p) { return r } }
        let bare = type(of: v) == UIView.self && v.subviews.isEmpty && v.gestureRecognizers == nil && (v.backgroundColor?.cgColor.alpha ?? 0) < 0.01
        return hit && !bare ? v : nil
    }
    func nod() -> [FNod] {
        var out = [FNod]()
        func walk(_ v: UIView, _ d: Int) {
            guard out.count < 6000 else { return }
            let o = xp.contains(ObjectIdentifier(v))
            out.append(FNod(v: v, dep: d, kid: !v.subviews.isEmpty, open: o))
            if o { v.subviews.forEach { walk($0, d + 1) } }
        }
        VwDm.wins().forEach { walk($0, 0) }
        return out
    }
    func rvl(_ v: UIView) {
        var c = v.superview
        while let s = c { xp.insert(ObjectIdentifier(s)); c = s.superview }
        if let w = v.window { xp.insert(ObjectIdentifier(w)) }
    }
    func col(_ c: UIColor?) -> String {
        guard let c = c else { return "nil" }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        guard c.getRed(&r, green: &g, blue: &b, alpha: &a) else { return "\(c)" }
        return String(format: "#%02X%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255), Int(a * 255))
    }
    func info(_ v: UIView) -> [FRow] {
        var o = [FRow]()
        o.append(FRow(t: "class", s: NSStringFromClass(type(of: v))))
        o.append(FRow(t: "addr", s: Ut.ptr(v)))
        o.append(FRow(t: "frame", s: Ut.rect(v.frame), key: "frame", typ: "{CGRect"))
        o.append(FRow(t: "bounds", s: Ut.rect(v.bounds)))
        o.append(FRow(t: "bg", s: col(v.backgroundColor), key: "backgroundColor", typ: "@\"UIColor\""))
        o.append(FRow(t: "alpha", s: String(format: "%.2f", v.alpha), key: "alpha", typ: "d"))
        o.append(FRow(t: "hidden", s: v.isHidden ? "true" : "false", key: "hidden", typ: "B"))
        o.append(FRow(t: "touch", s: v.isUserInteractionEnabled ? "true" : "false", key: "userInteractionEnabled", typ: "B"))
        o.append(FRow(t: "clip", s: v.clipsToBounds ? "true" : "false", key: "clipsToBounds", typ: "B"))
        o.append(FRow(t: "tag", s: "\(v.tag)", key: "tag", typ: "q"))
        if let t = VwDm.txt(of: v) { o.append(FRow(t: "text", s: t, key: v is UIButton ? nil : "text", typ: "@\"NSString\"")) }
        o.append(FRow(t: "radius", s: String(format: "%.1f", v.layer.cornerRadius)))
        o.append(FRow(t: "cons", s: "\(v.constraints.count)"))
        o.append(FRow(t: "subs", s: "\(v.subviews.count)"))
        if let id = v.accessibilityIdentifier, !id.isEmpty { o.append(FRow(t: "a11y id", s: id)) }
        if let l = v.accessibilityLabel, !l.isEmpty { o.append(FRow(t: "a11y lbl", s: l)) }
        if let l = v.accessibilityValue, !l.isEmpty { o.append(FRow(t: "a11y val", s: l)) }
        if let vc = v.next as? UIViewController { o.append(FRow(t: "ctrl", s: NSStringFromClass(type(of: vc)))) }
        var chn = [String](), c: AnyClass? = type(of: v)
        while let k = c { chn.append(NSStringFromClass(k)); c = class_getSuperclass(k) }
        o.append(FRow(t: "chain", s: chn.joined(separator: " > ")))
        for (i, k) in v.constraints.prefix(30).enumerated() { o.append(FRow(t: "con\(i)", s: k.description)) }
        return o
    }
    func val(_ x: Any?, _ typ: String) -> String {
        guard let x = x else { return "nil" }
        if let n = x as? NSNumber {
            if typ == "B" || typ == "c" { return n.boolValue ? "true" : "false" }
            return "\(n)"
        }
        if let v = x as? NSValue {
            let t = String(cString: v.objCType)
            if t.hasPrefix("{CGRect") { return Ut.rect(v.cgRectValue) }
            if t.hasPrefix("{CGPoint") { return "\(v.cgPointValue)" }
            if t.hasPrefix("{CGSize") { return "\(v.cgSizeValue)" }
            if t.hasPrefix("{UIEdge") { return "\(v.uiEdgeInsetsValue)" }
            return "\(v)"
        }
        if let c = x as? UIColor { return col(c) }
        return String("\(x)".prefix(160)).replacingOccurrences(of: "\n", with: " ")
    }
    func prp(_ o: NSObject) -> [FRow] {
        var out = [FRow](), seen = Set<String>()
        var c: AnyClass? = type(of: o)
        while let k = c, k !== NSObject.self {
            var n: UInt32 = 0
            if let l = class_copyPropertyList(k, &n) {
                for i in 0..<Int(n) {
                    let nm = String(cString: property_getName(l[i]))
                    guard seen.insert(nm).inserted else { continue }
                    let at = property_getAttributes(l[i]).map { String(cString: $0) } ?? ""
                    let pts = at.components(separatedBy: ",")
                    guard let tp = pts.first?.dropFirst(), !tp.isEmpty else { continue }
                    let typ = String(tp)
                    let ro = pts.contains("R")
                    let g = pts.first(where: { $0.hasPrefix("G") }).map { String($0.dropFirst()) } ?? nm
                    guard o.responds(to: Selector(g)) else { out.append(FRow(t: nm, s: "?", typ: typ)); continue }
                    let ok = typ.hasPrefix("@") || "BcCsSiIlLqQfd".contains(typ.prefix(1)) || typ.hasPrefix("{CGRect") || typ.hasPrefix("{CGPoint") || typ.hasPrefix("{CGSize") || typ.hasPrefix("{UIEdge")
                    guard ok, !typ.hasPrefix("@?") else { out.append(FRow(t: nm, s: typ)); continue }
                    out.append(FRow(t: nm, s: val(hkvc(o, nm), typ), key: ro ? nil : nm, typ: typ))
                }
                free(l)
            }
            c = class_getSuperclass(k)
        }
        return out
    }
    func ivr(_ o: NSObject) -> [FRow] {
        var out = [FRow](), c: AnyClass? = type(of: o)
        while let k = c, k !== NSObject.self {
            var n: UInt32 = 0
            if let l = class_copyIvarList(k, &n) {
                for i in 0..<Int(n) {
                    let nm = ivar_getName(l[i]).map { String(cString: $0) } ?? "?"
                    let tp = ivar_getTypeEncoding(l[i]).map { String(cString: $0) } ?? ""
                    var s = tp
                    if tp.hasPrefix("@"), let x = object_getIvar(o, l[i]) { s = val(x, tp) }
                    out.append(FRow(t: nm, s: s))
                }
                free(l)
            }
            c = class_getSuperclass(k)
        }
        return out
    }
    func mth(_ o: NSObject) -> [FRow] {
        var out = [FRow](), c: AnyClass? = type(of: o)
        while let k = c, k !== NSObject.self {
            var n: UInt32 = 0
            if let l = class_copyMethodList(k, &n) {
                for i in 0..<Int(n) {
                    out.append(FRow(t: "- " + NSStringFromSelector(method_getName(l[i])), s: NSStringFromClass(k)))
                }
                free(l)
            }
            c = class_getSuperclass(k)
        }
        return out
    }
    func hex(_ s: String) -> UIColor? {
        var t = s.trimmingCharacters(in: .whitespaces).replacingOccurrences(of: "#", with: "")
        if t.lowercased() == "clear" || t.lowercased() == "nil" { return .clear }
        if t.count == 6 { t += "FF" }
        guard t.count == 8, let n = UInt64(t, radix: 16) else { return nil }
        return UIColor(red: CGFloat((n >> 24) & 255) / 255, green: CGFloat((n >> 16) & 255) / 255, blue: CGFloat((n >> 8) & 255) / 255, alpha: CGFloat(n & 255) / 255)
    }
    func psr(_ s: String, _ typ: String) -> Any? {
        let t = s.trimmingCharacters(in: .whitespaces)
        if typ == "B" || typ == "c" { return ["1", "true", "yes", "on"].contains(t.lowercased()) as NSNumber }
        if "sSiIlLqQ".contains(typ.prefix(1)) || typ == "C" { return Int(t).map { NSNumber(value: $0) } }
        if typ == "f" || typ == "d" { return Double(t).map { NSNumber(value: $0) } }
        if typ.hasPrefix("@\"UIColor") { return hex(t) }
        if typ.hasPrefix("@\"NSString") || typ == "@" { return t }
        let nums = t.replacingOccurrences(of: "{", with: "").replacingOccurrences(of: "}", with: "")
            .components(separatedBy: CharacterSet(charactersIn: ", ")).filter { !$0.isEmpty }.compactMap { Double($0) }
        if typ.hasPrefix("{CGRect"), nums.count == 4 { return NSValue(cgRect: CGRect(x: nums[0], y: nums[1], width: nums[2], height: nums[3])) }
        if typ.hasPrefix("{CGPoint"), nums.count == 2 { return NSValue(cgPoint: CGPoint(x: nums[0], y: nums[1])) }
        if typ.hasPrefix("{CGSize"), nums.count == 2 { return NSValue(cgSize: CGSize(width: nums[0], height: nums[1])) }
        if typ.hasPrefix("{UIEdge"), nums.count == 4 { return NSValue(uiEdgeInsets: UIEdgeInsets(top: nums[0], left: nums[1], bottom: nums[2], right: nums[3])) }
        return nil
    }
    func edit(_ o: NSObject, _ r: FRow, _ s: String) -> Bool {
        guard let k = r.key, let v = psr(s, r.typ) else { return false }
        let ok = hskv(o, k, v)
        (o as? UIView)?.setNeedsLayout()
        post()
        return ok
    }
    func gaps(_ a: UIView, _ b: UIView) -> [(CGPoint, CGPoint, String)] {
        let x = a.convert(a.bounds, to: nil), y = b.convert(b.bounds, to: nil)
        var o = [(CGPoint, CGPoint, String)]()
        let my = (max(x.minY, y.minY) + min(x.maxY, y.maxY)) / 2
        let mx = (max(x.minX, y.minX) + min(x.maxX, y.maxX)) / 2
        if x.maxX <= y.minX { o.append((CGPoint(x: x.maxX, y: my), CGPoint(x: y.minX, y: my), String(format: "%.1f", y.minX - x.maxX))) }
        else if y.maxX <= x.minX { o.append((CGPoint(x: y.maxX, y: my), CGPoint(x: x.minX, y: my), String(format: "%.1f", x.minX - y.maxX))) }
        if x.maxY <= y.minY { o.append((CGPoint(x: mx, y: x.maxY), CGPoint(x: mx, y: y.minY), String(format: "%.1f", y.minY - x.maxY))) }
        else if y.maxY <= x.minY { o.append((CGPoint(x: mx, y: y.maxY), CGPoint(x: mx, y: x.minY), String(format: "%.1f", x.minY - y.maxY))) }
        if o.isEmpty {
            o.append((CGPoint(x: mx, y: x.minY), CGPoint(x: mx, y: y.minY), String(format: "%.1f", abs(y.minY - x.minY))))
            o.append((CGPoint(x: x.minX, y: my), CGPoint(x: y.minX, y: my), String(format: "%.1f", abs(y.minX - x.minX))))
        }
        return o
    }
}
