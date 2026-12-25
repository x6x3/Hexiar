import Foundation
import ObjectiveC
import MachO
enum HmIn {
    static let mag: [UInt8] = [0xC6, 0x1F, 0xBC, 0x03, 0xC1, 0x03, 0x19, 0x1F]
    static let keys = ["makeHermesRuntime", "HermesRuntime", "evaluateJavaScript", "evaluatePreparedJavaScript",
                       "prepareJavaScript", "HermesExecutor", "BCProvider", "BytecodeProvider", "HBC", "createBCProvider",
                       "debugger", "Debugger", "Inspector", "hermesBuiltin", "HermesInternal", "isHermesBytecode",
                       "getBytecodeVersion", "sampling", "Sampling", "Snapshot", "HostFunction", "HostObject"]
    static func imgs() -> [(Int, String)] {
        var o = [(Int, String)]()
        for i in 0..<_dyld_image_count() {
            guard let c = _dyld_get_image_name(i) else { continue }
            if hhmp(c) { o.append((Int(i), String(cString: c))) }
        }
        return o
    }
    static func det() -> [String] {
        var o = [String]()
        for (_, p) in imgs() { o.append("image:" + (p as NSString).lastPathComponent) }
        for n in ["RCTHermesInstance", "RCTHermes", "HermesExecutorFactory"] where objc_lookUpClass(n) != nil { o.append("class:" + n) }
        let fm = FileManager.default
        for f in (try? fm.contentsOfDirectory(atPath: RtIn.adr)) ?? [] {
            let e = (f as NSString).pathExtension.lowercased()
            guard ["jsbundle", "hbc", "bundle", "js", "bin", ""].contains(e) else { continue }
            let p = RtIn.adr + "/" + f
            guard let a = try? fm.attributesOfItem(atPath: p), (a[.type] as? FileAttributeType) == .typeRegular,
                  ((a[.size] as? NSNumber)?.intValue ?? 0) > 4096, let h = FileHandle(forReadingAtPath: p) else { continue }
            let b = h.readData(ofLength: 8)
            try? h.close()
            if [UInt8](b) == mag { o.append("bundle:" + f) }
        }
        return o
    }
    static func u32(_ d: UnsafeRawBufferPointer, _ o: Int) -> UInt32 {
        guard o >= 0, o + 4 <= d.count else { return 0 }
        return d.loadUnaligned(fromByteOffset: o, as: UInt32.self)
    }
    static func cnd() -> [String] {
        var rts = [Bundle.main.bundlePath]
        let fm = FileManager.default
        for dir in [FileManager.SearchPathDirectory.documentDirectory, .libraryDirectory, .applicationSupportDirectory, .cachesDirectory] {
            if let u = fm.urls(for: dir, in: .userDomainMask).first?.path { rts.append(u) }
        }
        var out = [String](), seen = Set<String>(), n = 0
        for r in rts {
            guard let en = fm.enumerator(atPath: r) else { continue }
            while let f = en.nextObject() as? String {
                n += 1
                if n > 20000 { break }
                if en.level > 6 { en.skipDescendants(); continue }
                let full = r + "/" + f
                if seen.contains(full) { continue }
                seen.insert(full)
                let ext = (f as NSString).pathExtension.lowercased()
                if !["jsbundle", "hbc", "bundle", "js", "bin", ""].contains(ext) { continue }
                guard let a = try? fm.attributesOfItem(atPath: full), (a[.type] as? FileAttributeType) == .typeRegular,
                      ((a[.size] as? NSNumber)?.intValue ?? 0) > 4096 else { continue }
                guard let h = FileHandle(forReadingAtPath: full) else { continue }
                let b = h.readData(ofLength: 8)
                try? h.close()
                if [UInt8](b) == mag { out.append(full) }
            }
        }
        return out
    }
    static func psr(_ path: String, full: Bool) -> [String: Any] {
        var r: [String: Any] = ["path": path]
        guard let data = try? Data(contentsOf: URL(fileURLWithPath: path), options: .alwaysMapped) else {
            r["error"] = "unreadable"
            return r
        }
        r["size"] = data.count
        return data.withUnsafeBytes { d -> [String: Any] in
            var r = r
            guard d.count > 128 else { r["error"] = "short"; return r }
            let ver = u32(d, 8)
            r["version"] = Int(ver)
            r["sourceHash"] = (12..<32).map { String(format: "%02x", d[$0]) }.joined()
            var o = 32
            func nx() -> Int { defer { o += 4 }; return Int(u32(d, o)) }
            let fl = nx(), gci = nx(), fc = nx(), skc = nx(), idc = nx(), sc = nx(), ovc = nx(), ssz = nx()
            if ver >= 87 { r["bigIntCount"] = nx(); r["bigIntStorageSize"] = nx() }
            let re = nx(), res = nx(), abc = nx(), okb = nx(), ovb = nx()
            r["fileLength"] = fl
            r["globalCodeIndex"] = gci
            r["functionCount"] = fc
            r["stringCount"] = sc
            r["identifierCount"] = idc
            r["overflowStringCount"] = ovc
            r["stringStorageSize"] = ssz
            r["regExpCount"] = re
            r["regExpStorageSize"] = res
            r["arrayBufferSize"] = abc
            r["objKeyBufferSize"] = okb
            r["objValueBufferSize"] = ovb
            r["segmentId"] = nx()
            r["cjsModuleCount"] = nx()
            r["functionSourceCount"] = nx()
            r["debugInfoOffset"] = nx()
            guard fc > 0, fc < 4_000_000, sc < 8_000_000, fl <= d.count + 64 else { r["layoutVerified"] = false; return r }
            func al(_ v: Int, _ a: Int) -> Int { (v + a - 1) / a * a }
            let fh = al(o + 1, 32)
            let skp = al(fh + fc * 16, 4)
            let idp = skp + skc * 4
            let stp = idp + idc * 4
            let ovp = stp + sc * 4
            let sgp = ovp + ovc * 8
            guard sgp + ssz <= d.count else { r["layoutVerified"] = false; return r }
            func str(_ i: Int) -> String? {
                guard i >= 0, i < sc else { return nil }
                let w = u32(d, stp + i * 4)
                let u16 = (w & 1) != 0
                let off = Int((w >> 1) & 0x7FFFFF)
                let ln = Int(w >> 24)
                if ln == 255 { return nil }
                let bl = u16 ? ln * 2 : ln
                guard off >= 0, off + bl <= ssz, bl < 100_000 else { return nil }
                let s = sgp + off
                let b = Data(d[s..<(s + bl)])
                return String(data: b, encoding: u16 ? .utf16LittleEndian : .utf8)
            }
            func ovs(_ i: Int) -> String? {
                let w = u32(d, stp + i * 4)
                let u16 = (w & 1) != 0
                let k = Int((w >> 1) & 0x7FFFFF)
                guard k < ovc else { return nil }
                let off = Int(u32(d, ovp + k * 8)), ln = Int(u32(d, ovp + k * 8 + 4))
                let bl = u16 ? ln * 2 : ln
                guard off + bl <= ssz, bl < 1_000_000 else { return nil }
                return String(data: Data(d[(sgp + off)..<(sgp + off + bl)]), encoding: u16 ? .utf16LittleEndian : .utf8)
            }
            func nm(_ i: Int) -> String? {
                guard i >= 0, i < sc else { return nil }
                let w = u32(d, stp + i * 4)
                if (w >> 24) == 255 { return ovs(i) }
                return str(i)
            }
            var fns = [[String: Any]](), good = 0
            let cap = full ? 200_000 : 5_000
            for i in 0..<min(fc, cap) {
                let b = fh + i * 16
                let w0 = u32(d, b), w1 = u32(d, b + 4), w2 = u32(d, b + 8)
                let fg = d[b + 15]
                var off = Int(w0 & 0x1FFFFFF), pc = Int(w0 >> 25)
                var bs = Int(w1 & 0x7FFF), nid = Int(w1 >> 15)
                var fr = Int(w2 >> 25)
                if (fg >> 5) & 1 == 1 {
                    let lo = Int((w2 & 0x1FFFFFF) << 16) | off
                    off = Int(u32(d, lo)); pc = Int(u32(d, lo + 4)); bs = Int(u32(d, lo + 8)); nid = Int(u32(d, lo + 12))
                    fr = Int(u32(d, lo + 20))
                }
                var e: [String: Any] = ["i": i, "offset": Ut.hex(UInt(off)), "size": bs, "params": pc, "frame": fr]
                if let n = nm(nid), !n.isEmpty { e["name"] = n; good += 1 }
                if fg & 0x10 != 0 { e["debug"] = true }
                if fg & 0x08 != 0 { e["tryCatch"] = true }
                fns.append(e)
            }
            r["layoutVerified"] = good > 0 || fc < 3
            r["functions"] = fns
            if full {
                var gc = [[String: Any]](), tot = 0
                let kw = ["damage", "shoot", "shot", "ammo", "bullet", "reload", "hitbox", "hp", "health", "hit", "aim", "recoil", "duel", "geometry", "gyro", "weapon", "dmg"]
                for f in fns {
                    guard let n = (f["name"] as? String)?.lowercased(), kw.contains(where: { n.contains($0) }),
                          let sz = f["size"] as? Int, sz >= 4, sz <= 4000,
                          let os = f["offset"] as? String, let off = Int(os.dropFirst(2), radix: 16),
                          off + sz <= d.count, tot < 700_000 else { continue }
                    var g = f
                    g["hex"] = (off..<(off + sz)).map { String(format: "%02x", d[$0]) }.joined()
                    tot += sz * 2
                    gc.append(g)
                }
                r["gameCode"] = gc
            }
            if full {
                var q = al(sgp + ssz, 4)
                q = al(q + abc, 4); q = al(q + okb, 4); q = al(q + ovb, 4)
                let bic = (r["bigIntCount"] as? Int) ?? 0, bis = (r["bigIntStorageSize"] as? Int) ?? 0
                if bic > 0 || bis > 0 { q = al(q + bic * 8, 4); q = al(q + bis, 4) }
                let rtp = q, rsp = rtp + re * 8
                var rx = [[String: Any]](), okr = re * 8 + res + rtp <= d.count
                var last = 0
                for i in 0..<(okr ? min(re, 600) : 0) {
                    let ro = Int(u32(d, rtp + i * 8)), rl = Int(u32(d, rtp + i * 8 + 4))
                    if ro < last || ro + rl > res { okr = false; break }
                    last = ro
                    let hx = (0..<min(rl, 48)).map { String(format: "%02x", d[rsp + ro + $0]) }.joined()
                    rx.append(["i": i, "offset": ro, "len": rl, "head": hx])
                }
                r["regExpTableVerified"] = okr
                if okr { r["regExps"] = rx }
                var rc = [String]()
                let rm = ["\\d", "\\s", "\\w", "(?:", "[a-z", "[A-Z", "[0-9", "\\b", ".*", ".+", "(?=", "(?!", "\\.", "$/"]
                for i in 0..<min(sc, 300_000) where rc.count < 400 {
                    guard let t = nm(i), t.count > 3, t.count < 300, t.first != "h" || !t.hasPrefix("http") else { continue }
                    if rm.contains(where: { t.contains($0) }) || (t.hasPrefix("^") && t.hasSuffix("$")) { rc.append(t) }
                }
                r["regExpCandidates"] = rc
                var smu = [String]()
                for ned in ["sourceMappingURL=", "sourceURL=", "# sourceMappingURL"] {
                    let nd = Array(ned.utf8)
                    var st = 0
                    while smu.count < 30, st < d.count, let base = d.baseAddress,
                          let hit = memmem(base + st, d.count - st, nd, nd.count) {
                        let at = base.distance(to: hit)
                        var e = at
                        while e < d.count, e - at < 300, d[e] != 0, d[e] != 10 { e += 1 }
                        if let t = String(data: Data(d[at..<e]), encoding: .utf8) { smu.append(t) }
                        st = at + nd.count
                    }
                }
                r["sourceMapRefs"] = smu
                let dio = (r["debugInfoOffset"] as? Int) ?? 0
                if dio > 0, dio + 20 <= d.count {
                    var di: [String: Any] = ["offset": dio, "size": max(0, d.count - 20 - dio)]
                    let fnc = Int(u32(d, dio)), fns = Int(u32(d, dio + 4)), frc = Int(u32(d, dio + 8))
                    let ldo = Int(u32(d, dio + 12)), dds = Int(u32(d, dio + 16))
                    di["filenameCount"] = fnc; di["filenameStorage"] = fns; di["fileRegionCount"] = frc
                    di["lexicalDataOffset"] = ldo; di["debugDataSize"] = dds
                    let ft = dio + 20, fsg = ft + fnc * 8, frt = al(fsg + fns, 4)
                    if fnc > 0, fnc < 20000, fsg + fns <= d.count {
                        var nms = [String]()
                        for i in 0..<fnc {
                            let off = Int(u32(d, ft + i * 8)), ln = Int(u32(d, ft + i * 8 + 4))
                            guard off >= 0, off + ln <= fns, ln < 4096 else { nms.append(""); continue }
                            nms.append(String(data: Data(d[(fsg + off)..<(fsg + off + ln)]), encoding: .utf8) ?? "")
                        }
                        di["filenames"] = nms
                        var regs = [[String: Any]]()
                        if frc < 100_000, frt + frc * 12 <= d.count {
                            for i in 0..<min(frc, 500) {
                                let a = Int(u32(d, frt + i * 12)), f = Int(u32(d, frt + i * 12 + 4)), m = Int(u32(d, frt + i * 12 + 8))
                                var e: [String: Any] = ["from": Ut.hex(UInt(a)), "file": f < nms.count ? nms[f] : f]
                                if m != 0xFFFFFFFF, m < nms.count { e["sourceMap"] = nms[m] }
                                regs.append(e)
                            }
                        }
                        di["fileRegions"] = regs
                    }
                    r["debugInfo"] = di
                }
                var lns = [String]()
                for i in 0..<sc { if let t = nm(i) { lns.append("\(i)\t\(t.replacingOccurrences(of: "\n", with: "\\n").replacingOccurrences(of: "\r", with: "\\r"))") } }
                let fp = FlMg.sh.dir.appendingPathComponent("hermes_\(d.count)_strings.txt")
                if (try? lns.joined(separator: "\n").write(to: fp, atomically: true, encoding: .utf8)) != nil { r["stringsFile"] = fp.path }
                r["stringTotal"] = lns.count
            }
            var urls = [String](), strs = [String]()
            for i in 0..<min(sc, full ? 300_000 : 20_000) {
                guard let s = nm(i), s.count > 3, s.count < 400 else { continue }
                if s.hasPrefix("http") || s.hasPrefix("wss") || s.contains("://") { if urls.count < 4000 { urls.append(s) } }
                else if full, strs.count < 100_000 { strs.append(s) }
            }
            r["urls"] = urls
            if full { r["strings"] = strs }
            return r
        }
    }
    static func syms(_ idx: Int) -> [String: Any] {
        let all = hsym(UInt32(idx), 80_000) as? [[String: Any]] ?? []
        var k = [[String: Any]]()
        for s in all {
            let n = (s["demangled"] as? String) ?? (s["name"] as? String) ?? ""
            if keys.contains(where: { n.contains($0) }) { k.append(s) }
            if k.count > 3000 { break }
        }
        return ["count": all.count, "all": all, "key": k]
    }
    static func cls() -> [String] {
        var o = [String]()
        for n in (hcnm() as? Set<String> ?? []).sorted() {
            if n.range(of: "hermes", options: .caseInsensitive) != nil || n.hasPrefix("RCTJSI") || n.hasPrefix("RCTHermes")
                || n.hasPrefix("RCTJSRuntime") || n.hasPrefix("RCTBridgeless") || n.hasPrefix("RCTHost") { o.append(n) }
        }
        return o
    }
    static func dmp() -> [String: Any] {
        let im = imgs()
        var out: [String: Any] = ["present": !im.isEmpty]
        var arr = [[String: Any]]()
        for (i, p) in im {
            var d: [String: Any] = ["path": p, "name": (p as NSString).lastPathComponent,
                                    "base": Ut.hex(UInt(bitPattern: _dyld_get_image_header(UInt32(i)))),
                                    "slide": Ut.hex(UInt(bitPattern: _dyld_get_image_vmaddr_slide(UInt32(i))))]
            for (k, v) in hiin(UInt32(i)) { d["\(k)"] = v }
            for (k, v) in RtIn.fwv(p) { d[k] = v }
            d["symbols"] = syms(i)
            d["objcClasses"] = hicl(p)
            arr.append(d)
        }
        out["images"] = arr
        out["objcClasses"] = cls()
        let cs = cnd()
        var hs = [String: String]()
        out["bytecode"] = cs.map { c -> [String: Any] in
            let r = psr(c, full: true)
            if let h = r["sourceHash"] as? String {
                if let f = hs[h] { return ["path": c, "sourceHash": h, "size": r["size"] ?? 0, "duplicateOf": f] }
                hs[h] = c
            }
            return r
        }
        if let p = cs.last { out["bundleCopy"] = cpb(p) }
        out["runtimeNotes"] = "Hermes is C++ (no ObjC classes); symbols list function names/offsets, bytecode lists JS function names/offsets."
        return out
    }
    static func cpb(_ p: String) -> String {
        let fm = FileManager.default
        guard let a = try? fm.attributesOfItem(atPath: p), let sz = (a[.size] as? NSNumber)?.intValue else { return "unreadable" }
        let dst = FlMg.sh.dir.appendingPathComponent("hermes_\(sz).hbc")
        if fm.fileExists(atPath: dst.path) { return dst.path }
        do { try fm.copyItem(atPath: p, toPath: dst.path); return dst.path } catch { return "copy failed: \(error.localizedDescription)" }
    }
    static func brf() -> [String: Any] {
        let im = imgs()
        return ["images": im.map { $0.1 }, "bytecode": cnd().map { psr($0, full: false).filter { $0.key != "functions" && $0.key != "urls" } },
                "objcClasses": cls().count]
    }
}
