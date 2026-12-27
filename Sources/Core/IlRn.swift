import Foundation
final class IlRn {
    static let sh = IlRn()
    private func tok(_ t: String) -> [String] {
        var o = [String]()
        var c = ""
        for ch in t {
            if "<>,[]&* ".contains(ch) { if !c.isEmpty { o.append(c); c = "" } } else { c.append(ch) }
        }
        if !c.isEmpty { o.append(c) }
        return o
    }
    func go(_ pg: @escaping (String) -> Void) -> [String: Any] {
        guard ixld(), i2dm() != nil else { return ["error": "IL2CPP not ready"] }
        IlPf.sh.rst()
        let th = i2at()
        sgd_on()
        defer { sgd_off(); i2dt(th) }
        let tot0 = trn()
        let cx = IlCx.sh
        cx.idx(true)
        let all = cx.lst()
        let n = all.count
        let b = i2bs()
        let lv = IlLv.map()
        let sp = Ut.stp()
        let tx = IlWr(FlMg.sh.dir.appendingPathComponent("il2dump_\(sp).txt"))
        var ou = [[Int: String]](repeating: [:], count: n)
        var ic = [[Int]](repeating: [], count: n)
        var rl = [String: [String: Any]]()
        var nl = 0, nf = 0, nm = 0
        let ord = IlPf.sh.tm("sort") { all.indices.sorted { (all[$0].am, all[$0].fu) < (all[$1].am, all[$1].fu) } }
        var am = "", ns = ""
        tx.add(Data("Hexiar \(Cfg.ver) IL2CPP readable dump  classes=\(n)".utf8))
        for (c, i) in ord.enumerated() {
            if c % 150 == 0 { pg("Analyzing \(c)/\(n) classes") }
            let e = all[i]
            autoreleasepool {
                guard let d = IlPf.sh.tm("ixcs", { Ut.gd([AnyHashable: Any]()) { ixcs(e.k, b) } }) as? [String: Any], !d.isEmpty else { return }
                let fl = d["fl"] as? [[Any]] ?? [], ml = d["ml"] as? [[Any]] ?? [], ac = d["ac"] as? [[Any]] ?? []
                let par = d["par"] as? String ?? "", ifs = d["if"] as? [String] ?? []
                let cns = d["ns"] as? String ?? ""
                var acm = [Int: (String, Int)]()
                for a in ac {
                    guard a.count == 4, let nm = a[0] as? String, let of = a[1] as? Int, let kd = a[3] as? Int else { continue }
                    let o = acm[of]
                    acm[of] = (nm, (o?.1 ?? 0) | kd)
                }
                var lbs = [String](), used = Set<String>()
                var fls = [String]()
                IlPf.sh.tm("deobf") {
                    for f in fl {
                        guard f.count == 5, let of = f[0] as? Int, let fnm = f[1] as? String, let ty = f[2] as? String, let fg = f[4] as? Int else { continue }
                        nf += 1
                        if fg & 0x40 != 0 { continue }
                        let st = fg & 0x10 != 0
                        var s = (st ? "static " : "+" + Ut.hex(UInt(of)) + " ") + ty + " " + fnm
                        if !st && IlDo.obf(fnm) {
                            let key = "+\(of) \(fnm)"
                            var lb: String?, cf = 0.0, sr = ""
                            if let a = acm[of] { lb = a.0; cf = a.1 == 3 ? 0.97 : 0.92; sr = "accessor" }
                            else if let t = IlDo.bse(ty) { lb = IlDo.low(t.0) + (t.1 ? "List" : ""); cf = t.1 ? 0.4 : 0.5; sr = "type" }
                            else if let l = lv[e.nm]?[key] { lb = l; cf = max(0.6, IlDo.cf(e.nm, key)); sr = "live" }
                            else if let l = lv[e.nm]?.first(where: { $0.key.hasPrefix("+\(of) ") })?.value { lb = l; cf = 0.45; sr = "offset" }
                            else {
                                let tb = IlDo.bse(ty).map { IlDo.low($0.0) } ?? (ty.split(whereSeparator: { $0 == "." || $0 == "/" }).last.map { IlDo.low(String($0)) } ?? "v")
                                lb = "f" + String(of, radix: 16) + "_" + (IlDo.ascii(tb) ? tb : "x") + "_" + IlDo.uni(fnm); cf = 0.15; sr = "auto"
                            }
                            if var l = lb {
                                if used.contains(l) { var k = 2; while used.contains(l + String(k)) { k += 1 }; l += String(k); cf -= 0.1 }
                                used.insert(l)
                                if sr != "auto" { lbs.append(l) }
                                if sr != "live" && sr != "offset" && sr != "auto" { IlDo.put(e.nm, key, l, cf, sr) }
                                nl += 1
                                s += "  => " + l + " (" + String(format: "%.2f", cf) + " " + sr + ")"
                            }
                        } else if !st, let l = lv[e.nm]?["+\(of) \(fnm)"] { s += "  => " + l; lbs.append(l) }
                        fls.append("  " + s)
                    }
                }
                var mns = [String](), mls = [String]()
                for m in ml {
                    guard m.count == 5, let mn = m[0] as? String, let rv = m[1] as? Int, let rt = m[2] as? String, let ps = m[3] as? [String], let fg = m[4] as? Int else { continue }
                    nm += 1
                    if IlDo.ascii(mn) && !mn.hasPrefix("get_") && !mn.hasPrefix("set_") && !mn.hasPrefix(".") { mns.append(mn) }
                    mls.append("  " + (rv > 0 ? Ut.hex(UInt(rv)) : "-") + " " + (fg & 0x10 != 0 ? "static " : "") + rt + " " + mn + "(" + ps.joined(separator: ", ") + ")" + (IlDo.obf(mn) && rv > 0 ? "  => m" + String(rv, radix: 16) + "_" + IlDo.uni(mn) + " (0.10 auto)" : ""))
                    if rv > 0 { for t in self.tok(rt) { self.edg(&ou, &ic, i, t, "m:" + mn) } }
                    for p in ps { for t in self.tok(p) { self.edg(&ou, &ic, i, t, "m:" + mn) } }
                }
                for f in fl { if let ty = f[2] as? String, let fn = f[1] as? String { for t in tok(ty) { edg(&ou, &ic, i, t, "f:" + fn) } } }
                for t in tok(par) { edg(&ou, &ic, i, t, "base") }
                for x in ifs { for t in tok(x) { edg(&ou, &ic, i, t, "if") } }
                let ro = IlDo.rol(par, ifs, lbs, mns)
                if let r = ro { rl[e.nm] = ["role": r.0, "cf": (r.1 * 100).rounded() / 100, "ev": r.2] }
                IlPf.sh.tm("text") {
                    if e.am != am { am = e.am; ns = ""; tx.add(Data(("\n==== " + am + " ====").utf8)) }
                    if cns != ns { ns = cns; tx.add(Data(("\n-- " + (cns.isEmpty ? "(global)" : cns) + " --").utf8)) }
                    var h = "\nclass " + e.nm + (par.isEmpty ? "" : " : " + par) + (ifs.isEmpty ? "" : " [" + ifs.joined(separator: ", ") + "]")
                    h += " size=" + Ut.hex(UInt(d["sz"] as? Int ?? 0))
                    if let r = ro { h += "  role=\(r.0) \(String(format: "%.2f", r.1))" }
                    tx.add(Data(h.utf8))
                    tx.add(Data((fls + mls).joined(separator: "\n").utf8))
                }
            }
        }
        pg("Writing cross references")
        let dg = ic.map { $0.count }
        IlPf.sh.tm("xref") {
            tx.add(Data("\n==== CROSS REFERENCES ====".utf8))
            for i in ord where !ou[i].isEmpty || !ic[i].isEmpty {
                let r = ou[i].sorted { $0.key < $1.key }.prefix(12).map { all[$0.key].nm + "(" + $0.value + ")" }.joined(separator: ", ")
                let q = ic[i].prefix(12).map { all[$0].nm }.joined(separator: ", ")
                tx.add(Data("\(all[i].nm)  out[\(ou[i].count)]: \(r)  in[\(ic[i].count)]: \(q)".utf8))
            }
        }
        tx.end()
        var ne = 0
        for o in ou { ne += o.count }
        var hub = (0..<n).map { ($0, dg[$0] + ou[$0].count) }.sorted { $0.1 > $1.1 }.prefix(40).map { ["class": all[$0.0].nm, "in": dg[$0.0], "out": ou[$0.0].count] as [String: Any] }
        if hub.count > 40 { hub.removeLast(hub.count - 40) }
        var ps = [String]()
        IlPf.sh.tm("paths") {
            var rs = [Int]()
            for t in IlSn.tgs() { if let x = cx.ix(t) { rs.append(x) } }
            for r in rs {
                var q: [(Int, [Int])] = [(r, [r])]
                var seen = Set<Int>([r])
                var h = 0
                while h < q.count && ps.count < 500 {
                    let (c, p) = q[h]; h += 1
                    if p.count > 4 { continue }
                    for (t, v) in ou[c].sorted(by: { $0.key < $1.key }) where !seen.contains(t) && !v.hasPrefix("m:") {
                        seen.insert(t)
                        let np = p + [t]
                        q.append((t, np))
                        ps.append(np.map { all[$0].nm }.joined(separator: " -> ") + "  (" + v + ")")
                    }
                }
            }
        }
        IlPf.sh.tm("graph") {
            var ed = [[Any]]()
            ed.reserveCapacity(ne)
            for (i, o) in ou.enumerated() { for (t, v) in o { ed.append([i, t, v]) } }
            let g: [String: Any] = ["nodes": all.enumerated().map { [$0.element.nm, $0.element.am, dg[$0.offset], ou[$0.offset].count] as [Any] }, "edges": ed, "hubs": hub, "paths": ps]
            if let x = try? JSONSerialization.data(withJSONObject: g, options: [.withoutEscapingSlashes]) { try? x.write(to: FlMg.sh.dir.appendingPathComponent("il2graph_\(sp).json")) }
        }
        IlDo.sav()
        let rj = IlPf.sh.tm("roles") { () -> Int in
            if let x = try? JSONSerialization.data(withJSONObject: rl, options: [.prettyPrinted, .sortedKeys]) { try? x.write(to: FlMg.sh.dir.appendingPathComponent("il2roles_\(sp).json")) }
            return rl.count
        }
        let el = Double(trn() - tot0) / 1e9
        let pf = IlPf.sh.rep()
        let o: [String: Any] = ["classes": n, "fields": nf, "methods": nm, "labels": nl, "edges": ne, "roles": rj, "sec": (el * 100).rounded() / 100, "profile": pf, "hubs": hub, "target5s": el <= 5, "file": tx.path]
        if let x = try? JSONSerialization.data(withJSONObject: o, options: [.prettyPrinted, .sortedKeys, .withoutEscapingSlashes]) { try? x.write(to: FlMg.sh.dir.appendingPathComponent("il2prof_\(sp).json")) }
        return o
    }
    private func edg(_ ou: inout [[Int: String]], _ ic: inout [[Int]], _ i: Int, _ t: String, _ v: String) {
        guard let j = IlCx.sh.ix(t), j != i, ou[i][j] == nil else { return }
        ou[i][j] = v
        ic[j].append(i)
    }
}
