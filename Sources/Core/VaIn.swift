import Foundation
import MachO
extension Notification.Name {
    static let vap = Notification.Name("Hexiar.vaProg")
}
enum VaIn {
    static func det() -> [String] {
        let n = (RtIn.aex as NSString).lastPathComponent
        return n.isEmpty ? [] : ["image:" + n]
    }
    private static func stp(_ s: String) {
        DispatchQueue.main.async { NotificationCenter.default.post(name: .vap, object: s) }
    }
    private static func tag(_ a: Any?, _ n: String) -> [[String: Any]] {
        (a as? [[String: Any]] ?? []).map { var d = $0; d["image"] = n; return d }
    }
    static func dmp() -> [String: Any] {
        vbud(6000)
        let cnt = Int(_dyld_image_count())
        let mi = DpEx.mix()
        let app = DpEx.aix()
        let wide = Cfg.sh.sysC || Cfg.sh.full
        var ims = [[String: Any]](), sg = [[String: Any]](), sc = [[String: Any]]()
        stp("Parsing segments...")
        var ap = Set<UInt32>()
        for (i, _) in app { ap.insert(i) }
        for i in 0..<cnt {
            guard let c = _dyld_get_image_name(UInt32(i)) else { continue }
            let p = String(cString: c)
            if Ut.isMe(p) { continue }
            let nm = (p as NSString).lastPathComponent
            let d = vasg(UInt32(i)) as? [String: Any] ?? [:]
            ims.append(["name": nm, "path": p, "base": d["base"] ?? "", "slide": d["slide"] ?? "", "app": ap.contains(UInt32(i))])
            sg += tag(d["segments"], nm)
            if ap.contains(UInt32(i)) || wide { sc += tag(d["sections"], nm) }
        }
        var sym = [String: Any](), fst = [String: Any]()
        var fn = [[String: Any]](), da = [[String: Any]](), un = [[String: Any]](), fl = [[String: Any]](), per = [[String: Any]]()
        var sw = [String: [[String: Any]]]()
        stp("Resolving symbols...")
        for (i, p) in app {
            let nm = (p as NSString).lastPathComponent
            let main = i == mi
            let cap: UInt32 = main ? 5000 : 500
            let s = vasy(i, cap) as? [String: Any] ?? [:]
            fn += tag(s["functions"], nm); da += tag(s["data"], nm); un += tag(s["undefined"], nm)
            if let w = s["swift"] as? [String: Any] { for (k, v) in w { sw[k, default: []] += tag(v, nm) } }
            let f = vafs(i, cap * 4) as? [String: Any] ?? [:]
            fl += tag(f["list"], nm)
            per.append(["image": nm, "symbols": s["count"] ?? 0, "functions": s["definedFunctions"] ?? 0, "data": s["definedData"] ?? 0,
                        "undefined": s["undefinedCount"] ?? 0, "functionStarts": f["count"] ?? 0])
        }
        sym["count"] = per.reduce(0) { $0 + ($1["symbols"] as? Int ?? 0) }
        sym["perImage"] = per
        sym["functions"] = fn; sym["data"] = da; sym["undefined"] = un
        fst["count"] = per.reduce(0) { $0 + ($1["functionStarts"] as? Int ?? 0) }
        stp("Parsing ObjC and Swift...")
        var oc = [[String: Any]](), om = [[String: Any]](), oi = [[String: Any]](), op = [[String: Any]](), ok = [[String: Any]]()
        var st = [[String: Any]](), sp = [[String: Any]](), scf = [[String: Any]](), sw2 = [[String: Any]](), svt = [[String: Any]]()
        var dv = [[String: Any]]()
        for (i, p) in app {
            let nm = (p as NSString).lastPathComponent
            let main = i == mi
            let o = vaoc(i, main ? 6000 : 600, main ? 12000 : 1200) as? [String: Any] ?? [:]
            oc += tag(o["classes"], nm); om += tag(o["methods"], nm); oi += tag(o["ivars"], nm); op += tag(o["protocols"], nm); ok += tag(o["categories"], nm)
            for m in tag(o["methods"], nm) {
                let k = m["kind"] as? String ?? "-"
                dv.append(["kind": "objc", "slot": m["slot"] ?? 0, "va": m["va"] ?? "", "rva": m["rva"] ?? "",
                           "name": "\(k)[\(m["class"] ?? "") \(m["selector"] ?? "")]", "class": m["class"] ?? "", "image": nm])
            }
            let w = vasw(i, main ? 5000 : 500) as? [String: Any] ?? [:]
            st += tag(w["types"], nm); sp += tag(w["protocols"], nm); scf += tag(w["conformances"], nm)
            sw2 += tag(w["witnesses"], nm); svt += tag(w["vtables"], nm)
            for v in w["vtables"] as? [[String: Any]] ?? [] {
                for e in v["entries"] as? [[String: Any]] ?? [] {
                    dv.append(["kind": "swift-vtable", "slot": e["slot"] ?? 0, "va": e["va"] ?? "", "rva": e["rva"] ?? "",
                               "name": e["name"] ?? "", "class": v["class"] ?? "", "image": nm])
                }
            }
            for v in w["witnesses"] as? [[String: Any]] ?? [] {
                for e in v["entries"] as? [[String: Any]] ?? [] {
                    dv.append(["kind": "swift-witness", "slot": e["slot"] ?? 0, "va": e["va"] ?? "", "rva": e["rva"] ?? "",
                               "name": e["name"] ?? "", "class": v["type"] ?? "", "protocol": v["protocol"] ?? "", "image": nm])
                }
            }
        }
        stp("Reading GOT and bind info...")
        var got = [[String: Any]](), lz = [[String: Any]](), stb = [[String: Any]](), bd = [[String: Any]](), lb = [[String: Any]](), rb = [[String: Any]]()
        var bt = [[String: Any]]()
        for (i, p) in app {
            let nm = (p as NSString).lastPathComponent
            let cap: UInt32 = i == mi ? 3000 : 300
            let g = vagt(i, cap) as? [String: Any] ?? [:]
            got += tag(g["got"], nm); lz += tag(g["lazyPointers"], nm); stb += tag(g["stubs"], nm)
            let b = vabd(i, cap) as? [String: Any] ?? [:]
            bd += tag(b["bind"], nm); lb += tag(b["lazyBindOps"], nm); rb += tag(b["rebase"], nm)
            bt.append(["image": nm, "format": b["format"] ?? "none", "bind": b["bindTotal"] ?? 0, "lazyBind": b["lazyBindTotal"] ?? 0,
                       "weakBind": b["weakBindTotal"] ?? 0, "rebase": b["rebaseTotal"] ?? 0])
        }
        stp("Building devirt map...")
        var cxx = 0
        for (i, p) in app {
            let nm = (p as NSString).lastPathComponent
            for e in tag(vacx(i, i == mi ? 8000 : 800), nm) {
                cxx += 1
                dv.append(["kind": "cpp-vtable", "slot": e["slot"] ?? 0, "va": e["va"] ?? "", "rva": e["rva"] ?? "",
                           "name": e["name"] ?? "", "class": e["class"] ?? "", "image": nm])
            }
        }
        var il = [String: Any]()
        if !IlIn.imgs().isEmpty {
            let r = vail(8000) as? [String: Any] ?? [:]
            for e in r["entries"] as? [[String: Any]] ?? [] {
                var x = e; x["kind"] = "il2cpp"; dv.append(x)
            }
            il = ["methods": r["methods"] ?? 0, "virtual": r["virtual"] ?? 0]
        }
        stp("Scanning obfuscation...")
        var ht = [[String: Any]](), dl = [[String: Any]](), he = [[String: Any]](), tr = [[String: Any]](), wxs = [[String: Any]]()
        var enc = [[String: Any]]()
        for (i, p) in app {
            let nm = (p as NSString).lastPathComponent
            let o = vaob(i, i == mi ? 300 : 100) as? [String: Any] ?? [:]
            ht += tag(o["handlerTables"], nm); dl += tag(o["dispatchLoops"], nm); he += tag(o["highEntropy"], nm)
            tr += tag(o["trampolines"], nm); wxs += tag(o["wxSegments"], nm)
            if let e = o["encrypted"] as? Bool { enc.append(["image": nm, "encrypted": e]) }
        }
        var res: [String: Any] = [:]
        res["aslr"] = ["main": ims.first { ($0["path"] as? String) == RtIn.aex }?["slide"] ?? "", "images": ims]
        res["segments"] = sg
        res["sections"] = sc
        res["sectionScope"] = wide ? "all images" : "app images"
        res["symbols"] = sym
        res["functionStarts"] = fl
        res["functionStartTotals"] = fst
        res["objcVAs"] = ["classes": oc, "methods": om, "ivars": oi, "protocols": op, "categories": ok]
        res["swiftVAs"] = ["types": st, "protos": sp, "conformances": scf, "witnesses": sw2, "vtables": svt,
                           "valueWitnessTables": sw["valueWitness"] ?? [], "witnessTableSymbols": sw["witnessTables"] ?? [],
                           "metadataSymbols": sw["metadata"] ?? [], "nominalDescriptors": sw["nominalDescriptors"] ?? [],
                           "conformanceDescriptors": sw["conformances"] ?? []]
        res["devirtMap"] = dv
        res["devirtSummary"] = ["entries": dv.count, "cppEntries": cxx, "il2cpp": il]
        res["got"] = got
        res["lazyBind"] = lz
        res["stubs"] = stb
        res["bind"] = bd
        res["lazyBindOps"] = lb
        res["rebase"] = rb
        res["fixupTotals"] = bt
        res["obfuscation"] = ["handlerTables": ht, "dispatchLoops": dl, "highEntropy": he, "wxPages": vawx(200),
                              "wxSegments": wxs, "trampolines": tr, "encryption": enc]
        return res
    }
}
