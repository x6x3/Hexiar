import UIKit
import ObjectiveC
import MachO
final class DCx {
    var sel = [String: [String]]()
    var prt = [String: [String: Any]]()
    func addP(_ p: Protocol) -> String {
        let n = NSStringFromProtocol(p)
        if prt[n] == nil {
            prt[n] = [:]
            prt[n] = hpin(p) as? [String: Any]
            for q in hpof(p) { _ = addP(q) }
        }
        return n
    }
    func addS(_ s: String, _ c: String) {
        var l = sel[s] ?? []
        if l.count < 40 { l.append(c); sel[s] = l }
    }
}
private func hpof(_ p: Protocol) -> [Protocol] {
    var n: UInt32 = 0
    guard let l = protocol_copyProtocolList(p, &n) else { return [] }
    defer { free(UnsafeMutableRawPointer(l)) }
    return (0..<Int(n)).map { l[$0] }
}
enum RtIn {
    static let aex: String = Bundle.main.executablePath ?? ""
    static let adr: String = Bundle.main.bundlePath
    static func isa(_ p: String) -> Bool {
        let n = Ut.norm(p)
        return n == Ut.norm(aex) || n.hasPrefix(Ut.norm(adr))
    }
    static func isy(_ p: String) -> Bool {
        if Ut.isMe(p) { return true }
        if isa(p) { return false }
        if hhmp(p) { return false }
        if p.contains("/RuntimeRoot/") { return true }
        for x in ["/System/", "/usr/lib/", "/usr/libexec/", "/Developer/", "/private/preboot/Cryptexes", "/Library/Apple/"] where p.hasPrefix(x) { return true }
        return false
    }
    static func fwv(_ path: String) -> [String: Any] {
        var d = [String: Any]()
        var u = URL(fileURLWithPath: path).deletingLastPathComponent()
        for _ in 0..<3 {
            if u.pathExtension == "framework" || u.pathExtension == "app" || u.pathExtension == "bundle" {
                if let b = Bundle(url: u) {
                    d["bundleId"] = b.bundleIdentifier ?? ""
                    d["version"] = (b.infoDictionary?["CFBundleShortVersionString"] as? String) ?? ""
                    d["build"] = (b.infoDictionary?["CFBundleVersion"] as? String) ?? ""
                }
                break
            }
            u = u.deletingLastPathComponent()
        }
        return d
    }
    static func imgs(deep: Bool = false) -> [[String: Any]] {
        var out = [[String: Any]]()
        for i in 0..<_dyld_image_count() {
            let name = _dyld_get_image_name(i).map { String(cString: $0) } ?? "?"
            var d: [String: Any] = [
                "index": Int(i),
                "path": name,
                "name": (name as NSString).lastPathComponent,
                "base": Ut.hex(UInt(bitPattern: _dyld_get_image_header(i))),
                "slide": Ut.hex(UInt(bitPattern: _dyld_get_image_vmaddr_slide(i))),
                "system": isy(name)
            ]
            if deep {
                for (k, v) in hiin(i) { d["\(k)"] = v }
                d["classCount"] = hicl(name).count
                if !isy(name) { for (k, v) in fwv(name) { d[k] = v } }
            }
            out.append(d)
        }
        return out
    }
    static func aInf() -> [String: Any] {
        let b = Bundle.main
        let info = b.infoDictionary ?? [:]
        var d: [String: Any] = [
            "bundleIdentifier": b.bundleIdentifier ?? "",
            "name": (info["CFBundleDisplayName"] as? String) ?? (info["CFBundleName"] as? String) ?? "",
            "version": (info["CFBundleShortVersionString"] as? String) ?? "",
            "build": (info["CFBundleVersion"] as? String) ?? "",
            "executablePath": b.executablePath ?? "",
            "bundlePath": b.bundlePath,
            "pid": Int(ProcessInfo.processInfo.processIdentifier),
            "processName": ProcessInfo.processInfo.processName,
            "residentMemoryBytes": NSNumber(value: Ut.mem()),
            "machine": hmac(),
            "cpus": ProcessInfo.processInfo.activeProcessorCount,
            "physicalMemory": NSNumber(value: ProcessInfo.processInfo.physicalMemory),
            "osVersion": ProcessInfo.processInfo.operatingSystemVersionString
        ]
        if let e = ProcessInfo.processInfo.environment["DYLD_INSERT_LIBRARIES"] { d["dyldInsert"] = e }
        Ut.onM {
            d["device"] = UIDevice.current.model
            d["deviceName"] = UIDevice.current.name
            d["systemName"] = UIDevice.current.systemName
            d["systemVersion"] = UIDevice.current.systemVersion
        }
        return d
    }
    static func loc(_ addr: UnsafeRawPointer?) -> (img: String, off: UInt)? {
        guard let addr = addr else { return nil }
        var info = Dl_info()
        guard dladdr(addr, &info) != 0, let base = info.dli_fbase, let fnm = info.dli_fname else { return nil }
        return (String(cString: fnm), UInt(bitPattern: addr) - UInt(bitPattern: base))
    }
    static func mths(of cls: AnyClass, img: String? = nil, cx: DCx? = nil, cn: String = "") -> [[String: Any]] {
        var list: UnsafeMutablePointer<Method?>?
        let cnt = hmth(cls, &list)
        guard let list = list, cnt > 0 else { return [] }
        defer { free(list) }
        var out = [[String: Any]]()
        for i in 0..<Int(cnt) {
            guard let m = list[i] else { continue }
            let imp = method_getImplementation(m)
            let ptr = unsafeBitCast(imp, to: UnsafeRawPointer.self)
            let nm = NSStringFromSelector(method_getName(m))
            var d: [String: Any] = [
                "name": nm,
                "types": method_getTypeEncoding(m).map { String(cString: $0) } ?? "",
                "argc": Int(method_getNumberOfArguments(m)) - 2,
                "imp": Ut.hex(UInt(bitPattern: ptr))
            ]
            let r = method_copyReturnType(m); d["ret"] = String(cString: r); free(r)
            if let l = loc(ptr) {
                d["offset"] = Ut.hex(l.off)
                if let img = img, l.img != img { d["origin"] = l.img; d["ext"] = true }
            }
            cx?.addS(nm, cn)
            out.append(d)
        }
        return out
    }
    static func chn(_ cls: AnyClass) -> [String] {
        var out = [String]()
        var c: AnyClass? = class_getSuperclass(cls)
        var n = 0
        while let k = c, n < 64 { out.append(NSStringFromClass(k)); c = class_getSuperclass(k); n += 1 }
        return out
    }
    static func prp(_ cls: AnyClass) -> [[String: Any]] {
        var pls: UnsafeMutablePointer<objc_property_t?>?
        let pc = hprp(cls, &pls)
        var out = [[String: Any]]()
        guard let pl = pls, pc > 0 else { return out }
        defer { free(pl) }
        for i in 0..<Int(pc) {
            guard let p = pl[i] else { continue }
            var d: [String: Any] = [
                "name": String(cString: property_getName(p)),
                "attributes": property_getAttributes(p).map { String(cString: $0) } ?? ""
            ]
            var n: UInt32 = 0
            if let al = property_copyAttributeList(p, &n) {
                var mods = [String]()
                for j in 0..<Int(n) {
                    let k = String(cString: al[j].name), v = String(cString: al[j].value)
                    switch k {
                    case "T": d["type"] = v
                    case "G": d["getter"] = v
                    case "S": d["setter"] = v
                    case "V": d["ivar"] = v
                    case "R": mods.append("readonly")
                    case "C": mods.append("copy")
                    case "&": mods.append("retain")
                    case "N": mods.append("nonatomic")
                    case "W": mods.append("weak")
                    case "D": mods.append("dynamic")
                    default: break
                    }
                }
                free(al)
                d["mods"] = mods
            }
            out.append(d)
        }
        return out
    }
    static func ivs(_ cls: AnyClass) -> [[String: Any]] {
        var ilst: UnsafeMutablePointer<Ivar?>?
        let ic = hivr(cls, &ilst)
        var out = [[String: Any]]()
        guard let il = ilst, ic > 0 else { return out }
        defer { free(il) }
        let tot = class_getInstanceSize(cls)
        for i in 0..<Int(ic) {
            guard let iv = il[i] else { continue }
            let off = ivar_getOffset(iv)
            let nxt = i + 1 < Int(ic) ? (il[i + 1].map { ivar_getOffset($0) } ?? tot) : tot
            out.append([
                "name": ivar_getName(iv).map { String(cString: $0) } ?? "",
                "type": ivar_getTypeEncoding(iv).map { String(cString: $0) } ?? "",
                "offset": off,
                "size": max(0, nxt - off)
            ])
        }
        return out
    }
    static func dCl(_ cls: AnyClass, _ cx: DCx? = nil) -> [String: Any] {
        var d: [String: Any] = [:]
        let name = NSStringFromClass(cls)
        d["name"] = name
        if let dm = Ut.dem(name) { d["demangled"] = dm }
        d["swift"] = hswc(cls)
        if let sup = class_getSuperclass(cls) { d["superclass"] = NSStringFromClass(sup) }
        d["chain"] = chn(cls)
        var img: String?
        if let i = class_getImageName(cls) { let nm = String(cString: i); img = nm; d["image"] = nm }
        let cptr = unsafeBitCast(cls, to: UnsafeRawPointer.self)
        d["address"] = Ut.hex(UInt(bitPattern: cptr))
        if let l = loc(cptr) { d["offset"] = Ut.hex(l.off) }
        d["instanceSize"] = class_getInstanceSize(cls)
        d["version"] = Int(class_getVersion(cls))
        let rtd = hcin(cls)
        d["rooted"] = rtd
        guard rtd else { return d }
        let ps = hprt(cls) as? [Protocol] ?? []
        d["protocols"] = ps.map { p in cx?.addP(p) ?? NSStringFromProtocol(p) }
        d["instanceMethods"] = mths(of: cls, img: img, cx: cx, cn: name)
        if let meta = object_getClass(cls) { d["classMethods"] = mths(of: meta, img: img, cx: cx, cn: "+" + name) }
        d["properties"] = prp(cls)
        d["ivars"] = ivs(cls)
        return d
    }
    static func scp() -> [(String, Bool)] {
        var out = [(String, Bool)]()
        let pfx = Cfg.sh.fPfx
        let all = Cfg.sh.sysC
        for i in 0..<_dyld_image_count() {
            guard let c = _dyld_get_image_name(i) else { continue }
            let p = String(cString: c)
            let sys = isy(p)
            if Ut.isMe(p) { continue }
            let hit = pfx.contains { p.localizedCaseInsensitiveContains($0) }
            if all || !sys || !pfx.isEmpty || hit { out.append((p, hit)) }
        }
        return out
    }
    static var diag = [String: Any]()
    static func dCls(_ cx: DCx) -> (clss: [[String: Any]], tot: Int) {
        let tot = Int(objc_getClassList(nil, 0))
        let pfx = Cfg.sh.fPfx
        let all = Cfg.sh.sysC
        var out = [[String: Any]]()
        var seen = Set<String>()
        func addC(_ cls: AnyClass) {
            let name = NSStringFromClass(cls)
            if seen.contains(name) || !hsfn(name) { return }
            seen.insert(name)
            autoreleasepool { out.append(dCl(cls, cx)) }
        }
        func add(_ name: String) {
            if seen.contains(name) || !hsfn(name) { return }
            guard let cls = objc_lookUpClass(name) else { return }
            addC(cls)
        }
        for (path, hit) in scp() {
            let sys = isy(path)
            if sys && !all && !hit { continue }
            var n: UInt32 = 0
            guard let l = objc_copyClassNamesForImage(path, &n) else { continue }
            for i in 0..<Int(n) {
                let name = String(cString: l[i])
                if !pfx.isEmpty && !hit && !pfx.contains(where: { name.hasPrefix($0) }) { continue }
                add(name)
            }
            free(UnsafeMutableRawPointer(mutating: l))
        }
        if out.isEmpty {
            var cn = Int32(tot)
            let buf = UnsafeMutablePointer<AnyClass?>.allocate(capacity: max(tot, 1))
            cn = objc_getClassList(AutoreleasingUnsafeMutablePointer(buf), cn)
            for i in 0..<Int(cn) {
                guard let c = buf[i], let im = class_getImageName(c) else { continue }
                let p = String(cString: im)
                if Ut.isMe(p) || (isy(p) && !all) { continue }
                let name = NSStringFromClass(c)
                if !pfx.isEmpty && !pfx.contains(where: { name.hasPrefix($0) || p.localizedCaseInsensitiveContains($0) }) { continue }
                add(name)
            }
            buf.deallocate()
        }
        diag["scopeImages"] = scp().count
        diag["fromScope"] = out.count
        if out.count < 50 {
            var cn = Int32(tot)
            let buf = UnsafeMutablePointer<AnyClass?>.allocate(capacity: max(tot, 1))
            cn = objc_getClassList(AutoreleasingUnsafeMutablePointer(buf), cn)
            var sn2 = 0, nim = 0, app = 0
            for i in 0..<Int(cn) {
                guard let c = buf[i] else { continue }
                sn2 += 1
                guard let im = class_getImageName(c) else { nim += 1; continue }
                let p = String(cString: im)
                if isa(p) || hhmp(p) { app += 1; addC(c) }
            }
            buf.deallocate()
            diag["listClasses"] = sn2; diag["noImage"] = nim; diag["appClasses"] = app; diag["afterList"] = out.count
        }
        out.sort { ($0["name"] as? String ?? "") < ($1["name"] as? String ?? "") }
        return (out, tot)
    }
    static func srf() -> [[String: Any]] {
        var out = [[String: Any]]()
        for i in 0..<_dyld_image_count() {
            guard let c = _dyld_get_image_name(i) else { continue }
            let p = String(cString: c)
            if isy(p) && !Cfg.sh.sysC { continue }
            let nms = hsel(i, 30_000) as? [String] ?? []
            if nms.isEmpty { continue }
            out.append(["image": p, "count": nms.count, "selectors": nms.sorted()])
        }
        return out
    }
    static func sDmp() -> [String: Any] {
        let cx = DCx()
        let (clss, tot) = dCls(cx)
        let s = Cfg.sh
        var xr = [[String: Any]]()
        for (k, v) in cx.sel.sorted(by: { $0.value.count > $1.value.count }).prefix(6000) where v.count > 1 {
            xr.append(["selector": k, "implementers": v.count, "classes": v])
        }
        let sc = Eng.sh.sec()
        let hm = sc["hermes"] as? [String: Any] ?? [:]
        let ims = imgs(deep: true)
        let fws = ims.filter { ($0["system"] as? Bool) == false && ($0["version"] != nil || (($0["path"] as? String) ?? "").contains(".framework/")) }
        var res: [String: Any] = [
            "meta": [
                "tool": "Hexiar",
                "type": "static",
                "timestamp": Ut.iso(Date()),
                "classFilter": s.cFil,
                "includeSystemClasses": s.sysC
            ] as [String: Any],
            "app": aInf(),
            "summary": [
                "totalClassesInProcess": tot, "classesDumped": clss.count,
                "images": ims.count, "protocols": cx.prt.count, "selectors": cx.sel.count,
                "classDiag": diag
            ],
            "images": ims,
            "frameworks": fws,
            "viewHierarchy": VwDm.tree(),
            "classes": clss,
            "protocols": cx.prt.values.sorted { ($0["name"] as? String ?? "") < ($1["name"] as? String ?? "") },
            "selectorXref": xr,
            "selrefs": srf()
        ]
        for (k, v) in sc { res[k] = v }
        for (k, v) in DpEx.all(hm) { res[k] = v }
        return res
    }
}
enum Rndr {
    static func rnd(_ dump: [String: Any], fmt: Fmt) -> String {
        switch fmt {
        case .json: return js(dump)
        case .text: return txt(dump)
        }
    }
    static func js(_ obj: Any) -> String {
        if var d = obj as? [String: Any], let en = d.removeValue(forKey: "engines"), !d.isEmpty, d.count < 200 {
            let a = jraw(en), b = jraw(d)
            if b.count < 40_000_000, a.hasPrefix("{"), b.hasPrefix("{\n") {
                return "{\n  \"engines\" : " + a.replacingOccurrences(of: "\n", with: "\n  ") + ",\n" + b.dropFirst(2)
            }
        }
        return jraw(obj)
    }
    private static func jraw(_ obj: Any) -> String {
        guard JSONSerialization.isValidJSONObject(obj),
              let data = try? JSONSerialization.data(withJSONObject: obj, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]),
              let s = String(data: data, encoding: .utf8) else { return "\(obj)" }
        return s
    }
    private static let ord = ["engines", "meta", "app", "summary", "frameworks", "images", "security", "viewHierarchy", "initialViewHierarchy", "categories", "timeline", "events", "network", "hermes", "classes", "protocols", "selectorXref", "selrefs", "il2cpp", "jsc", "flutter", "xamarin", "webview", "cpp", "virtual", "swiftMetadata", "bundles", "entitlements", "userDefaults", "urlCache", "cookies", "memory", "codeSigning", "endState", "endViewHierarchy"]
    static func txt(_ dump: [String: Any]) -> String {
        var s = ""
        let keys = dump.keys.sorted { (ord.firstIndex(of: $0) ?? 99, $0) < (ord.firstIndex(of: $1) ?? 99, $1) }
        for key in keys {
            guard let v = dump[key] else { continue }
            s += "\n==================== \(key.uppercased()) ====================\n"
            if key == "classes", let arr = v as? [[String: Any]] {
                for c in arr { s += cTxt(c) + "\n" }
            } else if key == "events", let arr = v as? [[String: Any]] {
                for e in arr {
                    let t = (e["t"] as? Double) ?? 0
                    let type = e["type"] as? String ?? "?"
                    let dtl = e["detail"] ?? [:]
                    s += String(format: "[+%9.3fs] %-14@ ", t, type as NSString) + one(dtl) + "\n"
                }
            } else if key == "endSnapshot", let d = v as? [String: Any] {
                s += txt(d)
            } else {
                gen(v, 0, &s)
            }
        }
        return s
    }
    private static func one(_ v: Any) -> String {
        guard JSONSerialization.isValidJSONObject(v),
              let d = try? JSONSerialization.data(withJSONObject: v, options: [.sortedKeys, .withoutEscapingSlashes]),
              let s = String(data: d, encoding: .utf8) else { return "\(v)" }
        return s
    }
    private static func gen(_ v: Any, _ ind: Int, _ s: inout String) {
        let pad = String(repeating: " ", count: ind)
        if let d = v as? [String: Any] {
            for k in d.keys.sorted() {
                guard let val = d[k] else { continue }
                if val is [String: Any] || val is [Any] {
                    s += "\(pad)\(k):\n"
                    gen(val, ind + 2, &s)
                } else {
                    s += "\(pad)\(k): \(val)\n"
                }
            }
        } else if let a = v as? [Any] {
            for e in a {
                if e is [String: Any] || e is [Any] {
                    s += "\(pad)-\n"
                    gen(e, ind + 2, &s)
                } else {
                    s += "\(pad)- \(e)\n"
                }
            }
        } else {
            s += "\(pad)\(v)\n"
        }
    }
    static func cTxt(_ c: [String: Any]) -> String {
        var s = "@interface \(c["name"] ?? "?")"
        if let sup = c["superclass"] as? String { s += " : \(sup)" }
        if let p = c["protocols"] as? [String], !p.isEmpty { s += " <\(p.joined(separator: ", "))>" }
        s += "\n[image] \(c["image"] ?? "?")  addr: \(c["address"] ?? "?")  offset: \(c["offset"] ?? "?")  size: \(c["instanceSize"] ?? 0)\n"
        if let iv = c["ivars"] as? [[String: Any]], !iv.isEmpty {
            s += "{\n"
            for i in iv { s += "    \(i["type"] ?? "?") \(i["name"] ?? "?"); +\(i["offset"] ?? 0)\n" }
            s += "}\n"
        }
        for p in (c["properties"] as? [[String: Any]]) ?? [] { s += "@property \(p["name"] ?? "?"); \(p["attributes"] ?? "")\n" }
        for m in (c["classMethods"] as? [[String: Any]]) ?? [] { s += "+ \(m["name"] ?? "?"); \(m["types"] ?? "") imp=\(m["imp"] ?? "") off=\(m["offset"] ?? "-")\n" }
        for m in (c["instanceMethods"] as? [[String: Any]]) ?? [] { s += "- \(m["name"] ?? "?"); \(m["types"] ?? "") imp=\(m["imp"] ?? "") off=\(m["offset"] ?? "-")\n" }
        return s + "@end\n"
    }
}
