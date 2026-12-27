import Foundation
enum IlGn {
    static func ct(_ t: String, _ k: Int, _ s: Int) -> String? {
        switch k {
        case 1: return "void"
        case 2: return "uint8_t"
        case 3, 7: return "uint16_t"
        case 4: return "int8_t"
        case 5: return "uint8_t"
        case 6: return "int16_t"
        case 8: return "int32_t"
        case 9: return "uint32_t"
        case 10: return "int64_t"
        case 11: return "uint64_t"
        case 12: return "float"
        case 13: return "double"
        case 0x11:
            if s != 3 { return "int32_t" }
            if t.hasSuffix("Vector2") { return "V2" }
            if t.hasSuffix("Vector3") { return "V3" }
            if t.hasSuffix("Vector4") || t.hasSuffix("Quaternion") || t.hasSuffix("Color") { return "V4" }
            return nil
        case 0x15: return s == 3 ? nil : "void *"
        default: return "void *"
        }
    }
    static func san(_ s: String) -> String {
        let o = String(s.unicodeScalars.map { $0.value < 128 && ($0.properties.isAlphabetic || ("0"..."9").contains(Character($0))) ? Character($0) : "_" })
        return o.allSatisfy { $0 == "_" } ? "K" + String(abs(s.hashValue) % 100000) : o
    }
    static func gen(_ spec: String) -> (String, [URL]) {
        guard ixld(), i2dm() != nil else { return ("IL2CPP not ready", []) }
        let a = spec.split(separator: ".", omittingEmptySubsequences: false).map(String.init)
        let cn = a.count > 1 ? a[0] : spec
        let mn = a.count > 1 ? a[1] : nil
        guard let e = IlCx.sh.ent(cn) else { return ("class not found: " + cn, []) }
        var ms = IlMt.get(e.fu, e.k, mn, -1)
        var sk = [String]()
        ms = ms.filter { g in
            if g.gn || g.ab || g.a == 0 { sk.append(g.n + " (generic/abstract/no body)"); return false }
            if IlMt.skp.contains(g.n) { return false }
            if mn == nil && !Cfg.sh.tga && (g.n.hasPrefix("get_") || g.n.hasPrefix("set_")) { return false }
            let ok = (g.rk != 3 || g.rt == 0x11) && ct(g.rn, g.rt, g.rk == 3 ? 3 : 1) != nil && g.ps.allSatisfy { ct($0.t, $0.k, $0.s) != nil }
            if !ok { sk.append(g.n + " (struct by value)") }
            return ok
        }
        if ms.isEmpty { return ("no hookable methods" + (sk.isEmpty ? "" : ": " + sk.prefix(4).joined(separator: ", ")), []) }
        if ms.count > 60 { ms = Array(ms.prefix(60)) }
        let tg = san(e.nm)
        let ns = e.fu.contains(".") ? String(e.fu[..<e.fu.lastIndex(of: ".")!]) : ""
        var h = "#import <Foundation/Foundation.h>\n#import <stdint.h>\ntypedef struct { float x, y; } V2;\ntypedef struct { float x, y, z; } V3;\ntypedef struct { float x, y, z, w; } V4;\n"
        var fo = [String]()
        let lm = IlLv.map()[e.nm] ?? [:]
        var seen = Set<String>()
        if let d = Ut.gd([AnyHashable: Any](), { ixcs(e.k, i2bs()) }) as? [String: Any], !d.isEmpty {
            for f in d["fl"] as? [[Any]] ?? [] {
                guard f.count == 5, let of = f[0] as? Int, let nm = f[1] as? String, let tt = f[3] as? Int, let fg = f[4] as? Int, fg & 0x50 == 0, [2, 8, 9, 10, 12, 13, 0x12, 0x1c, 0x1d, 0x15].contains(tt) else { continue }
                var nn = lm["+\(of) \(nm)"] ?? (IlDo.ascii(nm) ? nm : "o" + String(of, radix: 16))
                nn = san(nn)
                if seen.contains(nn) { nn += "_" + String(of, radix: 16) }
                seen.insert(nn)
                if fo.count < 80 { fo.append("#define F_\(nn) 0x" + String(of, radix: 16)) }
            }
        }
        h += fo.joined(separator: "\n") + "\nvoid hxi_\(tg)(void);\n"
        var m = "#import \"hk_\(tg).h\"\n#import <dlfcn.h>\n#import <string.h>\nextern void MSHookFunction(void *, void *, void **);\n"
        m += """
        static void *rsv(const char *ns, const char *cl, const char *mn, int pc, const char *p0) {
            void *(*dom)(void) = dlsym(RTLD_DEFAULT, "il2cpp_domain_get");
            void **(*asm_)(void *, size_t *) = dlsym(RTLD_DEFAULT, "il2cpp_domain_get_assemblies");
            void *(*img)(void *) = dlsym(RTLD_DEFAULT, "il2cpp_assembly_get_image");
            void *(*cfn)(void *, const char *, const char *) = dlsym(RTLD_DEFAULT, "il2cpp_class_from_name");
            void *(*gm)(void *, void **) = dlsym(RTLD_DEFAULT, "il2cpp_class_get_methods");
            const char *(*gn)(void *) = dlsym(RTLD_DEFAULT, "il2cpp_method_get_name");
            unsigned (*gc)(void *) = dlsym(RTLD_DEFAULT, "il2cpp_method_get_param_count");
            void *(*gp)(void *, unsigned) = dlsym(RTLD_DEFAULT, "il2cpp_method_get_param");
            char *(*tn)(void *) = dlsym(RTLD_DEFAULT, "il2cpp_type_get_name");
            if (!dom || !asm_ || !img || !cfn || !gm || !gn || !gc) return NULL;
            size_t n = 0;
            void **as = asm_(dom(), &n);
            for (size_t i = 0; i < n; i++) {
                void *k = cfn(img(as[i]), ns, cl);
                if (!k) continue;
                void *it = NULL, *m;
                while ((m = gm(k, &it))) {
                    if (strcmp(gn(m), mn) || gc(m) != (unsigned)pc) continue;
                    if (p0 && pc > 0 && gp && tn) {
                        char *t = tn(gp(m, 0));
                        if (!t || strcmp(t, p0)) continue;
                    }
                    return *(void **)m;
                }
            }
            return NULL;
        }

        """
        var ins = ""
        for (i, g) in ms.enumerated() {
            let rt = ct(g.rn, g.rt, g.rk == 3 ? 3 : 1) ?? "void *"
            var ty = [String](), pr = [String](), ar = [String]()
            if !g.st { ty.append("void *"); pr.append("void *s"); ar.append("s") }
            for (j, p) in g.ps.enumerated() {
                let c = ct(p.t, p.k, p.s) ?? "void *"
                ty.append(c); pr.append("\(c) a\(j)"); ar.append("a\(j)")
            }
            ty.append("const void *"); pr.append("const void *mi"); ar.append("mi")
            m += "typedef \(rt) (*T\(i))(\(ty.joined(separator: ", ")));\nstatic T\(i) o\(i);\n"
            m += "static \(rt) h\(i)(\(pr.joined(separator: ", "))) {\n    \(rt == "void" ? "" : "return ")o\(i)(\(ar.joined(separator: ", ")));\n}\n"
            let p0 = g.ps.first.map { "\"" + $0.t + "\"" } ?? "NULL"
            ins += "    p = rsv(\"\(ns)\", \"\(e.nm)\", \"\(g.n)\", \(g.ps.count), \(p0));\n    if (p) MSHookFunction(p, (void *)h\(i), (void **)&o\(i));\n"
        }
        m += "void hxi_\(tg)(void) {\n    void *p;\n\(ins)}\n"
        let hu = FlMg.sh.dir.appendingPathComponent("hk_\(tg).h")
        let mu = FlMg.sh.dir.appendingPathComponent("hk_\(tg).m")
        var us = [URL]()
        if (try? h.write(to: hu, atomically: true, encoding: .utf8)) != nil { us.append(hu) }
        if (try? m.write(to: mu, atomically: true, encoding: .utf8)) != nil { us.append(mu) }
        return ("generated \(ms.count) hooks for \(e.nm)" + (sk.isEmpty ? "" : ", skipped \(sk.count): " + sk.prefix(3).joined(separator: ", ")), us)
    }
}
