#ifndef IXE_
#define IXE_
NS_ASSUME_NONNULL_BEGIN
static inline BOOL ixas(NSString *s) {
    for (NSUInteger i = 0; i < s.length; i++) if ([s characterAtIndex:i] > 127) return NO;
    return s.length > 0;
}
static inline const void * _Nullable ixrf(const void * _Nullable k, const char *nm, int * _Nullable of, int * _Nullable tt) {
    for (int d = 0; k && d < 24; d++) {
        void *it = NULL;
        const void *f;
        int n = 0;
        while (n++ < 4096 && (f = i2.cfld(k, &it))) {
            int fl = i2.ffl ? i2.ffl(f) : 0;
            if (fl & 0x50) continue;
            const char *x = i2.fnm(f);
            if (!x || strcmp(x, nm) != 0) continue;
            const void *t = i2.fty ? i2.fty(f) : NULL;
            if (of) *of = (int)i2.fof(f);
            if (tt) *tt = (t && ix.tty) ? ix.tty(t) : 0;
            return f;
        }
        k = i2.cpar(k);
    }
    return NULL;
}
static inline int ixkd(const void * _Nullable t) {
    if (!t || !ix.tty) return 1;
    int tt = ix.tty(t);
    if (tt == 0x11) {
        const void *c = i2.tcls ? i2.tcls(t) : NULL;
        return (c && ix.cen && ix.cen(c)) ? 1 : 3;
    }
    if (tt == 0x15) {
        const void *c = i2.tcls ? i2.tcls(t) : NULL;
        return (c && i2.cvt && i2.cvt(c)) ? 3 : 1;
    }
    if (tt == 1) return 0;
    if (tt == 12 || tt == 13) return 2;
    return 1;
}
static inline NSArray * _Nonnull ixms(const void *k, NSString * _Nullable nm, int pc) {
    NSMutableArray *o = [NSMutableArray array];
    if (!k || !ixld()) return o;
    static int (*gen)(const void *);
    static int gtr;
    if (!gtr) { gtr = 1; gen = (int (*)(const void *))i2sy("il2cpp_method_is_generic"); }
    void *it = NULL;
    const void *m;
    int n = 0;
    while (n++ < 8192 && (m = i2.cmth(k, &it))) {
        const char *x = i2.mnm(m);
        if (!x) continue;
        if (nm && strcmp(x, nm.UTF8String) != 0) continue;
        uint32_t c = i2.mpc(m);
        if (pc >= 0 && c != (uint32_t)pc) continue;
        uint32_t il = 0;
        uint32_t fl = i2.mflg ? i2.mflg(m, &il) : 0;
        const void *rt = i2.mret ? i2.mret(m) : NULL;
        NSMutableArray *ps = [NSMutableArray array];
        for (uint32_t j = 0; j < c && j < 16; j++) {
            const void *t = ix.mpt ? ix.mpt(m, j) : NULL;
            [ps addObject:@{@"t": i2tn(t), @"k": @(t && ix.tty ? ix.tty(t) : 0), @"s": @(ixkd(t))}];
        }
        BOOL gn = (gen && gen(m)) || strchr(x, '<') != NULL;
        [o addObject:@{@"m": @((unsigned long long)(uintptr_t)m), @"n": @(x), @"pc": @(c), @"a": @((unsigned long long)i2mp(m)),
                       @"rt": @(rt && ix.tty ? ix.tty(rt) : 0), @"rn": i2tn(rt), @"ks": @(ixkd(rt)),
                       @"st": @((fl & 0x10) != 0), @"vt": @((fl & 0x40) != 0), @"ab": @((fl & 0x400) != 0), @"gn": @(gn), @"ps": ps}];
    }
    return o;
}
static inline int ixgd(const void *m, int *off, int *sz) {
    uintptr_t a = i2mp(m);
    if (!a) return 0;
    uint32_t w[16];
    if (!hrd((const void *)a, w, sizeof(w))) return 0;
    for (int i = 0; i < 14; i++) {
        uint32_t x = w[i];
        if (x == 0xD65F03C0) return 0;
        if ((x & 0xFC000000) == 0x94000000 || (x & 0xFC000000) == 0x14000000) return 0;
        if ((x & 0x3B000000) != 0x39000000) continue;
        if (((x >> 5) & 31) != 0) continue;
        int opc = (x >> 22) & 3;
        int s = (x >> 30) & 3;
        if (opc > 1) continue;
        *off = (int)(((x >> 10) & 0xFFF) << s);
        *sz = 1 << s;
        return opc == 1 ? 1 : 2;
    }
    return 0;
}
static inline NSDictionary * _Nonnull ixcs(const void *k, uintptr_t b) {
    NSMutableDictionary *d = [NSMutableDictionary dictionaryWithCapacity:10];
    ixld();
    d[@"ns"] = i2s(i2.cns(k));
    d[@"nm"] = i2s(i2.cnm(k));
    d[@"par"] = i2kn(i2.cpar(k));
    d[@"a"] = @((unsigned long long)(uintptr_t)k);
    if (ix.cis) d[@"sz"] = @(ix.cis(k));
    if (ix.cen && ix.cen(k)) d[@"en"] = @YES;
    NSMutableArray *ifs = [NSMutableArray array];
    if (i2.cifs) {
        void *it = NULL;
        const void *x;
        int n = 0;
        while (n++ < 64 && (x = i2.cifs(k, &it))) [ifs addObject:i2kn(x)];
    }
    d[@"if"] = ifs;
    NSMutableArray *fs = [NSMutableArray array];
    {
        void *it = NULL;
        const void *f;
        int n = 0;
        while (n++ < 4096 && (f = i2.cfld(k, &it))) {
            int fl = i2.ffl ? i2.ffl(f) : 0;
            const void *t = i2.fty ? i2.fty(f) : NULL;
            [fs addObject:@[@((long long)i2.fof(f)), i2s(i2.fnm(f)), i2tn(t), @(t && ix.tty ? ix.tty(t) : 0), @(fl)]];
        }
    }
    d[@"fl"] = fs;
    NSMutableArray *ms = [NSMutableArray array], *ac = [NSMutableArray array];
    {
        void *it = NULL;
        const void *m;
        int n = 0;
        while (n++ < 8192 && (m = i2.cmth(k, &it))) {
            const char *x = i2.mnm(m);
            if (!x) continue;
            uint32_t pc = i2.mpc(m);
            uint32_t il = 0;
            uint32_t fl = i2.mflg ? i2.mflg(m, &il) : 0;
            NSMutableArray *ps = [NSMutableArray array];
            for (uint32_t j = 0; j < pc && j < 12; j++) [ps addObject:i2tn(ix.mpt ? ix.mpt(m, j) : NULL)];
            uintptr_t a = i2mp(m);
            [ms addObject:@[@(x), a && b && a >= b ? @((unsigned long long)(a - b)) : @0, i2tn(i2.mret ? i2.mret(m) : NULL), ps, @(fl)]];
            BOOL gt = strncmp(x, "get_", 4) == 0 && pc == 0, st = strncmp(x, "set_", 4) == 0 && pc == 1;
            if ((gt || st) && !(fl & 0x10)) {
                int of = 0, sz = 0;
                int r = ixgd(m, &of, &sz);
                if (r == (gt ? 1 : 2)) [ac addObject:@[@(x + 4), @(of), @(sz), @(gt ? 1 : 2)]];
            }
        }
    }
    d[@"ml"] = ms;
    d[@"ac"] = ac;
    return d;
}
static inline NSArray * _Nonnull ixmt(const void *k) {
    NSMutableArray *o = [NSMutableArray array];
    void *it = NULL;
    const void *m;
    int n = 0;
    while (n++ < 8192 && (m = i2.cmth(k, &it))) {
        const char *x = i2.mnm(m);
        uintptr_t a = i2mp(m);
        if (x && a) [o addObject:@[@(x), @((unsigned long long)a)]];
    }
    return o;
}
static inline NSString * _Nonnull ixbn(void * _Nullable p) {
    if (!p) return @"null";
    const void *k = ixok(p);
    NSString *cn = k ? ixcn(k) : nil;
    if (!cn) return [NSString stringWithFormat:@"0x%lx", (unsigned long)p];
    if ([cn isEqualToString:@"System.String"]) {
        NSString *s = ixst(p);
        return s ? [NSString stringWithFormat:@"\"%@\"", s] : @"\"?\"";
    }
    if ([cn isEqualToString:@"System.Int32"]) { int32_t v; return hrd((const char *)p + 0x10, &v, 4) ? [NSString stringWithFormat:@"%d", v] : @"?"; }
    if ([cn isEqualToString:@"System.Int64"]) { int64_t v; return hrd((const char *)p + 0x10, &v, 8) ? [NSString stringWithFormat:@"%lld", v] : @"?"; }
    if ([cn isEqualToString:@"System.Single"]) { float v; return hrd((const char *)p + 0x10, &v, 4) ? [NSString stringWithFormat:@"%g", v] : @"?"; }
    if ([cn isEqualToString:@"System.Double"]) { double v; return hrd((const char *)p + 0x10, &v, 8) ? [NSString stringWithFormat:@"%g", v] : @"?"; }
    if ([cn isEqualToString:@"System.Boolean"]) { uint8_t v; return hrd((const char *)p + 0x10, &v, 1) ? (v ? @"true" : @"false") : @"?"; }
    if ([cn isEqualToString:@"UnityEngine.Vector3"]) { float v[3]; return hrd((const char *)p + 0x10, v, 12) ? [NSString stringWithFormat:@"(%g,%g,%g)", v[0], v[1], v[2]] : @"?"; }
    return [NSString stringWithFormat:@"0x%lx %@", (unsigned long)p, cn];
}
static inline NSString * _Nonnull ixba(void * _Nullable p) {
    if (!p) return @"null";
    uint64_t len = 0;
    if (!hrd((const char *)p + 0x18, &len, 8) || len > 64) return [NSString stringWithFormat:@"0x%lx", (unsigned long)p];
    NSMutableArray *a = [NSMutableArray array];
    for (uint64_t i = 0; i < len && i < 8; i++) {
        void *e = NULL;
        if (!hrd((const char *)p + 0x20 + i * 8, &e, 8)) break;
        [a addObject:ixbn(e)];
    }
    return [NSString stringWithFormat:@"[%@%@]", [a componentsJoinedByString:@", "], len > 8 ? @", ..." : @""];
}
static inline void * _Nullable ixlc(NSString *cfg, NSString *cl) {
    if (!ixld()) return NULL;
    NSRange r = [cfg rangeOfString:@"." options:NSBackwardsSearch];
    if (r.location != NSNotFound) {
        const void *wk = ixcl([cfg substringToIndex:r.location]);
        NSString *fn = [cfg substringFromIndex:r.location + 1];
        if (wk) {
            for (NSNumber *n in ixfi(wk, 4)) {
                void *w = (void *)(uintptr_t)n.unsignedLongLongValue;
                int of = 0;
                if (!ixrf(ixok(w), fn.UTF8String, &of, NULL)) continue;
                void *p = NULL;
                if (hrd((const char *)w + of, &p, 8) && p && ixok(p)) return p;
            }
        }
    }
    const void *ck = ixcl(cl);
    if (!ck) return NULL;
    NSArray *is = ixfi(ck, 32);
    for (NSNumber *n in is) {
        void *o = (void *)(uintptr_t)n.unsignedLongLongValue;
        void *pv = ixio(o, "get_photonView", 0, NULL, NULL);
        if (!pv) continue;
        void *mb = ixio(pv, "get_isMine", 0, NULL, NULL);
        uint8_t v = 0;
        if (ixbx(mb, &v, 1) && v) return o;
    }
    const void *cam = ixcl(@"UnityEngine.Camera");
    void *cm = cam ? ixiv(NULL, cam, "get_main", 0, NULL, NULL) : NULL;
    void *ct = cm ? ixio(cm, "get_transform", 0, NULL, NULL) : NULL;
    id cp = ct ? ixbf(ixio(ct, "get_position", 0, NULL, NULL), 3) : nil;
    if (!cp) return NULL;
    void *best = NULL;
    double bd = 1e9;
    for (NSNumber *n in is) {
        void *o = (void *)(uintptr_t)n.unsignedLongLongValue;
        void *tr = ixio(o, "get_transform", 0, NULL, NULL);
        id pp = tr ? ixbf(ixio(tr, "get_position", 0, NULL, NULL), 3) : nil;
        if (!pp) continue;
        double dx = [pp[0] doubleValue] - [cp[0] doubleValue], dy = [pp[1] doubleValue] - [cp[1] doubleValue], dz = [pp[2] doubleValue] - [cp[2] doubleValue];
        double d = dx * dx + dy * dy + dz * dz;
        if (d < bd) { bd = d; best = o; }
    }
    return bd < 25.0 ? best : NULL;
}
static inline BOOL ixlf(NSString *cn) {
    return [cn hasPrefix:@"UnityEngine."] || [cn hasPrefix:@"System."] || [cn hasPrefix:@"Photon."];
}
static double ixwd = 0;
static inline void ixw1(void *o, int dp, int mx, int *bud, NSString *path, NSMutableSet *seen, NSMutableArray *out, int par, int off, NSString *fn) {
    if ((*bud)-- <= 0 || dp > 8 || CFAbsoluteTimeGetCurrent() > ixwd) return;
    const void *k0 = ixok(o);
    NSString *cn = k0 ? ixcn(k0) : nil;
    if (!cn) return;
    NSNumber *ad = @((unsigned long long)(uintptr_t)o);
    if ([seen containsObject:ad]) return;
    [seen addObject:ad];
    int me = (int)out.count;
    [out addObject:@{@"p": [path stringByAppendingFormat:@" [%@]", cn], @"a": ad, @"c": cn, @"d": @(dp), @"o": @(off), @"f": fn, @"par": @(par)}];
    if (dp >= mx || ixlf(cn)) return;
    BOOL ln = [cn hasPrefix:@"System.Collections.Generic.List"];
    int pd = 0;
    for (const void *k = k0; k && pd < 24; k = i2.cpar(k), pd++) {
        void *it = NULL;
        const void *f;
        int n = 0;
        while (n++ < 4096 && (f = i2.cfld(k, &it))) {
            int fl = i2.ffl ? i2.ffl(f) : 0;
            if (fl & 0x50) continue;
            const void *t = i2.fty ? i2.fty(f) : NULL;
            int tt = (t && ix.tty) ? ix.tty(t) : 0;
            if (tt != 0x12 && tt != 0x1c && tt != 0x1d && tt != 0x14 && tt != 0x15) continue;
            if (tt == 0x1d || tt == 0x14) {
                const void *ec = i2.tcls ? i2.tcls(t) : NULL;
                if (!ec || (i2.cvt && i2.cvt(ec))) continue;
            }
            if (tt == 0x15) {
                const void *c = i2.tcls ? i2.tcls(t) : NULL;
                if (c && i2.cvt && i2.cvt(c)) continue;
            }
            int of = (int)i2.fof(f);
            void *p = NULL;
            if (!hrd((const char *)o + of, &p, 8) || !p || !ixpt(p)) continue;
            const char *fnm = i2.fnm(f);
            NSString *nm = fnm ? @(fnm) : @"?";
            if (tt == 0x1d || tt == 0x14) {
                uint64_t len = 0;
                if (!ixok(p) || !hrd((const char *)p + 0x18, &len, 8) || len > 4096) continue;
                NSString *ap = [NSString stringWithFormat:@"%@ -> +0x%x %@[%llu]", path, of, nm, len];
                for (uint64_t i = 0; i < len && i < 8; i++) {
                    void *e = NULL;
                    if (!hrd((const char *)p + 0x20 + i * 8, &e, 8) || !e) continue;
                    ixw1(e, dp + 1, mx, bud, [NSString stringWithFormat:@"%@[%llu]", ap, i], seen, out, me, of, [NSString stringWithFormat:@"%@[%llu]", nm, i]);
                }
                continue;
            }
            NSString *np = [NSString stringWithFormat:@"%@ -> +0x%x %@", path, of, nm];
            ixw1(p, dp + 1, mx, bud, np, seen, out, me, of, nm);
        }
    }
    (void)ln;
}
static inline NSArray * _Nonnull ixwk(void *o, int mx, int bud) {
    NSMutableArray *out = [NSMutableArray array];
    NSMutableSet *seen = [NSMutableSet set];
    const void *k = ixok(o);
    ixwd = CFAbsoluteTimeGetCurrent() + 1.5;
    ixw1(o, 0, mx, &bud, [NSString stringWithFormat:@"@0x%lx", (unsigned long)o], seen, out, -1, 0, @"");
    return out;
}
NS_ASSUME_NONNULL_END
#endif
