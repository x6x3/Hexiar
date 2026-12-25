import UIKit
import MachO
final class CfgX: NSObject, XMLParserDelegate {
    var fe = [[String: String]]()
    var cur: [String: String]?
    var pr = [[String: String]]()
    func parser(_ p: XMLParser, didStartElement n: String, namespaceURI: String?, qualifiedName: String?, attributes a: [String: String]) {
        if n == "feature" { cur = ["name": a["name"] ?? ""] }
        else if n == "param", cur != nil, let k = a["name"], let v = a["value"] { cur?[k] = v }
        else if n == "plugin" { fe.append(["name": a["name"] ?? "", "spec": a["spec"] ?? ""]) }
        else if ["preference", "access", "allow-navigation", "content"].contains(n) { var d = a; d["tag"] = n; pr.append(d) }
    }
    func parser(_ p: XMLParser, didEndElement n: String, namespaceURI: String?, qualifiedName: String?) {
        if n == "feature", let c = cur { fe.append(c); cur = nil }
    }
}
enum WvIn {
    static let log = Cap("webview", 400)
    private static let lk = NSLock()
    private static var hs = [String: [String: Any]]()
    static func det() -> [String] {
        var o = [String]()
        for n in ["CDVViewController", "CDVPlugin", "CDVInvokedUrlCommand", "CAPBridge", "CAPBridgeViewController", "CAPPlugin"] where objc_lookUpClass(n) != nil { o.append("class:" + n) }
        for i in 0..<_dyld_image_count() {
            guard let c = _dyld_get_image_name(i) else { continue }
            let p = String(cString: c)
            if p.contains("/Cordova.framework/") || p.contains("/Capacitor.framework/") { o.append("image:" + (p as NSString).lastPathComponent) }
        }
        let fm = FileManager.default
        for f in ["www/cordova.js", "www/cordova_plugins.js", "public/cordova.js", "capacitor.config.json", "public/native-bridge.js", "config.xml"] where fm.fileExists(atPath: RtIn.adr + "/" + f) {
            o.append("file:" + f)
        }
        return o
    }
    static func sm(_ a: AnyObject?) -> String {
        guard let a = a else { return "" }
        let s = "\(a)"
        return s.count > 300 ? String(s.prefix(300)) + "..." : s
    }
    typealias CE = @convention(c) (AnyObject, Selector, AnyObject) -> Bool
    typealias BE = @convention(block) (AnyObject, AnyObject) -> Bool
    typealias CA = @convention(c) (AnyObject, Selector, AnyObject, NSString) -> Void
    typealias BA = @convention(block) (AnyObject, AnyObject, NSString) -> Void
    typealias CM = @convention(c) (AnyObject, Selector, AnyObject, AnyObject) -> Void
    typealias BM = @convention(block) (AnyObject, AnyObject, AnyObject) -> Void
    typealias CJ = @convention(c) (AnyObject, Selector, NSString, AnyObject?) -> Void
    typealias BJ = @convention(block) (AnyObject, NSString, AnyObject?) -> Void
    static func hdl(_ h: AnyObject, _ n: String) {
        guard let c = object_getClass(h), hsfc(c) else { return }
        let cn = NSStringFromClass(c)
        lk.lock()
        if hs[n] == nil, hs.count < 200 { hs[n] = ["name": n, "handler": cn] }
        lk.unlock()
        guard Eng.sh.once("wv.msg." + cn) else { return }
        let sl = NSSelectorFromString("userContentController:didReceiveScriptMessage:")
        guard class_getInstanceMethod(c, sl) != nil else { return }
        Swzl.hk(c, sl) { o in
            let f = unsafeBitCast(o, to: CM.self)
            let b: BM = { me, u, m in
                log.add(["dir": "js->native", "handler": cn, "name": (hkvc(m, "name") as? String) ?? "", "body": sm(hkvc(m, "body") as AnyObject?)])
                f(me, sl, u, m)
            }
            return b
        }
    }
    static func ins() {
        if let c = NSClassFromString("CDVCommandQueue"), Eng.sh.once("wv.cdv") {
            let sl = NSSelectorFromString("execute:")
            Swzl.hk(c, sl) { o in
                let f = unsafeBitCast(o, to: CE.self)
                let b: BE = { me, cmd in
                    log.add(["dir": "js->native", "bridge": "cordova", "class": (hkvc(cmd, "className") as? String) ?? "",
                             "method": (hkvc(cmd, "methodName") as? String) ?? "", "callbackId": (hkvc(cmd, "callbackId") as? String) ?? "",
                             "args": sm(hkvc(cmd, "arguments") as AnyObject?)])
                    return f(me, sl, cmd)
                }
                return b
            }
        }
        if let c = NSClassFromString("WKUserContentController"), Eng.sh.once("wv.ucc") {
            let sl = NSSelectorFromString("addScriptMessageHandler:name:")
            Swzl.hk(c, sl) { o in
                let f = unsafeBitCast(o, to: CA.self)
                let b: BA = { me, h, n in
                    hdl(h, n as String)
                    f(me, sl, h, n)
                }
                return b
            }
        }
        if let c = NSClassFromString("WKWebView"), Eng.sh.once("wv.eval") {
            let sl = NSSelectorFromString("evaluateJavaScript:completionHandler:")
            Swzl.hk(c, sl) { o in
                let f = unsafeBitCast(o, to: CJ.self)
                let b: BJ = { me, s, h in
                    log.add(["dir": "native->js", "bridge": "evaluateJavaScript", "length": s.length, "head": s.length > 200 ? s.substring(to: 200) : s as String])
                    f(me, sl, s, h)
                }
                return b
            }
        }
    }
    static func cap() -> [String: Any] {
        lk.lock()
        let h = hs.values.sorted { ($0["name"] as? String ?? "") < ($1["name"] as? String ?? "") }
        lk.unlock()
        return ["messageHandlers": h, "calls": log.sum()]
    }
    static func cfg() -> [String: Any] {
        var o = [String: Any]()
        let fm = FileManager.default
        for r in ["config.xml", "www/config.xml"] {
            let p = RtIn.adr + "/" + r
            guard let d = try? Data(contentsOf: URL(fileURLWithPath: p)) else { continue }
            let x = XMLParser(data: d)
            let dl = CfgX()
            x.delegate = dl
            x.parse()
            o["configXml"] = p
            o["features"] = dl.fe
            o["preferences"] = dl.pr
            break
        }
        for r in ["capacitor.config.json", "public/capacitor.config.json"] {
            let p = RtIn.adr + "/" + r
            if let d = try? Data(contentsOf: URL(fileURLWithPath: p)), let j = try? JSONSerialization.jsonObject(with: d) {
                o["capacitorConfig"] = j
                break
            }
        }
        if let l = try? fm.contentsOfDirectory(atPath: RtIn.adr + "/www") { o["wwwFiles"] = l.sorted() }
        if let l = try? fm.contentsOfDirectory(atPath: RtIn.adr + "/public") { o["publicFiles"] = l.sorted() }
        if let d = try? Data(contentsOf: URL(fileURLWithPath: RtIn.adr + "/www/cordova_plugins.js")), let s = String(data: d, encoding: .utf8) {
            o["cordovaPluginsJs"] = String(s.prefix(6000))
        }
        return o
    }
    static func plg() -> [[String: Any]] {
        var o = [[String: Any]]()
        let n = Int(objc_getClassList(nil, 0))
        let buf = UnsafeMutablePointer<AnyClass?>.allocate(capacity: max(n, 1))
        let m = Int(objc_getClassList(AutoreleasingUnsafeMutablePointer(buf), Int32(n)))
        for i in 0..<min(m, n) {
            guard let c = buf[i], hsfc(c), hcin(c) else { continue }
            var s: AnyClass? = class_getSuperclass(c)
            var k = ""
            var d = 0
            while let x = s, d < 24 {
                let nm = NSStringFromClass(x)
                if nm == "CDVPlugin" { k = "cordova"; break }
                if nm == "CAPPlugin" { k = "capacitor"; break }
                s = class_getSuperclass(x); d += 1
            }
            if k.isEmpty { continue }
            var e: [String: Any] = ["class": NSStringFromClass(c), "kind": k]
            if let im = class_getImageName(c) { e["image"] = (String(cString: im) as NSString).lastPathComponent }
            o.append(e)
        }
        buf.deallocate()
        return o.sorted { ($0["class"] as? String ?? "") < ($1["class"] as? String ?? "") }
    }
    static func wvs() -> [[String: Any]] {
        Ut.onM {
            var o = [[String: Any]]()
            guard let wk = NSClassFromString("WKWebView") else { return o }
            var q = [UIView]()
            for w in VwDm.wins() { q.append(w) }
            var n = 0
            while !q.isEmpty, n < 20000 {
                let v = q.removeFirst(); n += 1
                q += v.subviews
                guard v.isKind(of: wk) else { continue }
                var d: [String: Any] = ["class": NSStringFromClass(type(of: v)), "address": Ut.ptr(v), "frame": Ut.rect(v.frame)]
                if let u = hkvc(v, "URL") as? URL { d["url"] = u.absoluteString }
                if let t = hkvc(v, "title") as? String { d["title"] = t }
                if let l = hkvc(v, "isLoading") { d["loading"] = "\(l)" }
                o.append(d)
            }
            return o
        }
    }
    static func dmp() -> [String: Any] {
        ins()
        let ev = det()
        var o: [String: Any] = ["detected": !ev.isEmpty, "evidence": ev]
        o["config"] = cfg()
        o["plugins"] = plg()
        o["webViews"] = wvs()
        var f = [String: Any]()
        for n in ["CDVViewController", "CAPBridgeViewController"] where objc_lookUpClass(n) != nil { f[n] = true }
        o["frameworks"] = f
        o["capture"] = cap()
        return o
    }
}
