import UIKit
import MachO
enum FlIn {
    static let log = Cap("flutter", 400)
    private static let lk = NSLock()
    private static var chs = [String: [String: Any]]()
    static let dnm = ["kDartVmSnapshotData", "kDartVmSnapshotInstructions", "kDartIsolateSnapshotData", "kDartIsolateSnapshotInstructions"]
    static func imgs() -> [(UInt32, String)] {
        var o = [(UInt32, String)]()
        for i in 0..<_dyld_image_count() {
            guard let c = _dyld_get_image_name(i) else { continue }
            let p = String(cString: c)
            if p.contains("/Flutter.framework/Flutter") || p.contains("/App.framework/App") { o.append((i, p)) }
        }
        return o
    }
    static func det() -> [String] {
        var o = [String]()
        for (i, p) in imgs() {
            if p.contains("/Flutter.framework/") { o.append("image:Flutter.framework") }
            else if !(hsyz(i, "_kDartVmSnapshotData") as? [String: Any] ?? [:]).isEmpty { o.append("image:App.framework dart-snapshot") }
        }
        for n in ["FlutterEngine", "FlutterViewController"] where objc_lookUpClass(n) != nil { o.append("class:" + n) }
        return o
    }
    static func chn(_ me: AnyObject) -> String {
        (hkvc(me, "name") as? String) ?? (hkvc(me, "_name") as? String) ?? NSStringFromClass(type(of: me))
    }
    static func reg(_ n: String, _ k: String, _ w: String) {
        lk.lock()
        if chs[k + ":" + n] == nil, chs.count < 600 { chs[k + ":" + n] = ["name": n, "kind": k, "via": w] }
        lk.unlock()
    }
    typealias RB = @convention(block) (AnyObject?) -> Void
    typealias HB = @convention(block) (AnyObject, @escaping RB) -> Void
    typealias CS = @convention(c) (AnyObject, Selector, AnyObject?) -> Void
    typealias BS = @convention(block) (AnyObject, AnyObject?) -> Void
    typealias CI = @convention(c) (AnyObject, Selector, NSString, AnyObject?, AnyObject?) -> Void
    typealias BI = @convention(block) (AnyObject, NSString, AnyObject?, AnyObject?) -> Void
    typealias CI2 = @convention(c) (AnyObject, Selector, NSString, AnyObject?) -> Void
    typealias BI2 = @convention(block) (AnyObject, NSString, AnyObject?) -> Void
    typealias CF = @convention(c) (AnyClass, Selector, NSString, AnyObject, AnyObject?) -> AnyObject?
    typealias BF = @convention(block) (AnyClass, NSString, AnyObject, AnyObject?) -> AnyObject?
    typealias CG = @convention(c) (AnyClass, Selector, NSString, AnyObject) -> AnyObject?
    typealias BG = @convention(block) (AnyClass, NSString, AnyObject) -> AnyObject?
    static func sm(_ a: AnyObject?) -> String {
        guard let a = a else { return "" }
        let s = "\(a)"
        return s.count > 300 ? String(s.prefix(300)) + "..." : s
    }
    static func ins() {
        for (cn, kd, fs) in [("FlutterMethodChannel", "method", "methodChannelWithName:binaryMessenger:"),
                             ("FlutterEventChannel", "event", "eventChannelWithName:binaryMessenger:"),
                             ("FlutterBasicMessageChannel", "message", "messageChannelWithName:binaryMessenger:")] {
            guard let c = NSClassFromString(cn) else { continue }
            if Eng.sh.once("fl.f1." + cn) {
                let sl = NSSelectorFromString(fs)
                Swzl.hk(c, sl, meta: true) { o in
                    let f = unsafeBitCast(o, to: CG.self)
                    let b: BG = { me, n, m in reg(n as String, kd, "factory"); return f(me, sl, n, m) }
                    return b
                }
            }
            if Eng.sh.once("fl.f2." + cn) {
                let sl = NSSelectorFromString(fs + "codec:")
                Swzl.hk(c, sl, meta: true) { o in
                    let f = unsafeBitCast(o, to: CF.self)
                    let b: BF = { me, n, m, cd in reg(n as String, kd, "factory"); return f(me, sl, n, m, cd) }
                    return b
                }
            }
        }
        if let c = NSClassFromString("FlutterMethodChannel") {
            if Eng.sh.once("fl.ivk1") {
                let sl = NSSelectorFromString("invokeMethod:arguments:")
                Swzl.hk(c, sl) { o in
                    let f = unsafeBitCast(o, to: CI2.self)
                    let b: BI2 = { me, m, a in
                        let n = chn(me)
                        reg(n, "method", "invoke")
                        log.add(["dir": "native->dart", "channel": n, "method": m as String, "args": sm(a)])
                        f(me, sl, m, a)
                    }
                    return b
                }
            }
            if Eng.sh.once("fl.ivk2") {
                let sl = NSSelectorFromString("invokeMethod:arguments:result:")
                Swzl.hk(c, sl) { o in
                    let f = unsafeBitCast(o, to: CI.self)
                    let b: BI = { me, m, a, r in
                        let n = chn(me)
                        reg(n, "method", "invoke")
                        log.add(["dir": "native->dart", "channel": n, "method": m as String, "args": sm(a)])
                        f(me, sl, m, a, r)
                    }
                    return b
                }
            }
            if Eng.sh.once("fl.hdl") {
                let sl = NSSelectorFromString("setMethodCallHandler:")
                Swzl.hk(c, sl) { o in
                    let f = unsafeBitCast(o, to: CS.self)
                    let b: BS = { me, h in
                        let n = chn(me)
                        reg(n, "method", "handler")
                        guard let h = h else { f(me, sl, nil); return }
                        let orig = unsafeBitCast(h, to: HB.self)
                        let w: HB = { call, res in
                            let m = (hkvc(call, "method") as? String) ?? "?"
                            log.add(["dir": "dart->native", "channel": n, "method": m, "args": sm(hkvc(call, "arguments") as AnyObject?)])
                            orig(call, res)
                        }
                        f(me, sl, unsafeBitCast(w, to: AnyObject.self))
                    }
                    return b
                }
            }
        }
    }
    static func cap() -> [String: Any] {
        lk.lock()
        let c = chs.values.sorted { ($0["name"] as? String ?? "") < ($1["name"] as? String ?? "") }
        lk.unlock()
        return ["channels": c, "calls": log.sum()]
    }
    static func pln() -> [String] {
        guard let pr = objc_getProtocol("FlutterPlugin") else { return [] }
        var o = [String]()
        let n = Int(objc_getClassList(nil, 0))
        let buf = UnsafeMutablePointer<AnyClass?>.allocate(capacity: max(n, 1))
        let m = Int(objc_getClassList(AutoreleasingUnsafeMutablePointer(buf), Int32(n)))
        for i in 0..<min(m, n) {
            guard let c = buf[i], hsfc(c), hcin(c), class_conformsToProtocol(c, pr) else { continue }
            o.append(NSStringFromClass(c))
        }
        buf.deallocate()
        return o.sorted()
    }
    static func snp(_ idx: UInt32, _ nm: String) -> [String: Any] {
        var o = (hsyz(idx, "_" + nm) as? [String: Any]) ?? [:]
        guard let a = o["addr"] as? String, let v = UInt(a.dropFirst(2), radix: 16) else { return o }
        var b = [UInt8](repeating: 0, count: 320)
        var n = 320
        while n >= 64, !hrd(UnsafeRawPointer(bitPattern: v), &b, n) { n /= 2 }
        guard n >= 64 else { return o }
        let mg = b.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 0, as: UInt32.self) }
        o["magic"] = Ut.hex(UInt(mg))
        o["magicValid"] = mg == 0xdcdcf5f5
        guard mg == 0xdcdcf5f5 else { return o }
        let len = b.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 4, as: Int64.self) }
        let kd = b.withUnsafeBytes { $0.loadUnaligned(fromByteOffset: 12, as: Int64.self) }
        o["headerLength"] = Int(len) + 4
        o["kind"] = ["full", "fullJIT", "fullAOT", "module", "invalid"][min(max(Int(kd), 0), 4)]
        o["versionHash"] = String(decoding: b[20..<52].map { $0 }, as: UTF8.self)
        let ft = b[52..<n].prefix { $0 != 0 }
        let fs = String(decoding: ft.map { $0 }, as: UTF8.self)
        o["features"] = fs
        o["headerNote"] = "magic, length and kind are from the Dart source; version hash and features offsets are best effort"
        let l = fs.lowercased()
        o["buildMode"] = l.contains("product") || l.contains("release") ? "release" : l.contains("profile") ? "profile" : l.contains("debug") ? "debug" : "unknown"
        return o
    }
    static func ast() -> [String: Any] {
        var o = [String: Any]()
        let fm = FileManager.default
        for r in ["/Frameworks/App.framework/flutter_assets", "/flutter_assets"] {
            let p = RtIn.adr + r
            guard let l = try? fm.contentsOfDirectory(atPath: p) else { continue }
            o["path"] = p
            o["files"] = l.sorted()
            o["kernelBlob"] = l.contains("kernel_blob.bin")
            o["hasManifest"] = l.contains("AssetManifest.json") || l.contains("AssetManifest.bin")
            if let c = try? fm.subpathsOfDirectory(atPath: p) { o["fileCount"] = c.count }
            break
        }
        return o
    }
    static func eng() -> [[String: Any]] {
        Ut.onM {
            var o = [[String: Any]]()
            var seen = Set<String>()
            var q = [UIViewController]()
            for w in VwDm.wins() { if let r = w.rootViewController { q.append(r) } }
            var n = 0
            while !q.isEmpty, n < 200 {
                let v = q.removeFirst(); n += 1
                q += v.children
                if let p = v.presentedViewController { q.append(p) }
                guard let c = NSClassFromString("FlutterViewController"), v.isKind(of: c), let e = hkvc(v, "engine") as AnyObject? else { continue }
                let id = Ut.ptr(e)
                if seen.contains(id) { continue }
                seen.insert(id)
                var d: [String: Any] = ["engine": NSStringFromClass(type(of: e)), "address": id, "viewController": NSStringFromClass(type(of: v))]
                for k in ["isolateId", "labelPrefix", "observatoryUrl", "vmServiceUrl", "isGpuDisabled"] {
                    if let x = hkvc(e, k) { d[k] = "\(x)" }
                }
                o.append(d)
            }
            return o
        }
    }
    static func dmp() -> [String: Any] {
        ins()
        let ev = det()
        var o: [String: Any] = ["detected": !ev.isEmpty, "evidence": ev]
        var ims = [[String: Any]]()
        var snps = [String: Any]()
        for (i, p) in imgs() {
            var d: [String: Any] = ["path": p, "name": (p as NSString).lastPathComponent, "base": Ut.hex(UInt(bitPattern: _dyld_get_image_header(i)))]
            for (k, v) in RtIn.fwv(p) { d[k] = v }
            ims.append(d)
            for n in dnm {
                let s = snp(i, n)
                if !s.isEmpty { snps[n] = s }
            }
        }
        o["images"] = ims
        o["snapshots"] = snps
        let isa = snps["kDartVmSnapshotInstructions"] != nil || snps["kDartIsolateSnapshotInstructions"] != nil
        let a = ast()
        o["assets"] = a
        let km = (a["kernelBlob"] as? Bool) == true
        let dm = (snps["kDartVmSnapshotData"] as? [String: Any])?["buildMode"] as? String
        o["aot"] = isa
        o["mode"] = km ? "debug (JIT kernel blob)" : isa ? "\(dm ?? "release") (AOT)" : "unknown"
        o["engines"] = eng()
        o["isolateThreads"] = (hthr() as? [[String: Any]] ?? []).compactMap { $0["name"] as? String }.filter { $0.hasPrefix("io.flutter") || $0.contains("dart") || $0.contains("Dart") }
        o["plugins"] = pln()
        o["capture"] = cap()
        o["note"] = "Dart isolate names are not exported by the engine; isolate ids come from FlutterEngine when reachable, threads show the isolate runners."
        return o
    }
}
