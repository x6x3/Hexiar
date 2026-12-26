#ifndef IXB_
#define IXB_
struct hx {
    int ok;
    const void *(*cfn)(const void *, const char *, const char *);
    const void *(*cty)(const void *);
    void *(*tob)(const void *);
    void *(*rin)(const void *, void *, void **, void **);
    void (*fsg)(const void *, void *);
    const void *(*cnt)(const void *, void **);
    int (*cen)(const void *);
    int (*cvt)(const void *);
    int (*cis)(const void *);
    const void *(*mpt)(const void *, uint32_t);
    const char *(*mpn)(const void *, uint32_t);
    const void *(*mcl)(const void *);
    int (*tty)(const void *);
    const void *(*cam)(const void *);
    int (*cah)(const void *, const void *);
};
static inline struct hx * _Nonnull ixg(void) {
    static struct hx s;
    return &s;
}
#define ix (*ixg())
static inline BOOL ixld(void) {
    if (ix.ok) return YES;
    if (!i2ld()) return NO;
#define IXR(f, n) ix.f = (__typeof__(ix.f))i2sy(n)
    IXR(cfn, "il2cpp_class_from_name");
    IXR(cty, "il2cpp_class_get_type");
    IXR(tob, "il2cpp_type_get_object");
    IXR(rin, "il2cpp_runtime_invoke");
    IXR(fsg, "il2cpp_field_static_get_value");
    IXR(cnt, "il2cpp_class_get_nested_types");
    IXR(cen, "il2cpp_class_is_enum");
    IXR(cvt, "il2cpp_class_is_valuetype");
    IXR(cis, "il2cpp_class_instance_size");
    IXR(mpt, "il2cpp_method_get_param");
    IXR(mpn, "il2cpp_method_get_param_name");
    IXR(mcl, "il2cpp_method_get_class");
    IXR(tty, "il2cpp_type_get_type");
    IXR(cam, "il2cpp_custom_attrs_from_method");
    IXR(cah, "il2cpp_custom_attrs_has_attr");
    ix.ok = 1;
    return YES;
}
static inline NSString * _Nullable ixcn(const void * _Nullable k) {
    if (!k) return nil;
    void *np = NULL, *sp = NULL;
    if (!hrd((const char *)k + 0x10, &np, 8) || !np) return nil;
    NSString *n = hrds(np, 96);
    if (!n.length) return nil;
    if (hrd((const char *)k + 0x18, &sp, 8) && sp) {
        NSString *s = hrds(sp, 96);
        if (s.length) return [NSString stringWithFormat:@"%@.%@", s, n];
    }
    return n;
}
static inline const void * _Nullable ixok(const void * _Nullable o) {
    if (!o) return NULL;
    void *k = NULL;
    if (!hrd(o, &k, 8) || !k) return NULL;
    return ixcn(k) ? k : NULL;
}
static inline const void * _Nullable ixcl(NSString * _Nonnull full) {
    if (!ixld() || !ix.cfn) return NULL;
    NSRange r = [full rangeOfString:@"." options:NSBackwardsSearch];
    NSString *ns = r.location == NSNotFound ? @"" : [full substringToIndex:r.location];
    NSString *nm = r.location == NSNotFound ? full : [full substringFromIndex:r.location + 1];
    for (NSDictionary *a in i2as()) {
        const void *im = (const void *)(uintptr_t)[a[@"img"] unsignedLongLongValue];
        const void *k = ix.cfn(im, ns.UTF8String, nm.UTF8String);
        if (k) return k;
    }
    return NULL;
}
static inline const void * _Nullable ixfm(const void * _Nullable k, const char * _Nonnull nm, uint32_t pc, const char * _Nullable p0) {
    for (int d = 0; k && d < 16; d++) {
        void *it = NULL;
        const void *m;
        int n = 0;
        while (n++ < 8192 && (m = i2.cmth(k, &it))) {
            if (i2.mpc(m) != pc) continue;
            const char *x = i2.mnm(m);
            if (!x || strcmp(x, nm) != 0) continue;
            if (p0 && pc > 0 && ix.mpt) {
                NSString *t = i2tn(ix.mpt(m, 0));
                if (![t isEqualToString:@(p0)]) continue;
            }
            return m;
        }
        k = i2.cpar(k);
    }
    return NULL;
}
static inline void * _Nullable ixiv(void * _Nullable o, const void * _Nullable k, const char * _Nonnull nm, uint32_t pc, const char * _Nullable p0, void * _Nullable * _Nullable a) {
    if (!ix.rin) return NULL;
    const void *m = ixfm(k, nm, pc, p0);
    if (!m) return NULL;
    void *exc = NULL;
    void *r = ix.rin(m, o, a, &exc);
    return exc ? NULL : r;
}
static inline void * _Nullable ixio(void * _Nullable o, const char * _Nonnull nm, uint32_t pc, const char * _Nullable p0, void * _Nullable * _Nullable a) {
    const void *k = ixok(o);
    return k ? ixiv(o, k, nm, pc, p0, a) : NULL;
}
static inline NSString * _Nullable ixst(const void * _Nullable s) {
    if (!s || !ixok(s)) return nil;
    int32_t n = 0;
    if (!hrd((const char *)s + 0x10, &n, 4) || n < 0 || n > 512) return @"";
    if (n == 0) return @"";
    uint16_t buf[512];
    if (!hrd((const char *)s + 0x14, buf, (size_t)n * 2)) return nil;
    return [NSString stringWithCharacters:buf length:(NSUInteger)n];
}
static inline BOOL ixbx(const void * _Nullable o, void * _Nonnull out, size_t n) {
    return o && hrd((const char *)o + 0x10, out, n);
}
static inline id _Nullable ixbf(const void * _Nullable o, int cnt) {
    float f[16];
    if (cnt > 16 || !ixbx(o, f, (size_t)cnt * 4)) return nil;
    NSMutableArray *a = [NSMutableArray array];
    for (int i = 0; i < cnt; i++) [a addObject:@(isfinite(f[i]) ? (double)f[i] : 0.0)];
    return a;
}
static inline int ixsz(int tt, NSString * _Nullable tn) {
    switch (tt) {
        case 2: case 4: case 5: return 1;
        case 3: case 6: case 7: return 2;
        case 8: case 9: case 12: return 4;
        case 10: case 11: case 13: return 8;
        case 0x11:
            if ([tn isEqualToString:@"UnityEngine.Vector3"]) return 12;
            if ([tn isEqualToString:@"UnityEngine.Vector2"]) return 8;
            if ([tn isEqualToString:@"UnityEngine.Quaternion"] || [tn isEqualToString:@"UnityEngine.Color"] || [tn isEqualToString:@"UnityEngine.Vector4"]) return 16;
            return 0;
        default: return 8;
    }
}
static inline id _Nullable ixvl(const void * _Nullable a, int tt, NSString * _Nullable tn) {
    if (!a) return nil;
    switch (tt) {
        case 2: { uint8_t v; return hrd(a, &v, 1) ? @(v != 0) : nil; }
        case 3: { uint16_t v; return hrd(a, &v, 2) ? @(v) : nil; }
        case 4: { int8_t v; return hrd(a, &v, 1) ? @(v) : nil; }
        case 5: { uint8_t v; return hrd(a, &v, 1) ? @(v) : nil; }
        case 6: { int16_t v; return hrd(a, &v, 2) ? @(v) : nil; }
        case 7: { uint16_t v; return hrd(a, &v, 2) ? @(v) : nil; }
        case 8: { int32_t v; return hrd(a, &v, 4) ? @(v) : nil; }
        case 9: { uint32_t v; return hrd(a, &v, 4) ? @(v) : nil; }
        case 10: { int64_t v; return hrd(a, &v, 8) ? @(v) : nil; }
        case 11: { uint64_t v; return hrd(a, &v, 8) ? @(v) : nil; }
        case 12: { float v; return hrd(a, &v, 4) ? @(isfinite(v) ? (double)v : 0.0) : nil; }
        case 13: { double v; return hrd(a, &v, 8) ? @(isfinite(v) ? v : 0.0) : nil; }
        case 0x11: {
            if ([tn isEqualToString:@"UnityEngine.Vector3"]) { float f[3]; return hrd(a, f, 12) ? @[@(f[0]), @(f[1]), @(f[2])] : nil; }
            if ([tn isEqualToString:@"UnityEngine.Vector2"]) { float f[2]; return hrd(a, f, 8) ? @[@(f[0]), @(f[1])] : nil; }
            if ([tn isEqualToString:@"UnityEngine.Quaternion"] || [tn isEqualToString:@"UnityEngine.Color"]) { float f[4]; return hrd(a, f, 16) ? @[@(f[0]), @(f[1]), @(f[2]), @(f[3])] : nil; }
            int32_t v;
            return hrd(a, &v, 4) ? @(v) : nil;
        }
        default: {
            void *p = NULL;
            if (!hrd(a, &p, 8)) return nil;
            if (!p) return @"null";
            if (tt == 14) { NSString *s = ixst(p); return s ? [NSString stringWithFormat:@"\"%@\"", s] : @"?"; }
            const void *k = ixok(p);
            NSString *cn = k ? ixcn(k) : nil;
            if (!cn) return [NSString stringWithFormat:@"0x%lx", (unsigned long)p];
            if ([cn hasPrefix:@"System.Collections.Generic.List"]) {
                int32_t sz = 0;
                if (hrd((const char *)p + 0x18, &sz, 4)) return [NSString stringWithFormat:@"0x%lx %@ n=%d", (unsigned long)p, cn, sz];
            }
            return [NSString stringWithFormat:@"0x%lx %@", (unsigned long)p, cn];
        }
    }
}
static inline NSDictionary * _Nonnull ixcd(const void * _Nonnull k, uintptr_t b) {
    NSMutableDictionary *d = [NSMutableDictionary dictionaryWithCapacity:14];
    ixld();
    d[@"namespace"] = i2s(i2.cns(k));
    d[@"name"] = i2s(i2.cnm(k));
    d[@"parent"] = i2kn(i2.cpar(k));
    d[@"addr"] = [NSString stringWithFormat:@"0x%lx", (unsigned long)k];
    if (ix.cis) d[@"size"] = @(ix.cis(k));
    BOOL en = ix.cen ? ix.cen(k) != 0 : NO;
    if (en) d[@"enum"] = @YES;
    if (ix.cvt && ix.cvt(k)) d[@"valuetype"] = @YES;
    NSMutableArray *ifs = [NSMutableArray array];
    if (i2.cifs) {
        void *it = NULL;
        const void *x;
        int n = 0;
        while (n++ < 128 && (x = i2.cifs(k, &it))) [ifs addObject:i2kn(x)];
    }
    d[@"interfaces"] = ifs;
    NSMutableArray *fs = [NSMutableArray array];
    {
        void *it = NULL;
        const void *f;
        int n = 0;
        while (n++ < 4096 && (f = i2.cfld(k, &it))) {
            NSMutableDictionary *e = [NSMutableDictionary dictionaryWithCapacity:7];
            e[@"name"] = i2s(i2.fnm(f));
            e[@"offset"] = @((long long)i2.fof(f));
            const void *t = i2.fty ? i2.fty(f) : NULL;
            NSString *tn = i2tn(t);
            e[@"type"] = tn;
            int tt = (t && ix.tty) ? ix.tty(t) : 0;
            e[@"tt"] = @(tt);
            int fl = i2.ffl ? i2.ffl(f) : 0;
            if (fl & 0x10) e[@"static"] = @YES;
            if (fl & 0x40) {
                e[@"const"] = @YES;
                if (ix.fsg && tt >= 2 && tt <= 14) {
                    uint8_t buf[16] = {0};
                    ix.fsg(f, buf);
                    id v = ixvl(buf, tt, tn);
                    if (tt == 14) { void *p; memcpy(&p, buf, 8); NSString *s = ixst(p); v = s ? s : nil; }
                    if (v) e[@"val"] = v;
                }
            } else if (!(fl & 0x10)) {
                int sz = ixsz(tt, tn);
                if (sz) e[@"sz"] = @(sz);
            }
            [fs addObject:e];
        }
    }
    d[@"fields"] = fs;
    NSMutableArray *ms = [NSMutableArray array];
    {
        void *it = NULL;
        const void *m;
        int n = 0;
        while (n++ < 8192 && (m = i2.cmth(k, &it))) {
            NSMutableDictionary *e = [NSMutableDictionary dictionaryWithCapacity:9];
            e[@"name"] = i2s(i2.mnm(m));
            uint32_t pc = i2.mpc(m);
            e[@"params"] = @(pc);
            if (pc && ix.mpt) {
                NSMutableArray *pt = [NSMutableArray array];
                for (uint32_t i = 0; i < pc && i < 16; i++) {
                    NSString *t = i2tn(ix.mpt(m, i));
                    const char *pn = ix.mpn ? ix.mpn(m, i) : NULL;
                    [pt addObject:pn && pn[0] ? [NSString stringWithFormat:@"%@ %s", t, pn] : t];
                }
                e[@"pt"] = pt;
            }
            e[@"ret"] = i2tn(i2.mret ? i2.mret(m) : NULL);
            uint32_t il = 0;
            uint32_t fl = i2.mflg ? i2.mflg(m, &il) : 0;
            if (fl & 0x10) e[@"static"] = @YES;
            if (fl & 0x40) e[@"virtual"] = @YES;
            if (fl & 0x400) e[@"abstract"] = @YES;
            uintptr_t a = i2mp(m);
            if (a) {
                e[@"addr"] = [NSString stringWithFormat:@"0x%lx", (unsigned long)a];
                if (b && a >= b) e[@"rva"] = i2ra(a, b);
            }
            [ms addObject:e];
        }
    }
    d[@"methods"] = ms;
    NSMutableArray *ps = [NSMutableArray array];
    {
        void *it = NULL;
        const void *q;
        int n = 0;
        while (n++ < 4096 && (q = i2.cprp(k, &it))) {
            NSMutableDictionary *e = [NSMutableDictionary dictionaryWithCapacity:3];
            e[@"name"] = i2s(i2.pnm(q));
            const void *g = i2.pget ? i2.pget(q) : NULL;
            const void *st = i2.pset ? i2.pset(q) : NULL;
            uintptr_t ga = g ? i2mp(g) : 0, sa = st ? i2mp(st) : 0;
            if (ga) e[@"get"] = i2ra(ga, b);
            if (sa) e[@"set"] = i2ra(sa, b);
            [ps addObject:e];
        }
    }
    d[@"properties"] = ps;
    if (ix.cnt) {
        NSMutableArray *ns = [NSMutableArray array];
        void *it = NULL;
        const void *x;
        int n = 0;
        while (n++ < 256 && (x = ix.cnt(k, &it))) {
            NSMutableDictionary *e = [NSMutableDictionary dictionaryWithCapacity:3];
            e[@"name"] = i2s(i2.cnm(x));
            if (ix.cen && ix.cen(x)) {
                e[@"enum"] = @YES;
                NSMutableArray *vs = [NSMutableArray array];
                void *fi = NULL;
                const void *f;
                int c = 0;
                while (c++ < 512 && (f = i2.cfld(x, &fi))) {
                    int fl = i2.ffl ? i2.ffl(f) : 0;
                    if (!(fl & 0x40) || !ix.fsg) continue;
                    uint8_t buf[16] = {0};
                    ix.fsg(f, buf);
                    int32_t v;
                    memcpy(&v, buf, 4);
                    [vs addObject:[NSString stringWithFormat:@"%s=%d", i2.fnm(f), v]];
                }
                e[@"vals"] = vs;
            }
            [ns addObject:e];
        }
        if (ns.count) d[@"nested"] = ns;
    }
    d[@"nf"] = @(fs.count);
    d[@"nm"] = @(ms.count);
    d[@"np"] = @(ps.count);
    return d;
}
static inline NSArray * _Nonnull ixsg(const void * _Nonnull k, NSSet * _Nonnull known) {
    NSMutableArray *o = [NSMutableArray array];
    if (!ix.fsg) return o;
    void *it = NULL;
    const void *f;
    int n = 0;
    while (n++ < 4096 && (f = i2.cfld(k, &it))) {
        int fl = i2.ffl ? i2.ffl(f) : 0;
        if (!(fl & 0x10) || (fl & 0x40)) continue;
        const void *t = i2.fty ? i2.fty(f) : NULL;
        int tt = (t && ix.tty) ? ix.tty(t) : 0;
        if (tt != 0x12 && tt != 0x15 && tt != 0x1c) continue;
        void *p = NULL;
        ix.fsg(f, &p);
        if (!p) continue;
        const void *pk = ixok(p);
        if (!pk) continue;
        NSString *cn = ixcn(pk);
        BOOL same = pk == k;
        BOOL sub = same;
        const void *c = pk;
        for (int d = 0; !sub && c && d < 24; d++) { c = i2.cpar(c); if (c == k) sub = YES; }
        NSMutableDictionary *e = [NSMutableDictionary dictionary];
        e[@"cls"] = i2kn(k);
        e[@"field"] = i2s(i2.fnm(f));
        e[@"offset"] = @((long long)i2.fof(f));
        e[@"obj"] = [NSString stringWithFormat:@"0x%lx", (unsigned long)p];
        e[@"objCls"] = cn ?: @"?";
        e[@"singleton"] = @(sub);
        [o addObject:e];
    }
    return o;
}
static inline NSArray * _Nonnull ixfi(const void * _Nonnull k, int mx) {
    NSMutableArray *o = [NSMutableArray array];
    const void *oc = ixcl(@"UnityEngine.Object");
    if (!oc || !ix.tob || !ix.cty || !ix.rin) return o;
    void *to = ix.tob(ix.cty(k));
    if (!to) return o;
    int32_t z = 0;
    void *a1[1] = {to};
    void *a2[2] = {to, &z};
    void *r = ixiv(NULL, oc, "FindObjectsOfType", 1, "System.Type", a1);
    if (!r) r = ixiv(NULL, oc, "FindObjectsByType", 2, "System.Type", a2);
    if (!r) r = ixiv(NULL, oc, "FindObjectsOfType", 2, "System.Type", a2);
    if (!r) r = ixiv(NULL, oc, "FindObjectsOfTypeAll", 1, "System.Type", a1);
    if (!r) return o;
    uint64_t len = 0;
    if (!hrd((const char *)r + 0x18, &len, 8) || len > 4096) return o;
    for (uint64_t i = 0; i < len && (int)i < mx; i++) {
        void *p = NULL;
        if (!hrd((const char *)r + 0x20 + i * 8, &p, 8) || !p) continue;
        [o addObject:@((unsigned long long)(uintptr_t)p)];
    }
    return o;
}
static inline NSDictionary * _Nonnull ixsn(void * _Nonnull o) {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    const void *k0 = ixok(o);
    d[@"addr"] = [NSString stringWithFormat:@"0x%lx", (unsigned long)o];
    NSMutableDictionary *fv = [NSMutableDictionary dictionary];
    const void *k = k0;
    for (int dp = 0; k && dp < 24; dp++) {
        void *it = NULL;
        const void *f;
        int n = 0;
        while (n++ < 4096 && (f = i2.cfld(k, &it))) {
            int fl = i2.ffl ? i2.ffl(f) : 0;
            if (fl & 0x50) continue;
            const void *t = i2.fty ? i2.fty(f) : NULL;
            int tt = (t && ix.tty) ? ix.tty(t) : 0;
            NSString *tn = i2tn(t);
            id v = ixvl((const char *)o + i2.fof(f), tt, tn);
            if (!v) continue;
            NSString *key = [NSString stringWithFormat:@"+%zu %s", (size_t)i2.fof(f), i2.fnm(f)];
            fv[key] = @{@"t": tn, @"v": v};
        }
        k = i2.cpar(k);
    }
    d[@"fields"] = fv;
    return d;
}
static inline NSDictionary * _Nonnull ixcp(void * _Nonnull c) {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    NSString *cn = ixcn(ixok(c));
    d[@"cls"] = cn ?: @"?";
    if (!cn) return d;
    if ([cn containsString:@"Collider"]) {
        void *bd = ixio(c, "get_bounds", 0, NULL, NULL);
        id bv = ixbf(bd, 6);
        if (bv) d[@"bounds"] = bv;
        void *h = ixio(c, "get_height", 0, NULL, NULL);
        id hv = ixbf(h, 1);
        if (hv) d[@"height"] = hv[0];
        void *r = ixio(c, "get_radius", 0, NULL, NULL);
        id rv = ixbf(r, 1);
        if (rv) d[@"radius"] = rv[0];
        void *s = ixio(c, "get_size", 0, NULL, NULL);
        id sv = ixbf(s, 3);
        if (sv) d[@"size"] = sv;
        void *ce = ixio(c, "get_center", 0, NULL, NULL);
        id cv = ixbf(ce, 3);
        if (cv) d[@"center"] = cv;
        void *tr = ixio(c, "get_isTrigger", 0, NULL, NULL);
        uint8_t b = 0;
        if (ixbx(tr, &b, 1)) d[@"trigger"] = @(b != 0);
    }
    if ([cn isEqualToString:@"UnityEngine.CharacterController"]) {
        void *h = ixio(c, "get_height", 0, NULL, NULL);
        id hv = ixbf(h, 1);
        if (hv) d[@"height"] = hv[0];
        void *r = ixio(c, "get_radius", 0, NULL, NULL);
        id rv = ixbf(r, 1);
        if (rv) d[@"radius"] = rv[0];
    }
    return d;
}
static inline void ixtr(void * _Nonnull tr, int dp, int * _Nonnull bud, NSMutableArray * _Nonnull out, void * _Nullable ct) {
    if (dp > 5 || (*bud)-- <= 0) return;
    NSMutableDictionary *e = [NSMutableDictionary dictionary];
    e[@"depth"] = @(dp);
    NSString *nm = ixst(ixio(tr, "get_name", 0, NULL, NULL));
    e[@"name"] = nm ?: @"?";
    id lp = ixbf(ixio(tr, "get_localPosition", 0, NULL, NULL), 3);
    if (lp) e[@"lpos"] = lp;
    id wp = ixbf(ixio(tr, "get_position", 0, NULL, NULL), 3);
    if (wp) e[@"wpos"] = wp;
    id ls = ixbf(ixio(tr, "get_localScale", 0, NULL, NULL), 3);
    if (ls) e[@"lscl"] = ls;
    void *go = ixio(tr, "get_gameObject", 0, NULL, NULL);
    if (go) {
        int32_t ly = 0;
        void *lyo = ixio(go, "get_layer", 0, NULL, NULL);
        if (ixbx(lyo, &ly, 4)) e[@"layer"] = @(ly);
        uint8_t ac = 0;
        void *aco = ixio(go, "get_activeSelf", 0, NULL, NULL);
        if (ixbx(aco, &ac, 1)) e[@"active"] = @(ac != 0);
        if (ct) {
            void *a1[1] = {ct};
            void *arr = ixio(tr, "GetComponents", 1, "System.Type", a1);
            uint64_t len = 0;
            if (arr && hrd((const char *)arr + 0x18, &len, 8) && len <= 64) {
                NSMutableArray *cs = [NSMutableArray array];
                for (uint64_t i = 0; i < len; i++) {
                    void *c = NULL;
                    if (!hrd((const char *)arr + 0x20 + i * 8, &c, 8) || !c) continue;
                    [cs addObject:ixcp(c)];
                }
                if (cs.count) e[@"comps"] = cs;
            }
        }
    }
    [out addObject:e];
    int32_t cc = 0;
    void *cco = ixio(tr, "get_childCount", 0, NULL, NULL);
    if (!ixbx(cco, &cc, 4) || cc <= 0 || cc > 128) return;
    for (int32_t i = 0; i < cc; i++) {
        void *a[1] = {&i};
        void *ch = ixio(tr, "GetChild", 1, "System.Int32", a);
        if (ch) ixtr(ch, dp + 1, bud, out, ct);
    }
}
static inline NSArray * _Nonnull ixhr(void * _Nonnull o) {
    NSMutableArray *out = [NSMutableArray array];
    void *tr = ixio(o, "get_transform", 0, NULL, NULL);
    if (!tr) return out;
    const void *cc = ixcl(@"UnityEngine.Component");
    void *ct = (cc && ix.tob && ix.cty) ? ix.tob(ix.cty(cc)) : NULL;
    int bud = 160;
    ixtr(tr, 0, &bud, out, ct);
    return out;
}
static inline NSDictionary * _Nonnull ixrp(double lim) {
    NSMutableDictionary *o = [NSMutableDictionary dictionary];
    NSMutableArray *hd = [NSMutableArray array], *cl = [NSMutableArray array];
    if (!ixld()) return o;
    const void *ak = NULL;
    uintptr_t b = i2bs();
    NSArray *as = i2as();
    for (NSDictionary *a in as) {
        const void *im = (const void *)(uintptr_t)[a[@"img"] unsignedLongLongValue];
        ak = ix.cfn ? ix.cfn(im, "", "PunRPC") : NULL;
        if (!ak) ak = ix.cfn ? ix.cfn(im, "Photon", "PunRPC") : NULL;
        if (ak) break;
    }
    o[@"attr"] = @(ak != NULL);
    CFAbsoluteTime t0 = CFAbsoluteTimeGetCurrent();
    const char *cp[] = {"PhotonView", "PhotonNetwork", "NetworkingPeer", "LoadBalancingClient", "PhotonHandler"};
    const char *mp[] = {"RPC", "RpcSecure", "OpRaiseEvent", "CallRpc", "RegisterPhotonView", "ExecuteRpc", "ExecuteRPC"};
    for (NSDictionary *a in as) {
        NSString *an = a[@"name"];
        if ([an hasPrefix:@"mscorlib"] || [an hasPrefix:@"System"] || [an hasPrefix:@"UnityEngine"] || [an hasPrefix:@"Unity."] || [an hasPrefix:@"Mono."]) continue;
        const void *im = (const void *)(uintptr_t)[a[@"img"] unsignedLongLongValue];
        size_t cc = i2ic(im);
        for (size_t i = 0; i < cc; i++) {
            if (CFAbsoluteTimeGetCurrent() - t0 > lim) { o[@"timeout"] = @YES; break; }
            @autoreleasepool {
                const void *k = i2ik(im, i);
                if (!k) continue;
                const char *cn = i2.cnm(k);
                if (!cn) continue;
                BOOL pc = NO;
                for (int x = 0; x < 5; x++) if (strstr(cn, cp[x])) pc = YES;
                void *it = NULL;
                const void *m;
                int n = 0;
                while (n++ < 8192 && (m = i2.cmth(k, &it))) {
                    const char *mn = i2.mnm(m);
                    if (!mn) continue;
                    uintptr_t ad = i2mp(m);
                    if (pc) {
                        for (int x = 0; x < 7; x++) if (strcmp(mn, mp[x]) == 0) {
                            [cl addObject:@{@"cls": i2kn(k), @"name": @(mn), @"params": @(i2.mpc(m)), @"rva": ad ? i2ra(ad, b) : @""}];
                        }
                    }
                    if (ak && ix.cam && ix.cah) {
                        const void *ai = ix.cam(m);
                        if (ai && ix.cah(ai, ak)) {
                            [hd addObject:@{@"cls": i2kn(k), @"name": @(mn), @"params": @(i2.mpc(m)), @"rva": ad ? i2ra(ad, b) : @"", @"addr": ad ? [NSString stringWithFormat:@"0x%lx", (unsigned long)ad] : @""}];
                        }
                    }
                }
            }
        }
    }
    o[@"handlers"] = hd;
    o[@"callers"] = cl;
    return o;
}
static inline NSDictionary * _Nullable ixta(const void * _Nullable m, const void * _Nullable ob, void * _Nullable * _Nullable pa) {
    if (!m || !ixld()) return nil;
    uint64_t t = 0;
    if (!hrd(m, &t, 8)) return nil;
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    const void *mk = ix.mcl ? ix.mcl(m) : NULL;
    d[@"mcls"] = ixcn(mk) ?: @"?";
    const void *ok = ixok(ob);
    if (ok) d[@"tcls"] = ixcn(ok) ?: @"?";
    uint32_t pc = i2.mpc(m);
    if (pc && pc <= 12 && pa && ix.mpt && ix.tty) {
        NSMutableArray *av = [NSMutableArray array];
        for (uint32_t i = 0; i < pc; i++) {
            void *p = NULL;
            if (!hrd((const char *)pa + i * 8, &p, 8) || !p) { [av addObject:@"null"]; continue; }
            const void *t = ix.mpt(m, i);
            int tt = t ? ix.tty(t) : 0;
            NSString *tn = i2tn(t);
            BOOL ref = tt == 14 || tt == 0x12 || tt == 0x1c || tt == 0x1d || tt == 0x15 || tt == 0x14;
            id v;
            if (ref) {
                void *w = p;
                v = ixvl(&w, tt, tn);
                if (tt == 14) { NSString *s = ixst(p); v = s ? [NSString stringWithFormat:@"\"%@\"", s] : @"?"; }
                else if (!ixok(p)) v = [NSString stringWithFormat:@"0x%lx", (unsigned long)p];
                else { NSString *cn = ixcn(ixok(p)); v = [NSString stringWithFormat:@"0x%lx %@", (unsigned long)p, cn ?: @"?"]; }
            } else {
                v = ixvl(p, tt, tn);
            }
            [av addObject:v ?: @"?"];
        }
        d[@"av"] = av;
    }
    return d;
}
#endif
