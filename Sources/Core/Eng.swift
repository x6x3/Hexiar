import UIKit
import MachO
final class Cap {
    private let lk = NSLock()
    private var a = [[String: Any]]()
    private var n = 0
    private let mx: Int
    private let ty: String
    init(_ ty: String, _ mx: Int = 300) { self.ty = ty; self.mx = mx }
    func add(_ d: [String: Any]) {
        lk.lock()
        n += 1
        if a.count < mx { a.append(d) }
        lk.unlock()
        DyRc.sh.rec(ty, d, cat: "api")
    }
    var cnt: Int { lk.lock(); defer { lk.unlock() }; return n }
    var all: [[String: Any]] { lk.lock(); defer { lk.unlock() }; return a }
    func sum() -> [String: Any] { ["total": cnt, "kept": all.count, "items": all] }
}
final class Eng {
    static let sh = Eng()
    static let rows: [(key: String, sec: String, lbl: String)] = [
        ("objc", "", "ObjC"), ("swift", "swiftMetadata", "Swift"), ("hermes", "hermes", "Hermes"),
        ("jsc", "jsc", "JSC"), ("il2cpp", "il2cpp", "IL2CPP"), ("flutter", "flutter", "Flutter"),
        ("xamarin", "xamarin", "Xamarin"), ("cordova", "webview", "Cordova"), ("cpp", "cpp", "C/C++"), ("virtual", "virtual", "Virtual")
    ]
    private let lk = NSLock()
    private var cch: (Int, [String: [String]])?
    private var ons = Set<String>()
    private var tr = 0
    func once(_ k: String) -> Bool {
        lk.lock(); defer { lk.unlock() }
        return ons.insert(k).inserted
    }
    func ev(_ frsh: Bool = false) -> [String: [String]] {
        let c = Int(_dyld_image_count())
        lk.lock()
        if !frsh, let x = cch, x.0 == c { lk.unlock(); return x.1 }
        lk.unlock()
        var o = [String: [String]]()
        let x: [(String, [String])] = [
            ("objc", dobj()), ("swift", SwIn.det()), ("hermes", HmIn.det()), ("jsc", JsIn.det()),
            ("il2cpp", IlIn.det()), ("flutter", FlIn.det()), ("xamarin", XmIn.det()),
            ("cordova", WvIn.det()), ("cpp", CxIn.det()), ("virtual", VaIn.det())
        ]
        for (k, v) in x where !v.isEmpty { o[k] = v }
        lk.lock(); cch = (c, o); lk.unlock()
        return o
    }
    func dobj() -> [String] {
        var o = [String]()
        var n = 0
        for (_, p) in DpEx.aix() {
            var c: UInt32 = 0
            if let l = objc_copyClassNamesForImage(p, &c) { free(UnsafeMutableRawPointer(mutating: l)); n += Int(c) }
        }
        if n > 0 { o.append("appClasses:\(n)") }
        return o
    }
    func peek() -> [String: [String]]? {
        lk.lock(); defer { lk.unlock() }
        return cch?.1
    }
    func lbl(_ ks: [String]) -> String {
        ks.compactMap { k in Eng.rows.first { $0.key == k }?.lbl }.joined(separator: ", ")
    }
    func warm(_ done: @escaping () -> Void = {}) {
        DispatchQueue.global(qos: .utility).async {
            _ = self.ev()
            DispatchQueue.main.async { done() }
        }
    }
    func use(_ k: String) -> Bool { Cfg.sh.full || ev()[k] != nil }
    func inc() -> [String] { Eng.rows.filter { use($0.key) }.map { $0.key } }
    func eng() -> [String: Any] {
        let e = ev()
        var o = [String: Any]()
        var det = [String]()
        for r in Eng.rows {
            let on = e[r.key] != nil
            o[r.key] = on
            if on { det.append(r.key) }
        }
        o["detected"] = det
        o["included"] = inc()
        o["fullScan"] = Cfg.sh.full
        o["evidence"] = e.mapValues { Array($0.prefix(12)) }
        return o
    }
    func sec() -> [String: Any] {
        var o: [String: Any] = ["engines": eng()]
        o["hermes"] = use("hermes") ? HmIn.dmp() : ["present": false, "skipped": true]
        o["swiftMetadata"] = use("swift") ? SwIn.dmp() : [[String: Any]]()
        o["il2cpp"] = use("il2cpp") ? IlIn.dmp() : ["detected": false, "skipped": true]
        if use("jsc") { o["jsc"] = JsIn.dmp() }
        if use("flutter") { o["flutter"] = FlIn.dmp() }
        if use("xamarin") { o["xamarin"] = XmIn.dmp() }
        if use("cordova") { o["webview"] = WvIn.dmp() }
        if use("cpp") { o["cpp"] = CxIn.dmp() }
        if use("virtual") { o["virtual"] = VaIn.dmp() }
        if TrIn.sh.act { o["trace"] = TrIn.sh.dmp() }
        return o
    }
    func live() -> [String: Any] {
        var o: [String: Any] = ["engines": eng()]
        if use("jsc") { o["jsc"] = JsIn.cap() }
        if use("flutter") { o["flutter"] = FlIn.cap() }
        if use("cordova") { o["webview"] = WvIn.cap() }
        if TrIn.sh.act { o["trace"] = TrIn.sh.dmp() }
        return o
    }
    func hks() {
        guard Gate.rdy else { return }
        JsIn.ins()
        FlIn.ins()
        WvIn.ins()
    }
    func beg() {
        guard Gate.ok({ [unowned self] in self.beg() }) else { return }
        hks()
        tr += 1
        if tr < 40 {
            DispatchQueue.main.asyncAfter(deadline: .now() + (tr < 10 ? 1.5 : 4)) { self.beg() }
        }
    }
}
