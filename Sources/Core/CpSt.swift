import UIKit
import ObjectiveC
import MachO
import CoreMotion
enum CpSt {
    private static let mxn = 12000
    private static let mxs = 600
    private static func orn(_ o: UIInterfaceOrientation) -> String {
        switch o {
        case .portrait: return "portrait"
        case .portraitUpsideDown: return "portraitUpsideDown"
        case .landscapeLeft: return "landscapeLeft"
        case .landscapeRight: return "landscapeRight"
        default: return "unknown"
        }
    }
    private static func dvo(_ o: UIDeviceOrientation) -> String {
        switch o {
        case .portrait: return "portrait"
        case .portraitUpsideDown: return "portraitUpsideDown"
        case .landscapeLeft: return "landscapeLeft"
        case .landscapeRight: return "landscapeRight"
        case .faceUp: return "faceUp"
        case .faceDown: return "faceDown"
        default: return "unknown"
        }
    }
    static func ori() -> [String: Any] {
        Ut.onM {
            var d = [String: Any]()
            let sc = UIApplication.shared.connectedScenes.compactMap { $0 as? UIWindowScene }
            let a = sc.first(where: { $0.activationState == .foregroundActive }) ?? sc.first
            if let a = a {
                d["interface"] = orn(a.interfaceOrientation)
                d["landscape"] = a.interfaceOrientation.isLandscape
                d["sceneSize"] = Ut.rect(a.coordinateSpace.bounds)
                d["sceneState"] = a.activationState.rawValue
                if let w = a.windows.first(where: { $0.isKeyWindow }) ?? a.windows.first {
                    let i = w.safeAreaInsets
                    d["safeArea"] = [Double(i.top), Double(i.left), Double(i.bottom), Double(i.right)]
                    d["sizeClass"] = [w.traitCollection.horizontalSizeClass.rawValue, w.traitCollection.verticalSizeClass.rawValue]
                }
            }
            d["device"] = dvo(UIDevice.current.orientation)
            let s = UIScreen.main
            d["screen"] = Ut.rect(s.bounds)
            d["native"] = Ut.rect(s.nativeBounds)
            d["scale"] = Double(s.scale)
            d["idiom"] = UIDevice.current.userInterfaceIdiom.rawValue
            return d
        }
    }
    static func snp(_ lim: Int = mxn) -> [String: Any] {
        let t0 = CFAbsoluteTimeGetCurrent()
        var seen = [String: AnyClass]()
        var wins = [[String: Any]]()
        var cnt = 0
        var on = 0
        var swu = [String]()
        var sws = [[String: Any]]()
        Ut.onM {
            var ws = [UIWindow]()
            for sc in UIApplication.shared.connectedScenes.compactMap({ $0 as? UIWindowScene }) { ws += sc.windows }
            if ws.isEmpty { ws = UIApplication.shared.windows }
            for w in ws where !w.isHidden && !(w is OvWn) {
                if String(describing: type(of: w)).hasPrefix("Ov") { continue }
                var c = Ctx(lim: lim)
                let r = nod(w, w, &seen, &c, &swu, &sws, 0)
                cnt += c.n
                on += c.on
                wins.append(["class": String(describing: type(of: w)), "frame": Ut.rect(w.frame), "level": Double(w.windowLevel.rawValue), "key": w.isKeyWindow, "scene": w.windowScene.map { String(describing: type(of: $0)) } ?? "", "root": r])
            }
        }
        var cls = [[String: Any]]()
        for (n, c) in seen.sorted(by: { $0.key < $1.key }) { cls.append(cdt(n, c)) }
        return [
            "kind": "capture", "schema": 2, "tool": "Hexiar", "version": Cfg.ver,
            "time": Ut.iso(Date()), "epochMs": Int64(Date().timeIntervalSince1970 * 1000),
            "orientation": ori(), "viewCount": cnt, "onScreenCount": on,
            "windows": wins, "swiftUI": swu, "swiftUIElements": sws, "classes": cls,
            "ms": Int((CFAbsoluteTimeGetCurrent() - t0) * 1000)
        ]
    }
    static func run() -> (String, URL?) {
        var out = snp()
        out["device"] = mtn()
        let d = (try? JSONSerialization.data(withJSONObject: out, options: [.prettyPrinted, .sortedKeys])) ?? Data()
        let s = String(data: d, encoding: .utf8) ?? "{}"
        return (s, FlMg.sh.save(pfx: "capture", cont: s, ext: "json"))
    }
    private struct Ctx {
        var lim: Int
        var n = 0
        var on = 0
        var sw = 0
        init(lim: Int) { self.lim = lim }
    }
    private static func imp(_ c: AnyClass, _ s: Selector) -> [String: Any] {
        guard let i = class_getInstanceMethod(c, s) else { return [:] }
        return offs(UnsafeRawPointer(bitPattern: UInt(bitPattern: method_getImplementation(i)))).merging(["owner": String(cString: class_getName(c))]) { a, _ in a }
    }
    private static func axn(_ o: NSObject, _ dp: Int, _ cap: inout Int, _ seen: inout [String: AnyClass], _ out: inout [[String: Any]], _ path: String) {
        if dp > 6 || cap <= 0 { return }
        cap -= 1
        let cl: AnyClass = object_getClass(o) ?? type(of: o)
        let cn = String(cString: class_getName(cl))
        if seen[cn] == nil { seen[cn] = cl }
        var e: [String: Any] = ["class": cn, "path": path, "addr": Ut.hex(UInt(bitPattern: Unmanaged.passUnretained(o).toOpaque())), "isa": offs(UnsafeRawPointer(bitPattern: unsafeBitCast(cl, to: UInt.self)))]
        if let l = o.accessibilityLabel, !l.isEmpty { e["label"] = String(l.prefix(200)) }
        if let v = o.accessibilityValue, !v.isEmpty { e["value"] = String(v.prefix(200)) }
        if let h = o.accessibilityHint, !h.isEmpty { e["hint"] = String(h.prefix(120)) }
        if let i = (o as? UIAccessibilityIdentification)?.accessibilityIdentifier, !i.isEmpty { e["id"] = i }
        e["traits"] = o.accessibilityTraits.rawValue
        e["frame"] = Ut.rect(o.accessibilityFrame)
        e["depth"] = dp
        out.append(e)
        var n = o.accessibilityElementCount()
        if n == NSNotFound || n < 0 { n = 0 }
        for i in 0..<min(n, 80) {
            if let c = o.accessibilityElement(at: i) as? NSObject, c !== o { axn(c, dp + 1, &cap, &seen, &out, path + "/" + String(i)) }
        }
        if n == 0, let ch = o.accessibilityElements {
            for (i, x) in ch.prefix(80).enumerated() { if let c = x as? NSObject, c !== o { axn(c, dp + 1, &cap, &seen, &out, path + "/" + String(i)) } }
        }
    }
    private static func nod(_ v: UIView, _ w: UIWindow, _ seen: inout [String: AnyClass], _ c: inout Ctx, _ swu: inout [String], _ sws: inout [[String: Any]], _ dp: Int) -> [String: Any] {
        c.n += 1
        let cl: AnyClass = object_getClass(v) ?? type(of: v)
        let cn = String(cString: class_getName(cl))
        if seen[cn] == nil { seen[cn] = cl }
        let wf = v.convert(v.bounds, to: w)
        let vis = !v.isHidden && v.alpha > 0.01 && wf.width > 0 && wf.height > 0 && wf.intersects(w.bounds)
        if vis { c.on += 1 }
        var d: [String: Any] = [
            "class": cn,
            "addr": Ut.hex(UInt(bitPattern: Unmanaged.passUnretained(v).toOpaque())),
            "isa": offs(UnsafeRawPointer(bitPattern: unsafeBitCast(cl, to: UInt.self))),
            "frame": Ut.rect(v.frame),
            "bounds": Ut.rect(v.bounds),
            "inWindow": Ut.rect(wf),
            "onScreen": vis,
            "alpha": Double(v.alpha),
            "hidden": v.isHidden,
            "ui": v.isUserInteractionEnabled,
            "tag": v.tag,
            "layer": String(cString: class_getName(object_getClass(v.layer) ?? CALayer.self))
        ]
        if let a = v.accessibilityLabel { d["axLabel"] = a }
        if let a = v.accessibilityIdentifier { d["axId"] = a }
        if let vc = v.next as? UIViewController {
            let k: AnyClass = object_getClass(vc) ?? type(of: vc)
            let kn = String(cString: class_getName(k))
            if seen[kn] == nil { seen[kn] = k }
            d["vc"] = kn
            d["vcTitle"] = vc.title ?? ""
        }
        if let g = v.gestureRecognizers, !g.isEmpty {
            d["gestures"] = g.prefix(12).map { ["class": String(cString: class_getName(object_getClass($0) ?? type(of: $0))), "enabled": $0.isEnabled, "state": $0.state.rawValue] as [String: Any] }
        }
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
        if let ct = v as? UIControl {
            var ac = [[String: Any]]()
            for t in htg(ct).prefix(8) {
                let o = t as AnyObject
                let tc: AnyClass = object_getClass(o) ?? type(of: o)
                let tn = String(cString: class_getName(tc))
                for ev in [UIControl.Event.touchDown, .touchUpInside, .valueChanged, .editingChanged, .primaryActionTriggered, .touchUpOutside, .editingDidEnd] {
                    for a in ct.actions(forTarget: o is NSNull ? nil : t, forControlEvent: ev) ?? [] {
                        var e: [String: Any] = ["target": tn, "sel": a, "event": ev.rawValue]
                        let m = imp(tc, NSSelectorFromString(a))
                        if !m.isEmpty { e["imp"] = m }
                        ac.append(e)
                    }
                }
            }
            if !ac.isEmpty { d["actions"] = ac }
        }
        if cn.contains("HostingView") || cn.contains("SwiftUI") || cn.contains("_UIHostingView") {
            var cap = mxs
            var out = [[String: Any]]()
            axn(v, 0, &cap, &seen, &out, "0")
            if !out.isEmpty {
                for i in 0..<out.count { out[i]["host"] = d["addr"] ?? "" }
                d["swiftUIElements"] = out.count
                sws += out
            }
            if c.sw < 3 {
                c.sw += 1
                var s = ""
                dump(v, to: &s, maxDepth: 4, maxItems: 40)
                let cut = String(s.prefix(6000))
                d["swiftUI"] = cut
                swu.append(cn + " " + (d["addr"] as? String ?? "") + "\n" + cut)
            }
        }
        if dp < 60 && c.n < c.lim {
            let k = v.subviews
            if !k.isEmpty {
                var ch = [[String: Any]]()
                for x in k {
                    if c.n >= c.lim { break }
                    ch.append(nod(x, w, &seen, &c, &swu, &sws, dp + 1))
                }
                d["subs"] = ch
            }
        }
        return d
    }
    private static func hx(_ c: UIColor?) -> String {
        guard let c = c else { return "" }
        var r: CGFloat = 0, g: CGFloat = 0, b: CGFloat = 0, a: CGFloat = 0
        c.getRed(&r, green: &g, blue: &b, alpha: &a)
        guard (r + g + b + a).isFinite else { return "" }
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
            d["ifOrient"] = ori()["interface"] ?? "unknown"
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
