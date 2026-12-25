import UIKit
import ObjectiveC
import MachO
import CoreMotion
enum CpSt {
    static func run() -> (String, URL?) {
        let t0 = CFAbsoluteTimeGetCurrent()
        var seen = [String: AnyClass]()
        var wins = [[String: Any]]()
        var cnt = 0
        var swu = [String]()
        Ut.onM {
            for w in UIApplication.shared.windows where !w.isHidden {
                if String(describing: type(of: w)).hasPrefix("Ov") { continue }
                wins.append(["class": String(describing: type(of: w)), "frame": Ut.rect(w.frame), "level": Double(w.windowLevel.rawValue), "key": w.isKeyWindow, "root": nod(w, &seen, &cnt, &swu, 0)])
            }
        }
        let mot = mtn()
        var cls = [[String: Any]]()
        for (n, c) in seen.sorted(by: { $0.key < $1.key }) { cls.append(cdt(n, c)) }
        var out: [String: Any] = [
            "kind": "capture",
            "time": Ut.iso(Date()),
            "viewCount": cnt,
            "windows": wins,
            "swiftUI": swu,
            "classes": cls,
            "device": mot
        ]
        out["ms"] = Int((CFAbsoluteTimeGetCurrent() - t0) * 1000)
        let d = (try? JSONSerialization.data(withJSONObject: out, options: [.prettyPrinted, .sortedKeys])) ?? Data()
        let s = String(data: d, encoding: .utf8) ?? "{}"
        return (s, FlMg.sh.save(pfx: "capture", cont: s, ext: "json"))
    }
    private static func nod(_ v: UIView, _ seen: inout [String: AnyClass], _ cnt: inout Int, _ swu: inout [String], _ dp: Int) -> [String: Any] {
        cnt += 1
        let cl: AnyClass = object_getClass(v) ?? type(of: v)
        let cn = String(cString: class_getName(cl))
        if seen[cn] == nil { seen[cn] = cl }
        var d: [String: Any] = [
            "class": cn,
            "addr": Ut.hex(UInt(bitPattern: Unmanaged.passUnretained(v).toOpaque())),
            "isa": offs(UnsafeRawPointer(bitPattern: unsafeBitCast(cl, to: UInt.self))),
            "frame": Ut.rect(v.frame),
            "bounds": Ut.rect(v.bounds),
            "alpha": Double(v.alpha),
            "hidden": v.isHidden,
            "ui": v.isUserInteractionEnabled,
            "tag": v.tag
        ]
        if let a = v.accessibilityLabel { d["axLabel"] = a }
        if let a = v.accessibilityIdentifier { d["axId"] = a }
        if let l = v as? UILabel {
            d["text"] = l.text ?? ""
            d["font"] = l.font.fontName + " " + String(describing: l.font.pointSize)
            d["color"] = hx(l.textColor)
        } else if let b = v as? UIButton {
            d["title"] = b.currentTitle ?? ""
            d["state"] = Int(b.state.rawValue)
            d["enabled"] = b.isEnabled
        } else if let i = v as? UIImageView {
            d["img"] = i.image.map { "\($0.size.width)x\($0.size.height) " + ($0.accessibilityIdentifier ?? "") } ?? ""
        } else if let t = v as? UITextField {
            d["text"] = t.text ?? ""
            d["hint"] = t.placeholder ?? ""
        } else if let t = v as? UITextView {
            d["text"] = t.text ?? ""
        } else if let s = v as? UISwitch {
            d["on"] = s.isOn
        } else if let s = v as? UISlider {
            d["value"] = Double(s.value); d["min"] = Double(s.minimumValue); d["max"] = Double(s.maximumValue)
        } else if let t = v as? UITableView {
            let n = t.numberOfSections
            d["sections"] = n
            d["items"] = (0..<min(n, 50)).map { t.numberOfRows(inSection: $0) }
        } else if let c = v as? UICollectionView {
            let n = c.numberOfSections
            d["sections"] = n
            d["items"] = (0..<min(n, 50)).map { c.numberOfItems(inSection: $0) }
        }
        if cn.contains("HostingView") || cn.contains("SwiftUI") {
            var s = ""
            dump(v, to: &s, maxDepth: 4, maxItems: 40)
            let cut = String(s.prefix(6000))
            d["swiftUI"] = cut
            swu.append(cn + " " + (d["addr"] as? String ?? "") + "\n" + cut)
        }
        if dp < 40 {
            let k = v.subviews
            if !k.isEmpty { d["subs"] = k.map { nod($0, &seen, &cnt, &swu, dp + 1) } }
        }
        return d
    }
    private static func hx(_ c: UIColor?) -> String {
        guard let c = c else { return "" }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        c.getRed(&r, green: &g, blue: &b, alpha: &a)
        return String(format: "#%02X%02X%02X%02X", Int(r * 255), Int(g * 255), Int(b * 255), Int(a * 255))
    }
    private static func offs(_ p: UnsafeRawPointer?) -> [String: Any] {
        guard let l = RtIn.loc(p) else { return [:] }
        return ["img": (l.img as NSString).lastPathComponent, "off": Ut.hex(l.off)]
    }
    private static func cdt(_ n: String, _ c: AnyClass) -> [String: Any] {
        var d: [String: Any] = ["name": n]
        var ch = [String]()
        var s: AnyClass? = class_getSuperclass(c)
        while let k = s { ch.append(String(cString: class_getName(k))); s = class_getSuperclass(k) }
        d["supers"] = ch
        d["isa"] = offs(UnsafeRawPointer(bitPattern: unsafeBitCast(c, to: UInt.self)))
        var m = [[String: Any]]()
        var mc: UInt32 = 0
        if let ml = class_copyMethodList(c, &mc) {
            for i in 0..<Int(min(mc, 120)) {
                let me = ml[i]
                var e: [String: Any] = ["sel": NSStringFromSelector(method_getName(me)), "types": method_getTypeEncoding(me).map { String(cString: $0) } ?? ""]
                if let l = RtIn.loc(UnsafeRawPointer(bitPattern: UInt(bitPattern: method_getImplementation(me)))) { e["off"] = Ut.hex(l.off); e["img"] = (l.img as NSString).lastPathComponent }
                m.append(e)
            }
            free(ml)
        }
        d["methods"] = m
        d["methodCount"] = Int(mc)
        var pc: UInt32 = 0
        var p = [String]()
        if let pl = class_copyPropertyList(c, &pc) {
            for i in 0..<Int(min(pc, 120)) { p.append(String(cString: property_getName(pl[i])) + " " + (property_getAttributes(pl[i]).map { String(cString: $0) } ?? "")) }
            free(pl)
        }
        d["props"] = p
        var ic: UInt32 = 0
        var iv = [[String: Any]]()
        if let il = class_copyIvarList(c, &ic) {
            for i in 0..<Int(min(ic, 120)) {
                iv.append(["name": ivar_getName(il[i]).map { String(cString: $0) } ?? "", "type": ivar_getTypeEncoding(il[i]).map { String(cString: $0) } ?? "", "off": ivar_getOffset(il[i])])
            }
            free(il)
        }
        d["ivars"] = iv
        return d
    }
    private static func mtn() -> [String: Any] {
        var d = [String: Any]()
        Ut.onM {
            let s = UIScreen.main
            d["screen"] = Ut.rect(s.bounds)
            d["scale"] = Double(s.scale)
            d["orient"] = UIDevice.current.orientation.rawValue
            d["ifOrient"] = UIApplication.shared.statusBarOrientation.rawValue
        }
        let mm = CMMotionManager()
        if mm.isDeviceMotionAvailable {
            mm.deviceMotionUpdateInterval = 1.0 / 100
            mm.startDeviceMotionUpdates()
            mm.startAccelerometerUpdates()
            let t = CFAbsoluteTimeGetCurrent()
            while mm.deviceMotion == nil && CFAbsoluteTimeGetCurrent() - t < 0.15 { usleep(5000) }
            if let m = mm.deviceMotion {
                d["pitch"] = m.attitude.pitch
                d["roll"] = m.attitude.roll
                d["yaw"] = m.attitude.yaw
                d["gravity"] = [m.gravity.x, m.gravity.y, m.gravity.z]
                d["rot"] = [m.rotationRate.x, m.rotationRate.y, m.rotationRate.z]
            }
            if let a = mm.accelerometerData { d["accel"] = [a.acceleration.x, a.acceleration.y, a.acceleration.z] }
            mm.stopDeviceMotionUpdates()
            mm.stopAccelerometerUpdates()
        }
        return d
    }
}
