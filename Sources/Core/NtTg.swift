import Foundation
import ObjectiveC
final class TgB {
    var id = 0
    var dat = Data()
    var tot = 0
    var skp = false
    var t0 = Date()
    var fb = false
}
enum NtTg {
    private static let lk = NSLock()
    private static var our = Set<UInt>()
    private static var cls = Set<String>()
    private static let key = UnsafeRawPointer(bitPattern: 0x485B)!
    private static let cap = 262_144
    private static func str(_ v: Any?) -> [String: String] {
        guard let d = v as? [AnyHashable: Any] else { return [:] }
        var o = [String: String]()
        for (k, x) in d { o["\(k)"] = (x as? String) ?? "\(x)" }
        return o
    }
    private static func mth(_ v: Any?) -> String {
        if let s = v as? String { return s.uppercased() }
        if let n = v as? NSNumber {
            switch n.intValue {
            case 0: return "GET"
            case 1: return "POST"
            case 2: return "PUT"
            case 3: return "DELETE"
            default: return "METHOD \(n)"
            }
        }
        return "GET"
    }
    private static func hk(_ c: AnyClass, _ s: Selector, _ mk: (IMP) -> Any) {
        guard let m = class_getInstanceMethod(c, s) else { return }
        let cur = method_getImplementation(m)
        let cu = UInt(bitPattern: unsafeBitCast(cur, to: Int.self))
        lk.lock()
        if our.contains(cu) { lk.unlock(); return }
        lk.unlock()
        let imp = imp_implementationWithBlock(mk(cur))
        lk.lock(); our.insert(UInt(bitPattern: unsafeBitCast(imp, to: Int.self))); lk.unlock()
        let ty = method_getTypeEncoding(m)
        if !class_addMethod(c, s, imp, ty) { method_setImplementation(m, imp) }
        NtIn.sh.cnt("tigonHooks")
    }
    static func ini() {
        guard let l = objc_lookUpClass("IGTigonNetworkLayer"), hcin(l) else { return }
        guard Eng.sh.once("tigon.layer") else { return }
        let s = NSSelectorFromString("startRequest:policy:callbacks:")
        typealias C = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?, AnyObject?) -> AnyObject?
        typealias B = @convention(block) (AnyObject, AnyObject?, AnyObject?, AnyObject?) -> AnyObject?
        guard class_getInstanceMethod(l, s) != nil else { NtIn.sh.log("tigon layer selector missing"); return }
        hk(l, s) { o in
            let f = unsafeBitCast(o, to: C.self)
            let b: B = { me, rq, po, cb in
                if NtIn.sh.on, let r = rq, let c = cb { NtTg.beg(r, po, c) }
                return f(me, s, rq, po, cb)
            }
            return b
        }
        NtIn.sh.log("tigon layer hooked")
    }
    private static func beg(_ r: AnyObject, _ po: AnyObject?, _ cb: AnyObject) {
        _ = saf {
            var us = ""
            let u = hkvc(r, "URL")
            if let x = u as? URL { us = x.absoluteString } else if let x = u as? String { us = x }
            guard us.hasPrefix("http") || us.hasPrefix("ws") else { return }
            let hd = str(hkvc(r, "allHTTPHeaderFields"))
            var body: Data?
            var note: String?
            if let bd = hkvc(r, "body") {
                if let d = hkvc(bd, "dataBodyData") as? Data, !d.isEmpty { body = d }
                else if let f = (hkvc(bd, "fileURLFileURL") ?? hkvc(bd, "tailingFileURLTailingFileURL")) as? URL { note = "<file \(f.lastPathComponent)>" }
                else if hkvc(bd, "httpBodyGenerator") != nil { note = "<stream>" }
            }
            var rb: String?
            let rsz = body?.count ?? 0
            if var d = body {
                if d.count > 2, d[d.startIndex] == 0x1f, d[d.startIndex + 1] == 0x8b, d.count < cap, let x = NtU.dcmp(d, "gzip") { d = x }
                rb = Ut.bstr(d)
            } else { rb = note }
            var h = hd
            if let sf = hkvc(po ?? r, "surface") as? String, !sf.isEmpty { h["x-hexiar-surface"] = sf }
            let id = NLog.sh.add(url: us, mtd: mth(hkvc(r, "HTTPMethod")), hdr: h, body: rb, kind: "http", cll: ["tigon"], rqSz: rsz)
            guard id > 0 else { return }
            NLog.sh.upd(id) { $0.srf = h["x-hexiar-surface"] }
            let t = TgB()
            t.id = id
            objc_setAssociatedObject(cb, key, t, .OBJC_ASSOCIATION_RETAIN_NONATOMIC)
            tap(object_getClass(cb))
            NtIn.sh.cnt("tigonEntries")
        }
    }
    private static func box(_ o: AnyObject) -> TgB? { objc_getAssociatedObject(o, key) as? TgB }
    private static func tap(_ c: AnyClass?) {
        guard let c = c, hcin(c) else { return }
        let nm = NSStringFromClass(c)
        lk.lock()
        if cls.contains(nm) { lk.unlock(); return }
        cls.insert(nm)
        lk.unlock()
        let rs = NSSelectorFromString("responseReceived:")
        typealias C1 = @convention(c) (AnyObject, Selector, AnyObject?) -> Void
        typealias B1 = @convention(block) (AnyObject, AnyObject?) -> Void
        hk(c, rs) { o in
            let f = unsafeBitCast(o, to: C1.self)
            let b: B1 = { me, r in
                if let t = box(me), let h = r as? HTTPURLResponse { NtTg.rsp(t, h) }
                f(me, rs, r)
            }
            return b
        }
        let bs = NSSelectorFromString("bytesReceived:len:totalBytesExpectedToReceive:")
        typealias C2 = @convention(c) (AnyObject, Selector, UnsafePointer<CChar>?, UInt64, Int64) -> Void
        typealias B2 = @convention(block) (AnyObject, UnsafePointer<CChar>?, UInt64, Int64) -> Void
        hk(c, bs) { o in
            let f = unsafeBitCast(o, to: C2.self)
            let b: B2 = { me, p, n, x in
                if let t = box(me) { NtTg.byt(t, p, n) }
                f(me, bs, p, n, x)
            }
            return b
        }
        let ss = NSSelectorFromString("success:")
        hk(c, ss) { o in
            let f = unsafeBitCast(o, to: C1.self)
            let b: B1 = { me, a in
                if let t = box(me) { NtTg.fin(t, nil) }
                f(me, ss, a)
            }
            return b
        }
        let fs = NSSelectorFromString("failure:summary:")
        typealias C3 = @convention(c) (AnyObject, Selector, AnyObject?, AnyObject?) -> Void
        typealias B3 = @convention(block) (AnyObject, AnyObject?, AnyObject?) -> Void
        hk(c, fs) { o in
            let f = unsafeBitCast(o, to: C3.self)
            let b: B3 = { me, e, sm in
                if let t = box(me) { NtTg.fin(t, e ?? ("failure" as NSString)) }
                f(me, fs, e, sm)
            }
            return b
        }
        NtIn.sh.log("tigon callbacks \(nm)")
    }
    private static func rsp(_ t: TgB, _ h: HTTPURLResponse) {
        let ms = Date().timeIntervalSince(t.t0) * 1000
        let hd = str(h.allHeaderFields)
        let mm = h.mimeType ?? ""
        let md = mm.hasPrefix("image/") || mm.hasPrefix("video/") || mm.hasPrefix("audio/")
        t.skp = md || !(mm.isEmpty || mm.contains("json") || mm.contains("text") || mm.contains("xml") || mm.contains("javascript") || mm.contains("form") || mm.contains("graphql"))
        t.fb = true
        NLog.sh.upd(t.id) { e in
            e.code = h.statusCode
            e.rsH = hd
            e.mime = h.mimeType
            e.tm["ttfbMs"] = (ms * 10).rounded() / 10
            e.tm["protocol"] = "tigon"
        }
    }
    private static func byt(_ t: TgB, _ p: UnsafePointer<CChar>?, _ n: UInt64) {
        t.tot += Int(clamping: n)
        guard !t.skp, let p = p, n > 0, t.dat.count < cap else { return }
        let k = min(Int(clamping: n), cap - t.dat.count)
        p.withMemoryRebound(to: UInt8.self, capacity: k) { t.dat.append($0, count: k) }
    }
    private static func fin(_ t: TgB, _ er: Any?) {
        let d = t.dat
        let n = t.tot
        let sk = t.skp
        let t0 = t.t0
        NLog.sh.upd(t.id) { e in
            e.fin = true
            e.dur = Date().timeIntervalSince(t0)
            e.rsSz = n
            if !sk && !d.isEmpty { e.sb(d) }
            if let x = er as? NSError { e.fail(x) }
            else if let x = er { e.error = "\(x)"; e.ecat = "other" }
        }
    }
}
