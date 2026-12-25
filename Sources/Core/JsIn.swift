import Foundation
import ObjectiveC
import MachO
enum JsIn {
    static let log = Cap("jsc", 300)
    private static let lk = NSLock()
    private static var imc: (Int, [String])?
    private static var jtr = 0
    private static var jdn = false
    static func jim() -> [String] {
        var o = [String]()
        for i in 0..<_dyld_image_count() {
            guard let c = _dyld_get_image_name(i) else { continue }
            let p = String(cString: c)
            if p.contains("JavaScriptCore.framework/JavaScriptCore") { o.append(p) }
        }
        return o
    }
    static func uses() -> [String] {
        let c = Int(_dyld_image_count())
        lk.lock()
        if let x = imc, x.0 == c { lk.unlock(); return x.1 }
        lk.unlock()
        var o = [String]()
        for (i, p) in DpEx.aix() {
            let h = hjus(i)
            if !h.isEmpty { o.append("imports:" + (p as NSString).lastPathComponent + " " + h) }
        }
        lk.lock(); imc = (c, o); lk.unlock()
        return o
    }
    static func det() -> [String] {
        let im = jim()
        if im.isEmpty { return [] }
        var o = uses()
        let hm = !HmIn.det().isEmpty
        if objc_lookUpClass("RCTBridge") != nil && !hm { o.append("rn-without-hermes") }
        let h = hjsd() as? [String: Any] ?? [:]
        let live = log.cnt + Int(truncating: (h["evaluateScriptCalls"] as? NSNumber) ?? 0) + Int(truncating: (h["callAsFunctionCalls"] as? NSNumber) ?? 0)
        if live > 0 { o.append("observed:\(live)") }
        if hm && live == 0 { return [] }
        return o.isEmpty ? [] : ["image:JavaScriptCore"] + o
    }
    typealias C1 = @convention(c) (AnyObject, Selector, NSString) -> AnyObject?
    typealias B1 = @convention(block) (AnyObject, NSString) -> AnyObject?
    typealias C2 = @convention(c) (AnyObject, Selector, NSString, AnyObject?) -> AnyObject?
    typealias B2 = @convention(block) (AnyObject, NSString, AnyObject?) -> AnyObject?
    static func rec(_ me: AnyObject, _ s: NSString, _ u: AnyObject?) {
        log.add(["via": "JSContext", "length": s.length, "head": s.length > 200 ? s.substring(to: 200) : s as String,
                 "url": (u as? NSURL)?.absoluteString ?? (u.map { "\($0)" } ?? "")])
    }
    static func ins() {
        guard let c = NSClassFromString("JSContext") else { return }
        if Eng.sh.once("js.eval1") {
            let sl = NSSelectorFromString("evaluateScript:")
            Swzl.hk(c, sl) { o in
                let f = unsafeBitCast(o, to: C1.self)
                let b: B1 = { me, s in rec(me, s, nil); return f(me, sl, s) }
                return b
            }
        }
        if Eng.sh.once("js.eval2") {
            let sl = NSSelectorFromString("evaluateScript:withSourceURL:")
            Swzl.hk(c, sl) { o in
                let f = unsafeBitCast(o, to: C2.self)
                let b: B2 = { me, s, u in rec(me, s, u); return f(me, sl, s, u) }
                return b
            }
        }
        if Cfg.sh.jhk, jtr < 20, !jdn, !jim().isEmpty, !uses().isEmpty || objc_lookUpClass("RCTBridge") != nil {
            jtr += 1
            jdn = (hjin() as? [String: Any])?["installed"] as? Bool ?? false
        }
    }
    static func cap() -> [String: Any] {
        var o = hjsd() as? [String: Any] ?? [:]
        o["jsContextCalls"] = log.sum()
        return o
    }
    static func dmp() -> [String: Any] {
        let ev = det()
        let im = jim()
        var o: [String: Any] = ["detected": !ev.isEmpty, "evidence": ev, "images": im, "linkedImports": uses()]
        ins()
        o["hook"] = Cfg.sh.jhk ? (hjin() as? [String: Any] ?? [:]) : ["installed": false, "reason": "disabled in settings"]
        o["capture"] = cap()
        let mods = hrnm() as? [[String: Any]] ?? []
        o["reactNative"] = ["bridgePresent": objc_lookUpClass("RCTBridge") != nil, "bridgelessHost": objc_lookUpClass("RCTHost") != nil,
                            "hermesPresent": !HmIn.det().isEmpty, "moduleCount": mods.count,
                            "methodCount": mods.reduce(0) { $0 + (($1["methods"] as? [Any])?.count ?? 0) }, "modules": mods]
        if im.isEmpty { o["note"] = "JavaScriptCore is not loaded in this process" }
        return o
    }
}
