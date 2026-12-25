import UIKit
import SQLite3
import Security
import MachO
enum DpEx {
    static func jsn(_ v: Any?) -> Any {
        switch v {
        case nil: return NSNull()
        case let s as String: return s.count > 4096 ? String(s.prefix(4096)) + "...[\(s.count)]" : s
        case let d as Date: return Ut.iso(d)
        case let d as Data: return "<data \(d.count)> " + d.prefix(192).base64EncodedString()
        case let u as URL: return u.absoluteString
        case let n as NSNumber:
            let x = n.doubleValue
            return x.isNaN || x.isInfinite ? "\(x)" : n
        case let a as [Any]: return a.map { jsn($0) }
        case let d as [String: Any]: return d.mapValues { jsn($0) }
        case let d as NSDictionary:
            var o = [String: Any]()
            for (k, x) in d { o["\(k)"] = jsn(x) }
            return o
        case let a as NSArray: return a.map { jsn($0) }
        default: return "\(v!)"
        }
    }
    static func mix() -> UInt32? {
        let ex = RtIns.aex
        for i in 0..<_dyld_image_count() {
            if let c = _dyld_get_image_name(i), String(cString: c) == ex { return i }
        }
        return nil
    }
    static func aix() -> [(UInt32, String)] {
        var o = [(UInt32, String)]()
        for i in 0..<_dyld_image_count() {
            guard let c = _dyld_get_image_name(i) else { continue }
            let p = String(cString: c)
            if Ut.isMe(p) || RtIns.isy(p) { continue }
            if RtIns.isa(p) { o.append((i, p)) }
        }
        return o
    }
    static func swm() -> [[String: Any]] {
        var out = [[String: Any]]()
        for (i, p) in aix() {
            guard let d = hswf(i, 8000) as? [String: Any] else { continue }
            let t = d["types"] as? [[String: Any]] ?? []
            let pr = d["protocols"] as? [String] ?? []
            let cf = d["conformances"] as? [[String: Any]] ?? []
            if t.isEmpty && pr.isEmpty && cf.isEmpty { continue }
            out.append(["image": p, "typeCount": t.count, "protocolCount": pr.count, "conformanceCount": cf.count,
                        "types": t, "protocols": pr, "conformances": cf])
        }
        return out
    }
    static func bnd() -> [[String: Any]] {
        var seen = Set<String>(), out = [[String: Any]]()
        let all = Bundle.allBundles + Bundle.allFrameworks
        for b in all {
            let p = b.bundlePath
            if seen.contains(p) || out.count > 400 { continue }
            seen.insert(p)
            if RtIns.isy(p) && !Cfg.sh.sysC { continue }
            var d: [String: Any] = ["path": p, "id": b.bundleIdentifier ?? "", "loaded": b.isLoaded,
                                    "executable": b.executablePath ?? ""]
            if let i = b.infoDictionary { d["info"] = jsn(i) }
            out.append(d)
        }
        if let en = FileManager.default.enumerator(atPath: RtIns.adr) {
            while let f = en.nextObject() as? String {
                if en.level > 4 { en.skipDescendants(); continue }
                let e = (f as NSString).pathExtension
                if ["framework", "bundle", "appex", "xpc"].contains(e) {
                    let p = RtIns.adr + "/" + f
                    en.skipDescendants()
                    if seen.contains(p) || out.count > 400 { continue }
                    seen.insert(p)
                    guard let b = Bundle(path: p) else { continue }
                    var d: [String: Any] = ["path": p, "id": b.bundleIdentifier ?? "", "loaded": b.isLoaded,
                                            "executable": b.executablePath ?? ""]
                    if let i = b.infoDictionary { d["info"] = jsn(i) }
                    out.append(d)
                }
            }
        }
        return out
    }
    static let csn: [(UInt32, String)] = [
        (0x1, "VALID"), (0x2, "ADHOC"), (0x4, "GET_TASK_ALLOW"), (0x8, "INSTALLER"), (0x10, "FORCED_LV"),
        (0x100, "HARD"), (0x200, "KILL"), (0x400, "CHECK_EXPIRATION"), (0x800, "RESTRICT"), (0x1000, "ENFORCEMENT"),
        (0x2000, "REQUIRE_LV"), (0x4000, "ENTITLEMENTS_VALIDATED"), (0x10000, "RUNTIME"), (0x2000000, "DEV_CODE"),
        (0x4000000, "PLATFORM_BINARY"), (0x10000000, "DEBUGGED"), (0x20000000, "SIGNED")
    ]
    static func pls(_ s: String) -> Any? {
        guard let d = s.data(using: .utf8) else { return nil }
        return try? PropertyListSerialization.propertyList(from: d, options: [], format: nil)
    }
    static func ents() -> [String: Any] {
        var o = [String: Any]()
        if let p = Bundle.main.path(forResource: "embedded", ofType: "mobileprovision"),
           let d = try? Data(contentsOf: URL(fileURLWithPath: p)),
           let a = d.range(of: Data("<?xml".utf8)), let b = d.range(of: Data("</plist>".utf8)), a.lowerBound < b.upperBound,
           let pl = try? PropertyListSerialization.propertyList(from: d.subdata(in: a.lowerBound..<b.upperBound), options: [], format: nil) as? [String: Any] {
            var m = [String: Any]()
            for k in ["Name", "TeamName", "TeamIdentifier", "AppIDName", "ApplicationIdentifierPrefix", "CreationDate", "ExpirationDate", "ProvisionsAllDevices", "Platform", "Version", "UUID", "IsXcodeManaged", "Entitlements"] {
                if let v = pl[k] { m[k] = jsn(v) }
            }
            if let dv = pl["ProvisionedDevices"] as? [String] { m["provisionedDeviceCount"] = dv.count }
            if let cs = pl["DeveloperCertificates"] as? [Data] {
                m["certificates"] = cs.map { d -> String in
                    SecCertificateCreateWithData(nil, d as CFData).flatMap { SecCertificateCopySubjectSummary($0) as String? } ?? "?"
                }
            }
            o["provision"] = m
        } else { o["provision"] = NSNull() }
        if let i = mix() {
            let x = himx(i) as? [String: Any] ?? [:]
            var s = [String: Any]()
            for k in ["identifier", "teamId", "cdFlags", "adhoc", "runtime", "hasSignature", "encrypted", "derEntitlementsSize"] { if let v = x[k] { s[k] = v } }
            if let e = x["entitlementsXml"] as? String { s["entitlements"] = jsn(pls(e)); s["entitlementsXml"] = e }
            o["signature"] = s
        }
        let f = hcsf()
        o["csFlags"] = ["raw": Ut.hex(UInt(f)), "names": csn.filter { f & $0.0 != 0 }.map { $0.1 }]
        return o
    }
    static func grp() -> [String] {
        let e = ents()
        let s = (e["signature"] as? [String: Any])?["entitlements"] as? [String: Any]
        let p = (e["provision"] as? [String: Any])?["Entitlements"] as? [String: Any]
        return (s?["com.apple.security.application-groups"] as? [String]) ?? (p?["com.apple.security.application-groups"] as? [String]) ?? []
    }
    static func dfs() -> [String: Any] {
        let ud = UserDefaults.standard
        func cln(_ d: [String: Any]?) -> Any { jsn(d?.filter { !$0.key.hasPrefix("Hexiar.") }) }
        var o = [String: Any]()
        o["merged"] = cln(ud.dictionaryRepresentation())
        var doms = [String: Any]()
        let pdn = NSSelectorFromString("persistentDomainNames")
        for n in ((ud.responds(to: pdn) ? ud.perform(pdn)?.takeUnretainedValue() as? [String] : nil) ?? []).sorted().prefix(80) { doms[n] = cln(ud.persistentDomain(forName: n)) }
        if let id = Bundle.main.bundleIdentifier { doms[id] = cln(ud.persistentDomain(forName: id)) }
        o["domains"] = doms
        o["volatileDomains"] = ud.volatileDomainNames
        var g = [String: Any]()
        for n in grp() { if let u = UserDefaults(suiteName: n) { g[n] = cln(u.dictionaryRepresentation()) } }
        o["appGroups"] = g
        var fle = [[String: Any]]()
        let pr = NSHomeDirectory() + "/Library/Preferences"
        for f in ((try? FileManager.default.contentsOfDirectory(atPath: pr)) ?? []).sorted() where f.hasSuffix(".plist") {
            let p = pr + "/" + f
            let sz = ((try? FileManager.default.attributesOfItem(atPath: p))?[.size] as? NSNumber)?.intValue ?? 0
            var e: [String: Any] = ["file": f, "size": sz]
            if sz < 262144, let d = NSDictionary(contentsOfFile: p) as? [String: Any] { e["content"] = cln(d) }
            fle.append(e)
        }
        o["files"] = fle
        return o
    }
    static func hdrs(_ v: Any) -> [String: Any]? {
        if let d = v as? [String: Any] {
            if d.keys.contains(where: { $0.lowercased() == "content-type" }) { return d }
            for x in d.values { if let r = hdrs(x) { return r } }
        } else if let a = v as? [Any] {
            for x in a { if let r = hdrs(x) { return r } }
        }
        return nil
    }
    static func ucc() -> [String: Any] {
        let c = URLCache.shared
        var o: [String: Any] = ["memoryCapacity": c.memoryCapacity, "diskCapacity": c.diskCapacity,
                                "memoryUsage": c.currentMemoryUsage, "diskUsage": c.currentDiskUsage]
        let fm = FileManager.default
        let root = NSHomeDirectory() + "/Library/Caches"
        var dbs = [String]()
        for f in ((try? fm.contentsOfDirectory(atPath: root)) ?? []) {
            let p = root + "/" + f + "/Cache.db"
            if fm.fileExists(atPath: p) { dbs.append(p) }
        }
        if fm.fileExists(atPath: root + "/Cache.db") { dbs.append(root + "/Cache.db") }
        var res = [[String: Any]]()
        for src in dbs {
            let tmp = NSTemporaryDirectory() + "hx_" + UUID().uuidString
            try? fm.createDirectory(atPath: tmp, withIntermediateDirectories: true)
            defer { try? fm.removeItem(atPath: tmp) }
            for s in ["", "-wal", "-shm"] { try? fm.copyItem(atPath: src + s, toPath: tmp + "/Cache.db" + s) }
            var db: OpaquePointer?
            guard sqlite3_open_v2(tmp + "/Cache.db", &db, SQLITE_OPEN_READWRITE, nil) == SQLITE_OK else { sqlite3_close(db); continue }
            defer { sqlite3_close(db) }
            let q = "SELECT r.entry_ID, r.request_key, r.time_stamp, r.storage_policy, length(d.receiver_data), d.isDataOnFS, substr(d.receiver_data,1,2048), b.response_object FROM cfurl_cache_response r LEFT JOIN cfurl_cache_receiver_data d ON d.entry_ID=r.entry_ID LEFT JOIN cfurl_cache_blob_data b ON b.entry_ID=r.entry_ID ORDER BY r.time_stamp DESC LIMIT 400"
            var st: OpaquePointer?
            guard sqlite3_prepare_v2(db, q, -1, &st, nil) == SQLITE_OK else { sqlite3_finalize(st); continue }
            var rows = [[String: Any]]()
            while sqlite3_step(st) == SQLITE_ROW {
                var e: [String: Any] = ["id": Int(sqlite3_column_int64(st, 0))]
                if let u = sqlite3_column_text(st, 1) { e["url"] = String(cString: u) }
                if let t = sqlite3_column_text(st, 2) { e["time"] = String(cString: t) }
                e["policy"] = Int(sqlite3_column_int(st, 3))
                e["size"] = Int(sqlite3_column_int64(st, 4))
                let fsd = sqlite3_column_int(st, 5) != 0
                var body: Data?
                if let b = sqlite3_column_blob(st, 6) { body = Data(bytes: b, count: Int(sqlite3_column_bytes(st, 6))) }
                if fsd, let n = body.flatMap({ String(data: $0, encoding: .utf8) }) {
                    let p = (src as NSString).deletingLastPathComponent + "/fsCachedData/" + n
                    if let h = FileHandle(forReadingAtPath: p) { body = h.readData(ofLength: 2048); try? h.close() }
                    e["onDisk"] = n
                }
                if let b = Ut.bstr(body, lim: 2048) { e["preview"] = b }
                if let r = sqlite3_column_blob(st, 7) {
                    let rd = Data(bytes: r, count: Int(sqlite3_column_bytes(st, 7)))
                    if let pl = try? PropertyListSerialization.propertyList(from: rd, options: [], format: nil), let h = hdrs(jsn(pl)) { e["headers"] = h }
                }
                rows.append(e)
            }
            sqlite3_finalize(st)
            res.append(["db": src, "entries": rows])
        }
        o["databases"] = res
        return o
    }
    static func cks() -> [[String: Any]] {
        let cs = HTTPCookieStorage.shared.cookies ?? []
        return cs.sorted { ($0.domain, $0.name) < ($1.domain, $1.name) }.prefix(2000).map { c in
            var d: [String: Any] = ["name": c.name, "value": String(c.value.prefix(1024)), "domain": c.domain, "path": c.path,
                                    "secure": c.isSecure, "httpOnly": c.isHTTPOnly, "session": c.isSessionOnly]
            if let e = c.expiresDate { d["expires"] = Ut.iso(e) }
            if let s = c.sameSitePolicy { d["sameSite"] = s.rawValue }
            return d
        }
    }
    static func mmy() -> [String: Any] {
        var o = [String: Any]()
        o["vm"] = hvmr(800)
        o["malloc"] = hmal()
        o["sharedCache"] = hcch()
        if let i = mix() { o["mainSlide"] = Ut.hex(UInt(bitPattern: _dyld_get_image_vmaddr_slide(i))); o["mainBase"] = Ut.hex(UInt(bitPattern: _dyld_get_image_header(i))) }
        return o
    }
    static func sgn() -> [String: Any] {
        var app = [[String: Any]](), frn = [[String: Any]]()
        var sys = 0, cache = 0, ofc = [String](), uns = [String]()
        for i in 0..<_dyld_image_count() {
            guard let c = _dyld_get_image_name(i) else { continue }
            let p = String(cString: c)
            if Ut.isMe(p) { continue }
            let sy = RtIns.isy(p)
            let inC = hinc(i)
            if sy {
                sys += 1
                if inC { cache += 1 } else if ofc.count < 60 { ofc.append(p) }
                continue
            }
            var d = himx(i) as? [String: Any] ?? [:]
            d.removeValue(forKey: "entitlementsXml")
            let segs = d["segments"] as? [[String: Any]] ?? []
            d["segments"] = segs.map { "\($0["name"] ?? "") \($0["prot"] ?? "") \($0["addr"] ?? "") +\($0["size"] ?? 0)" }
            d["path"] = p
            d["name"] = (p as NSString).lastPathComponent
            d["base"] = Ut.hex(UInt(bitPattern: _dyld_get_image_header(i)))
            d["slide"] = Ut.hex(UInt(bitPattern: _dyld_get_image_vmaddr_slide(i)))
            d["inSharedCache"] = inC
            let own = RtIns.isa(p)
            d["inApp"] = own
            if (d["hasSignature"] as? Bool) != true { uns.append(p) }
            if own { app.append(d) } else { frn.append(d) }
        }
        return ["app": app, "foreign": frn, "systemImages": sys, "inSharedCache": cache, "systemOutsideCache": ofc, "unsigned": uns]
    }
    static let imp: [String: [String]] = [
        "imageEnumeration": ["_dyld_image_count", "_dyld_get_image_name", "_dyld_get_image_header", "_dyld_get_image_vmaddr_slide", "_dyld_register_func_for_add_image", "_dladdr"],
        "debuggerDetection": ["_sysctl", "_sysctlbyname", "_ptrace", "_getppid", "_isatty", "_csops", "_task_get_exception_ports", "_task_set_exception_ports", "_syscall", "_sigaction", "_signal"],
        "fileProbing": ["_stat", "_lstat", "_stat64", "_lstat64", "_access", "_faccessat", "_fopen", "_open", "_readlink", "_opendir", "_statfs", "_fstatat", "_realpath", "_fork", "_system", "_popen", "_posix_spawn"],
        "certPinning": ["_SecTrustEvaluate", "_SecTrustEvaluateWithError", "_SecTrustSetAnchorCertificates", "_SecTrustSetAnchorCertificatesOnly", "_SecTrustSetPolicies", "_SecTrustCopyCertificateChain", "_SecTrustGetCertificateAtIndex", "_SecTrustCopyPublicKey", "_SecCertificateCopyData", "_SecKeyCopyExternalRepresentation"],
        "integrity": ["_CC_SHA1", "_CC_SHA256", "_CC_SHA512", "_CC_MD5", "_CCCrypt", "_SecStaticCodeCreateWithPath", "_SecCodeCopySigningInformation", "_csops"],
        "memoryProbing": ["_mach_vm_region", "_vm_region_64", "_mach_vm_protect", "_vm_protect", "_mprotect", "_mach_vm_remap", "_vm_read_overwrite", "_mach_vm_read_overwrite"],
        "hookInspection": ["_class_getMethodImplementation", "_method_getImplementation", "_class_getInstanceMethod", "_method_getTypeEncoding", "_class_copyMethodList", "_objc_copyClassNamesForImage", "_dlsym"],
        "selfTermination": ["_exit", "__exit", "_abort", "_kill", "_raise", "_pthread_kill"],
        "environment": ["_getenv", "_environ", "__NSGetEnviron"]
    ]
    static let ndl: [String: [String]] = [
        "jailbreakPaths": ["/Applications/Cydia.app", "/Applications/Sileo.app", "/Applications/Zebra.app", "/Library/MobileSubstrate", "/bin/bash", "/usr/sbin/sshd", "/usr/bin/sshd", "/etc/apt", "/private/var/lib/apt", "/var/lib/cydia", "/var/jb", "/var/binpack", "/private/var/stash", "/usr/libexec/sftp-server", "/Library/TweakInject", "/usr/lib/TweakInject", "/usr/lib/substitute", "/usr/lib/libhooker", "/.bootstrapped", "/.installed_unc0ver", "/var/checkra1n.dmg", "/etc/ssh/sshd_config", "cydia://", "sileo://", "zbra://", "/usr/sbin/frida-server"],
        "injectionTools": ["FridaGadget", "frida", "cycript", "MobileSubstrate", "CydiaSubstrate", "libhooker", "ellekit", "SSLKillSwitch", "TrollStore", "LiveContainer", "DYLD_INSERT_LIBRARIES", "palera1n", "dopamine", "checkra1n", "unc0ver", "Shadow", "FlyJB", "xCon"],
        "securityLibs": ["JailMonkey", "IOSSecuritySuite", "RNDeviceInfo", "jailbroken", "isJailbroken", "isDeviceJailbroken"],
        "pinning": ["pinnedCertificates", "SSLPinning", "sha256/", "TrustKit", "TSKPinning", "AFSecurityPolicy", "ServerTrustManager", "PinnedCertificatesTrustEvaluator", "NSPinnedDomains", "publicKeyHash", "SPKI"],
        "integrity": ["embedded.mobileprovision", "_CodeSignature", "CodeResources", "SC_Info", "cryptid", "checksum", "tamper", "DeviceCheck", "DCAppAttestService", "attestKey", "SafetyNet", "PlayIntegrity"],
        "debugger": ["PT_DENY_ATTACH", "P_TRACED", "isDebuggerAttached", "lldb", "debugserver"]
    ]
    static let jsk = ["jailmonkey", "isjailbroken", "jailbreak", "cydia", "frida", "substrate", "isdebugger", "emulator", "isrooted", "tamper", "integrity", "attest", "anticheat", "anti-cheat", "cheater", "cheat", "hacker", "sslpinning", "ssl pinning", "pinning", "sha256/", "devicecheck", "suspicious", "banned", "isbanned", "autoban", "sentry", "datadog", "bugsnag", "crashlytics", "firebase", "appsflyer", "amplitude", "mixpanel", "kochava", "getuniqueid", "getdeviceid"]
    static func scy(_ hm: [String: Any]) -> [String: Any] {
        let imgs = aix()
        var o = [String: Any]()
        var imps = [String: [String: [String]]]()
        for (i, p) in imgs {
            let set = Set((himp(i, 40000) as? [String]) ?? [])
            let n = (p as NSString).lastPathComponent
            for (c, l) in imp {
                let hit = l.filter { set.contains($0) }
                if !hit.isEmpty { imps[c, default: [:]][n] = hit }
            }
        }
        o["imports"] = imps
        var ev = [String: [[String: Any]]]()
        for (i, p) in imgs {
            let n = (p as NSString).lastPathComponent
            let all = ndl.values.flatMap { $0 }
            guard let r = hscn(i, all) as? [String: [String: Any]] else { continue }
            for (c, l) in ndl {
                for k in l { if let v = r[k] { ev[c, default: []].append(["needle": k, "image": n, "count": v["count"] ?? 0, "samples": v["samples"] ?? []]) } }
            }
        }
        o["strings"] = ev
        var cls = [[String: Any]]()
        let ck = ["jailmonkey", "jailbreak", "trustkit", "tsk", "afsecuritypolicy", "pinning", "frida", "integrity", "attest", "tamper", "debugdetect", "antidebug", "securitysuite", "devicecheck", "sslkill"]
        for n in (hcnm() as? Set<String> ?? []).sorted() {
            let l = n.lowercased()
            guard ck.contains(where: { l.contains($0) }), let c = objc_lookUpClass(n), let im = class_getImageName(c) else { continue }
            let p = String(cString: im)
            if RtIns.isy(p) || Ut.isMe(p) { continue }
            cls.append(["class": n, "image": (p as NSString).lastPathComponent])
            if cls.count > 100 { break }
        }
        o["classes"] = cls
        var pin = [String: Any]()
        if let a = Bundle.main.infoDictionary?["NSAppTransportSecurity"] as? [String: Any] {
            pin["ats"] = jsn(a)
            if let d = a["NSPinnedDomains"] { pin["pinnedDomains"] = jsn(d) }
        }
        var crt = [String]()
        if let en = FileManager.default.enumerator(atPath: RtIns.adr) {
            while let f = en.nextObject() as? String {
                if en.level > 5 { en.skipDescendants(); continue }
                if ["cer", "der", "crt", "pem", "p12", "pfx"].contains((f as NSString).pathExtension.lowercased()) { crt.append(f) }
            }
        }
        pin["bundledCertificates"] = crt
        o["pinningConfig"] = pin
        var js = [String: [String]]()
        var seen = Set<String>()
        for b in hm["bytecode"] as? [[String: Any]] ?? [] {
            guard let h = b["sourceHash"] as? String, !seen.contains(h) else { continue }
            seen.insert(h)
            let ss = ((b["strings"] as? [String]) ?? []) + ((b["urls"] as? [String]) ?? [])
            for s in ss where s.count < 200 {
                let l = s.lowercased()
                for k in jsk where l.contains(k) {
                    if js[k, default: []].count < 25, !js[k]!.contains(s) { js[k]!.append(s) }
                }
            }
        }
        o["hermesStrings"] = js
        let dbg = htrc()
        var inj = [String]()
        for (k, v) in ProcessInfo.processInfo.environment where k.hasPrefix("DYLD_") || k.hasPrefix("_MSSafeMode") || k == "SIMULATOR_DEVICE_NAME" { inj.append("\(k)=\(v)") }
        let f = hcsf()
        o["runtime"] = ["debuggerAttached": dbg, "csDebugged": f & 0x10000000 != 0, "getTaskAllow": f & 0x4 != 0,
                        "env": inj, "foreignImages": (sgn()["foreign"] as? [[String: Any]] ?? []).compactMap { $0["path"] as? String }]
        let jb = (ev["jailbreakPaths"] ?? []).count
        let inH = imps["imageEnumeration"] ?? [:]
        let pni = imps["certPinning"] ?? [:]
        let pns = (ev["pinning"] ?? []).count + cls.filter { ($0["class"] as? String ?? "").lowercased().contains("pin") || ($0["class"] as? String ?? "").lowercased().contains("trustkit") }.count
        let dbi = imps["debuggerDetection"] ?? [:]
        let itg = (imps["integrity"] ?? [:]).count
        func lvl(_ pts: Int) -> String { pts >= 3 ? "high" : (pts >= 1 ? "low" : "none") }
        o["methods"] = [
            ["id": "imageListInspection", "question": "checks _dyld_image_count/names", "detected": !inH.isEmpty,
             "evidence": inH.map { "\($0.key): \($0.value.joined(separator: ","))" }],
            ["id": "debuggerDetection", "question": "sysctl/ptrace debugging detection", "detected": !dbi.isEmpty,
             "evidence": dbi.map { "\($0.key): \($0.value.joined(separator: ","))" }],
            ["id": "jailbreakPathChecks", "question": "jailbreak file path checks", "detected": jb > 0,
             "confidence": lvl(jb + ((imps["fileProbing"] ?? [:]).isEmpty ? 0 : 1)),
             "evidence": (ev["jailbreakPaths"] ?? []).prefix(30).map { "\($0["needle"] ?? "") x\($0["count"] ?? 0) in \($0["image"] ?? "")" }],
            ["id": "injectionToolChecks", "question": "looks for frida/substrate/etc", "detected": !(ev["injectionTools"] ?? []).isEmpty,
             "evidence": (ev["injectionTools"] ?? []).prefix(30).map { "\($0["needle"] ?? "") in \($0["image"] ?? "")" }],
            ["id": "binaryIntegrity", "question": "validates own binary/signature", "detected": itg > 0 || !(ev["integrity"] ?? []).isEmpty,
             "evidence": (imps["integrity"] ?? [:]).map { "\($0.key): \($0.value.joined(separator: ","))" } + (ev["integrity"] ?? []).prefix(15).map { "str \($0["needle"] ?? "")" }],
            ["id": "certificatePinning", "question": "uses certificate pinning", "detected": pns > 0 || !crt.isEmpty || pin["pinnedDomains"] != nil,
             "confidence": lvl(pns + (crt.isEmpty ? 0 : 1) + (pni.isEmpty ? 0 : 1)),
             "evidence": pni.map { "\($0.key): \($0.value.joined(separator: ","))" } + crt.prefix(10).map { "cert \($0)" } + (ev["pinning"] ?? []).prefix(10).map { "str \($0["needle"] ?? "")" }],
            ["id": "memoryAndHookProbing", "question": "inspects memory protections or method impls", "detected": !(imps["memoryProbing"] ?? [:]).isEmpty,
             "evidence": (imps["memoryProbing"] ?? [:]).map { "\($0.key): \($0.value.joined(separator: ","))" }],
            ["id": "selfTermination", "question": "can kill itself on detection", "detected": !(imps["selfTermination"] ?? [:]).isEmpty,
             "evidence": (imps["selfTermination"] ?? [:]).map { "\($0.key): \($0.value.joined(separator: ","))" }],
            ["id": "jsLevelChecks", "question": "JS bundle references detection libs", "detected": !js.filter { ["jailmonkey", "isjailbroken", "jailbreak", "cydia", "frida", "substrate", "isdebugger", "emulator", "isrooted", "tamper", "attest", "anticheat", "anti-cheat", "cheater", "devicecheck"].contains($0.key) }.isEmpty,
             "evidence": js.filter { ["jailmonkey", "isjailbroken", "jailbreak", "cydia", "frida", "substrate", "tamper", "attest", "anticheat", "anti-cheat", "cheater"].contains($0.key) }.map { "\($0.key): \($0.value.prefix(3).joined(separator: " | "))" }]
        ] as [[String: Any]]
        return o
    }
    static func all(_ hm: [String: Any]) -> [String: Any] {
        [
            "swiftMetadata": autoreleasepool { swm() },
            "bundles": autoreleasepool { bnd() },
            "entitlements": autoreleasepool { ents() },
            "userDefaults": autoreleasepool { dfs() },
            "urlCache": autoreleasepool { ucc() },
            "cookies": autoreleasepool { cks() },
            "memory": autoreleasepool { mmy() },
            "codeSigning": autoreleasepool { sgn() },
            "il2cpp": autoreleasepool { IlIns.dmp() },
            "security": autoreleasepool { scy(hm) }
        ]
    }
}
