#ifndef CXB_
#define CXB_
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wnullability-completeness"
#import <Foundation/Foundation.h>
#import <CoreFoundation/CoreFoundation.h>
#import <os/lock.h>
#import <dlfcn.h>
#import <objc/runtime.h>
#import <objc/message.h>
#import <mach-o/dyld.h>
#import <mach-o/loader.h>
#import <mach-o/nlist.h>
#import <mach-o/getsect.h>
#if __has_feature(ptrauth_calls)
#import <ptrauth.h>
#endif
static inline uint64_t cxp(uint64_t v) {
#if __has_feature(ptrauth_calls)
    v = (uint64_t)ptrauth_strip((void *)v, ptrauth_key_asia);
#endif
    return v & 0x00007FFFFFFFFFFFULL;
}
static inline NSString * _Nonnull cxs(const char * _Nullable c) {
    if (!c) return @"";
    NSString *s = [NSString stringWithUTF8String:c];
    return s ?: @"";
}
static inline NSString * _Nonnull cxh(uint64_t v) {
    return [NSString stringWithFormat:@"0x%llx", (unsigned long long)v];
}
static inline NSString * _Nullable cxd(const char * _Nullable n) {
    if (!n || !n[0]) return nil;
    typedef char *(*dmf)(const char *, char *, size_t *, int *);
    static dmf f; static int done;
    if (!done) { done = 1; f = (dmf)dlsym(RTLD_DEFAULT, "__cxa_demangle"); }
    if (!f) return nil;
    int st = 0;
    char *r = f(n, NULL, NULL, &st);
    if (!r) return nil;
    NSString *o = st == 0 ? cxs(r) : nil;
    free(r);
    return o;
}
static inline unsigned long hsec(uint32_t idx, const char * _Nonnull seg, const char * _Nonnull sec) {
    const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(idx);
    if (!h || h->magic != MH_MAGIC_64) return 0;
    unsigned long sz = 0;
    return getsectiondata(h, seg, sec, &sz) ? sz : 0;
}
struct cxc { char seg[17]; char sec[17]; uint32_t fl; uint64_t ad; uint64_t sz; };
struct cxi {
    const struct mach_header_64 *h;
    intptr_t sl;
    uint64_t tv, ts;
    const struct nlist_64 *nl;
    const char *st;
    uint32_t ns, ss;
    struct cxc sc[96];
    int nc;
};
static inline BOOL cxl(uint32_t idx, struct cxi * _Nonnull o) {
    memset(o, 0, sizeof(*o));
    const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(idx);
    if (!h || h->magic != MH_MAGIC_64) return NO;
    o->h = h;
    o->sl = _dyld_get_image_vmaddr_slide(idx);
    uint64_t lv = 0, lf = 0;
    const struct symtab_command *sy = NULL;
    const uint8_t *p = (const uint8_t *)(h + 1);
    for (uint32_t i = 0; i < h->ncmds; i++) {
        const struct load_command *lc = (const struct load_command *)p;
        if (lc->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
            if (strncmp(sg->segname, "__TEXT", 16) == 0) { o->tv = sg->vmaddr; o->ts = sg->vmsize; }
            if (strncmp(sg->segname, "__LINKEDIT", 16) == 0) { lv = sg->vmaddr; lf = sg->fileoff; }
            const struct section_64 *s = (const struct section_64 *)(sg + 1);
            for (uint32_t j = 0; j < sg->nsects && o->nc < 96; j++) {
                struct cxc *c = &o->sc[o->nc++];
                memcpy(c->seg, s[j].segname, 16); c->seg[16] = 0;
                memcpy(c->sec, s[j].sectname, 16); c->sec[16] = 0;
                c->fl = s[j].flags; c->ad = s[j].addr; c->sz = s[j].size;
            }
        } else if (lc->cmd == LC_SYMTAB) {
            sy = (const struct symtab_command *)lc;
        }
        p += lc->cmdsize;
    }
    if (!sy || !lv || !sy->nsyms) return YES;
    const uint8_t *lb = (const uint8_t *)(lv + o->sl) - lf;
    o->nl = (const struct nlist_64 *)(lb + sy->symoff);
    o->st = (const char *)(lb + sy->stroff);
    o->ns = sy->nsyms;
    o->ss = sy->strsize;
    return YES;
}
static inline BOOL cxt(const struct cxi * _Nonnull o, int sc) {
    if (sc < 1 || sc > o->nc) return NO;
    const struct cxc *c = &o->sc[sc - 1];
    return (c->fl & (S_ATTR_PURE_INSTRUCTIONS | S_ATTR_SOME_INSTRUCTIONS)) != 0 || strcmp(c->sec, "__text") == 0;
}
static inline NSDictionary * _Nonnull hcxc(uint32_t idx) {
    struct cxi o;
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    if (!cxl(idx, &o) || !o.nl) { d[@"syms"] = @0; return d; }
    uint32_t df = 0, zz = 0, vt = 0, ti = 0, imp = 0, ex = 0, ff = 0;
    for (uint32_t i = 0; i < o.ns; i++) {
        if (o.nl[i].n_type & N_STAB) continue;
        if (o.nl[i].n_un.n_strx >= o.ss) continue;
        const char *nm = o.st + o.nl[i].n_un.n_strx;
        if ((o.nl[i].n_type & N_TYPE) == N_UNDF) {
            if (nm[0] == '_' && nm[1] == '_' && nm[2] == 'Z') imp++;
            if (strcmp(nm, "___gxx_personality_v0") == 0 || strcmp(nm, "___cxa_throw") == 0 || strncmp(nm, "__ZTVN10__cxxabiv", 17) == 0) ff++;
            continue;
        }
        if ((o.nl[i].n_type & N_TYPE) != N_SECT) continue;
        df++;
        if (o.nl[i].n_type & N_EXT) ex++;
        if (nm[0] == '_' && nm[1] == '_' && nm[2] == 'Z') {
            zz++;
            if (nm[3] == 'T' && nm[4] == 'V') vt++;
            if (nm[3] == 'T' && nm[4] == 'I') ti++;
        }
    }
    d[@"syms"] = @(o.ns); d[@"defined"] = @(df); d[@"exported"] = @(ex);
    d[@"cpp"] = @(zz); d[@"vtables"] = @(vt); d[@"typeinfos"] = @(ti);
    d[@"cppImports"] = @(imp); d[@"cppRuntime"] = @(ff);
    return d;
}
static inline NSString * _Nonnull hjus(uint32_t idx) {
    struct cxi o;
    if (!cxl(idx, &o) || !o.nl) return @"";
    static const char *nd[] = {"_JSEvaluateScript", "_JSGlobalContextCreate", "_JSGlobalContextCreateInGroup", "_JSContextGroupCreate",
                               "_JSObjectCallAsFunction", "_OBJC_CLASS_$_JSContext", "_OBJC_CLASS_$_JSValue"};
    NSMutableArray *o2 = [NSMutableArray array];
    for (uint32_t i = 0; i < o.ns; i++) {
        if ((o.nl[i].n_type & N_STAB) || (o.nl[i].n_type & N_TYPE) != N_UNDF || !(o.nl[i].n_type & N_EXT)) continue;
        if (o.nl[i].n_un.n_strx >= o.ss) continue;
        const char *nm = o.st + o.nl[i].n_un.n_strx;
        if (nm[0] != '_' || (nm[1] != 'J' && nm[1] != 'O')) continue;
        for (int k = 0; k < 7; k++) if (strcmp(nm, nd[k]) == 0) [o2 addObject:cxs(nd[k])];
    }
    return [o2 componentsJoinedByString:@","];
}
static inline NSString * _Nullable cxn(const void * _Nullable name) {
    if (!name) return nil;
    const char *n = (const char *)name;
    if (n[0] == '*') n++;
    return cxd(n) ?: cxs(n);
}
static inline NSArray * _Nonnull cxr(uint64_t ti, int dep) {
    NSMutableArray *o = [NSMutableArray array];
    static uint64_t sv, vv; static int done;
    if (!done) {
        done = 1;
        sv = (uint64_t)(uintptr_t)dlsym(RTLD_DEFAULT, "_ZTVN10__cxxabiv120__si_class_type_infoE");
        vv = (uint64_t)(uintptr_t)dlsym(RTLD_DEFAULT, "_ZTVN10__cxxabiv121__vmi_class_type_infoE");
    }
    if (!ti || dep > 12) return o;
    uint64_t w[3];
    if (!hrd((const void *)(uintptr_t)ti, w, 24)) return o;
    uint64_t vp = cxp(w[0]);
    if (sv && vp == sv + 16) {
        uint64_t b = cxp(w[2]);
        uint64_t bw[2];
        if (b && hrd((const void *)(uintptr_t)b, bw, 16)) {
            NSString *n = cxn((const void *)(uintptr_t)cxp(bw[1]));
            if (n.length) [o addObject:@{@"name": n, @"base": cxr(b, dep + 1)}];
        }
    } else if (vv && vp == vv + 16) {
        uint32_t hd[2];
        if (hrd((const char *)(uintptr_t)ti + 16, hd, 8) && hd[1] < 64) {
            for (uint32_t i = 0; i < hd[1]; i++) {
                uint64_t be[2];
                if (!hrd((const char *)(uintptr_t)ti + 24 + i * 16, be, 16)) break;
                uint64_t b = cxp(be[0]);
                uint64_t bw[2];
                if (b && hrd((const void *)(uintptr_t)b, bw, 16)) {
                    NSString *n = cxn((const void *)(uintptr_t)cxp(bw[1]));
                    if (n.length) [o addObject:@{@"name": n, @"base": cxr(b, dep + 1), @"virtual": @((be[1] & 1) != 0)}];
                }
            }
        }
    }
    return o;
}
static inline NSString * _Nullable cxtn(uint64_t ti) {
    uint64_t w[2];
    if (!ti || !hrd((const void *)(uintptr_t)ti, w, 16)) return nil;
    return cxn((const void *)(uintptr_t)cxp(w[1]));
}
static inline NSDictionary * _Nonnull cxv(uint64_t va, uint64_t sz, intptr_t sl, uint32_t maxe) {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    uint64_t ad = va + (uint64_t)sl;
    d[@"addr"] = cxh(ad);
    d[@"size"] = @(sz);
    uint64_t hd[2];
    if (!hrd((const void *)(uintptr_t)ad, hd, 16)) return d;
    uint64_t ti = cxp(hd[1]);
    NSString *tn = cxtn(ti);
    if (tn) { d[@"typeinfo"] = tn; d[@"bases"] = cxr(ti, 0); }
    NSMutableArray *es = [NSMutableArray array];
    uint64_t n = sz / 8;
    if (n > maxe + 2) n = maxe + 2;
    for (uint64_t i = 2; i < n; i++) {
        uint64_t w;
        if (!hrd((const char *)(uintptr_t)ad + i * 8, &w, 8)) break;
        uint64_t f = cxp(w);
        if (f < 0x100000000ULL) continue;
        Dl_info di;
        if (!dladdr((const void *)(uintptr_t)f, &di) || !di.dli_fbase) continue;
        NSMutableDictionary *e = [NSMutableDictionary dictionaryWithCapacity:4];
        e[@"slot"] = @(i - 2);
        e[@"off"] = cxh(f - (uint64_t)(uintptr_t)di.dli_fbase);
        if (di.dli_fname) e[@"image"] = [cxs(di.dli_fname) lastPathComponent];
        if (di.dli_sname && (uint64_t)(uintptr_t)di.dli_saddr == f) {
            NSString *dm = cxd(di.dli_sname);
            e[@"name"] = dm ?: cxs(di.dli_sname);
            if ([e[@"name"] hasPrefix:@"typeinfo for "]) continue;
        }
        [es addObject:e];
    }
    d[@"entries"] = es;
    return d;
}
static inline void cxcm(NSString * _Nonnull dm, NSString * _Nullable * _Nonnull cl, NSString * _Nullable * _Nonnull me) {
    *cl = nil; *me = nil;
    NSUInteger e = dm.length;
    NSRange r = [dm rangeOfString:@")" options:NSBackwardsSearch];
    if (r.location == NSNotFound) return;
    e = r.location;
    int dp = 0;
    NSUInteger o = NSNotFound;
    for (NSUInteger i = e + 1; i-- > 0;) {
        unichar c = [dm characterAtIndex:i];
        if (c == ')') dp++;
        else if (c == '(') { dp--; if (dp == 0) { o = i; break; } }
    }
    if (o == NSNotFound || o == 0) return;
    NSString *hd = [dm substringToIndex:o];
    int an = 0;
    NSUInteger sp = NSNotFound, sep = NSNotFound;
    for (NSUInteger i = hd.length; i-- > 0;) {
        unichar c = [hd characterAtIndex:i];
        if (c == '>') an++;
        else if (c == '<') an--;
        else if (an == 0 && c == ':' && i > 0 && [hd characterAtIndex:i - 1] == ':' && sep == NSNotFound) sep = i - 1;
        else if (an == 0 && c == ' ' && sp == NSNotFound && sep == NSNotFound) {
            if (i >= 8 && [[hd substringWithRange:NSMakeRange(i - 8, 8)] isEqualToString:@"operator"]) continue;
            sp = i;
        }
    }
    if (sep == NSNotFound) { *me = sp == NSNotFound ? hd : [hd substringFromIndex:sp + 1]; return; }
    NSString *c = [hd substringToIndex:sep];
    NSRange cs = [c rangeOfString:@" " options:NSBackwardsSearch];
    int a2 = 0;
    for (NSUInteger i = c.length; i-- > 0;) {
        unichar ch = [c characterAtIndex:i];
        if (ch == '>') a2++; else if (ch == '<') a2--;
        else if (a2 == 0 && ch == ' ') { cs = NSMakeRange(i, 1); break; }
    }
    if (cs.location != NSNotFound && cs.location < c.length) c = [c substringFromIndex:cs.location + 1];
    *cl = c;
    *me = [hd substringFromIndex:sep + 2];
}
struct cxy { uint64_t v; uint32_t x; uint16_t sc; uint8_t ex; };
static inline int cxq(const void * _Nonnull a, const void * _Nonnull b) {
    const struct cxy *p = a, *q = b;
    if (p->v < q->v) return -1;
    return p->v > q->v;
}
static inline NSDictionary * _Nonnull hcxa(uint32_t idx, uint32_t lim, uint32_t ccap, uint32_t fcap, uint32_t gcap) {
    NSMutableDictionary *r = [NSMutableDictionary dictionary];
    struct cxi o;
    if (!cxl(idx, &o) || !o.nl) { r[@"symbols"] = @0; return r; }
    if (lim > o.ns) lim = o.ns;
    struct cxy *a = (struct cxy *)malloc(sizeof(struct cxy) * (lim + 1));
    if (!a) return r;
    uint32_t n = 0, nz = 0, nc = 0, nobj = 0;
    for (uint32_t i = 0; i < o.ns && n < lim; i++) {
        if (o.nl[i].n_type & N_STAB) continue;
        if ((o.nl[i].n_type & N_TYPE) != N_SECT) continue;
        if (o.nl[i].n_un.n_strx >= o.ss) continue;
        const char *nm = o.st + o.nl[i].n_un.n_strx;
        if (!nm[0]) continue;
        a[n].v = o.nl[i].n_value; a[n].x = o.nl[i].n_un.n_strx; a[n].sc = o.nl[i].n_sect; a[n].ex = (o.nl[i].n_type & N_EXT) != 0;
        n++;
    }
    qsort(a, n, sizeof(struct cxy), cxq);
    NSMutableDictionary *cls = [NSMutableDictionary dictionary];
    NSMutableArray *fns = [NSMutableArray array], *gls = [NSMutableArray array];
    NSMutableDictionary *vts = [NSMutableDictionary dictionary], *tis = [NSMutableDictionary dictionary];
    uint32_t nfn = 0, ngl = 0;
    for (uint32_t i = 0; i < n; i++) {
        @autoreleasepool {
            const char *nm = o.st + a[i].x;
            uint64_t sz = 0;
            for (uint32_t j = i + 1; j < n; j++) if (a[j].v > a[i].v) { sz = a[j].v - a[i].v; break; }
            if (a[i].sc >= 1 && a[i].sc <= o.nc) {
                uint64_t se = o.sc[a[i].sc - 1].ad + o.sc[a[i].sc - 1].sz;
                if (!sz || a[i].v + sz > se) sz = se > a[i].v ? se - a[i].v : 0;
            }
            if (nm[0] == '_' && nm[1] == 'O' && nm[2] == 'B') nobj++;
            if (nm[0] == '_' && nm[1] == '_' && nm[2] == 'Z') {
                nz++;
                if (nm[3] == 'T' && nm[4] == 'V') {
                    NSString *dm = cxd(nm + 1) ?: cxs(nm);
                    if (dm.length > 11 && [dm hasPrefix:@"vtable for "]) dm = [dm substringFromIndex:11];
                    if (vts.count < ccap) vts[dm] = @[@(a[i].v), @(sz)];
                    continue;
                }
                if (nm[3] == 'T' && nm[4] == 'I') {
                    NSString *dm = cxd(nm + 1) ?: cxs(nm);
                    if (dm.length > 12 && [dm hasPrefix:@"typeinfo for "]) dm = [dm substringFromIndex:13];
                    if (tis.count < ccap) tis[dm] = @(a[i].v);
                    continue;
                }
                if (nm[3] == 'T' && (nm[4] == 'S' || nm[4] == 'T' || nm[4] == 'h' || nm[4] == 'v')) continue;
                NSString *dm = cxd(nm + 1);
                BOOL tx = cxt(&o, a[i].sc);
                if (!dm) dm = cxs(nm);
                NSString *cl, *me;
                if (tx) cxcm(dm, &cl, &me);
                else { cl = nil; me = nil; }
                if (!tx) {
                    if (ngl++ < gcap) [gls addObject:@{@"name": dm, @"off": cxh(a[i].v - o.tv), @"size": @(sz), @"ext": @(a[i].ex)}];
                } else if (cl.length && me.length) {
                    NSMutableDictionary *c = cls[cl];
                    if (!c) {
                        if (cls.count >= ccap) continue;
                        c = [NSMutableDictionary dictionaryWithObjectsAndKeys:[NSMutableArray array], @"methods", @0, @"methodCount", nil];
                        cls[cl] = c;
                    }
                    c[@"methodCount"] = @([c[@"methodCount"] intValue] + 1);
                    NSMutableArray *ms = c[@"methods"];
                    if (ms.count < 80) [ms addObject:@{@"name": me, @"off": cxh(a[i].v - o.tv), @"size": @(sz)}];
                } else {
                    if (nfn++ < fcap) [fns addObject:@{@"name": dm, @"off": cxh(a[i].v - o.tv), @"size": @(sz), @"ext": @(a[i].ex)}];
                }
            } else {
                nc++;
                if (cxt(&o, a[i].sc)) {
                    if (nfn++ < fcap) [fns addObject:@{@"name": cxs(nm[0] == '_' ? nm + 1 : nm), @"off": cxh(a[i].v - o.tv), @"size": @(sz), @"ext": @(a[i].ex)}];
                } else if (a[i].ex) {
                    if (ngl++ < gcap) [gls addObject:@{@"name": cxs(nm[0] == '_' ? nm + 1 : nm), @"off": cxh(a[i].v - o.tv), @"size": @(sz), @"ext": @YES}];
                }
            }
        }
    }
    free(a);
    NSMutableArray *out = [NSMutableArray array];
    NSMutableSet *ks = [NSMutableSet setWithArray:cls.allKeys];
    [ks addObjectsFromArray:vts.allKeys];
    [ks addObjectsFromArray:tis.allKeys];
    for (NSString *k in [[ks allObjects] sortedArrayUsingSelector:@selector(compare:)]) {
        if (out.count >= ccap) break;
        NSMutableDictionary *c = cls[k] ? [cls[k] mutableCopy] : [NSMutableDictionary dictionaryWithObjectsAndKeys:@[], @"methods", @0, @"methodCount", nil];
        c[@"name"] = k;
        NSArray *v = vts[k];
        if (v) {
            NSDictionary *vd = cxv([v[0] unsignedLongLongValue], [v[1] unsignedLongLongValue], o.sl, 256);
            c[@"vtable"] = vd;
            if (vd[@"bases"]) c[@"bases"] = vd[@"bases"];
        }
        NSNumber *t = tis[k];
        if (t) {
            c[@"typeinfoOff"] = cxh([t unsignedLongLongValue] - o.tv);
            if (!c[@"bases"]) {
                NSArray *b = cxr([t unsignedLongLongValue] + (uint64_t)o.sl, 0);
                if (b.count) c[@"bases"] = b;
            }
        }
        [out addObject:c];
    }
    r[@"symbols"] = @(n);
    r[@"cppSymbols"] = @(nz);
    r[@"cSymbols"] = @(nc);
    r[@"objcSymbols"] = @(nobj);
    r[@"classCount"] = @(cls.count + vts.count);
    r[@"vtableCount"] = @(vts.count);
    r[@"typeinfoCount"] = @(tis.count);
    r[@"functionCount"] = @(nfn);
    r[@"globalCount"] = @(ngl);
    r[@"classes"] = out;
    r[@"functions"] = fns;
    r[@"globals"] = gls;
    return r;
}
static inline NSDictionary * _Nonnull hsyz(uint32_t idx, const char * _Nonnull want) {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    struct cxi o;
    if (!cxl(idx, &o) || !o.nl) return d;
    uint64_t v = 0; int sc = 0, ok = 0;
    for (uint32_t i = 0; i < o.ns; i++) {
        if ((o.nl[i].n_type & N_STAB) || (o.nl[i].n_type & N_TYPE) != N_SECT) continue;
        if (o.nl[i].n_un.n_strx >= o.ss) continue;
        if (strcmp(o.st + o.nl[i].n_un.n_strx, want) == 0) { v = o.nl[i].n_value; sc = o.nl[i].n_sect; ok = 1; break; }
    }
    if (!ok) return d;
    uint64_t nx = 0;
    for (uint32_t i = 0; i < o.ns; i++) {
        if ((o.nl[i].n_type & N_STAB) || (o.nl[i].n_type & N_TYPE) != N_SECT) continue;
        if (o.nl[i].n_sect != sc || o.nl[i].n_value <= v) continue;
        if (!nx || o.nl[i].n_value < nx) nx = o.nl[i].n_value;
    }
    if (sc >= 1 && sc <= o.nc) {
        uint64_t se = o.sc[sc - 1].ad + o.sc[sc - 1].sz;
        if (!nx || nx > se) nx = se;
    }
    d[@"addr"] = cxh(v + (uint64_t)o.sl);
    d[@"off"] = cxh(v - o.tv);
    d[@"size"] = @(nx > v ? nx - v : 0);
    d[@"section"] = [NSString stringWithFormat:@"%s,%s", o.sc[sc - 1].seg, o.sc[sc - 1].sec];
    return d;
}
struct hjs {
    int ok, hk, ms;
    const void *(*oev)(const void *, const void *, const void *, const void *, int, const void **);
    const void *(*ocf)(const void *, const void *, const void *, size_t, const void *const *, const void **);
    CFStringRef (*scf)(CFAllocatorRef, const void *);
    size_t (*sgl)(const void *);
    const uint16_t *(*sgc)(const void *);
    const void *(*cgl)(const void *);
    const void *(*gcr)(const void *);
    const void *(*cgo)(const void *);
    const void *(*cpn)(const void *, const void *);
    size_t (*pnc)(const void *);
    const void *(*pna)(const void *, size_t);
    void (*pnr)(const void *);
    void (*sre)(const void *);
    const void *(*scu)(const char *);
    const void *(*gpr)(const void *, const void *, const void *, const void **);
    const void *(*vts)(const void *, const void *, const void **);
    unsigned long ne, nc;
    const void *cx[8];
    int ncx;
    const void *fn[512];
    int nf;
    NSMutableArray *lg;
    NSMutableArray *fl;
    os_unfair_lock lk;
};
static inline struct hjs * _Nonnull hjg(void) {
    static struct hjs s = { .lk = OS_UNFAIR_LOCK_INIT };
    return &s;
}
static inline void hjr(const void *c, const void *scr, const void *url, int ln) {
    struct hjs *j = hjg();
    @autoreleasepool {
        NSString *su = nil, *hd = nil;
        size_t len = 0;
        if (url && j->scf) su = (__bridge_transfer NSString *)j->scf(NULL, url);
        if (scr && j->sgl) {
            len = j->sgl(scr);
            const uint16_t *ch = j->sgc ? j->sgc(scr) : NULL;
            if (ch) hd = [NSString stringWithCharacters:(const unichar *)ch length:MIN(len, (size_t)200)];
        }
        const void *g = (c && j->cgl) ? j->cgl(c) : NULL;
        os_unfair_lock_lock(&j->lk);
        j->ne++;
        if (g) {
            int have = 0;
            for (int i = 0; i < j->ncx; i++) if (j->cx[i] == g) have = 1;
            if (!have && j->ncx < 8) { if (j->gcr) j->gcr(g); j->cx[j->ncx++] = g; }
        }
        if (j->lg.count < 300) {
            NSMutableDictionary *e = [NSMutableDictionary dictionary];
            e[@"url"] = su ?: @"";
            e[@"length"] = @(len);
            e[@"line"] = @(ln);
            e[@"ctx"] = cxh((uint64_t)(uintptr_t)g);
            if (hd) e[@"head"] = hd;
            [j->lg addObject:e];
        }
        os_unfair_lock_unlock(&j->lk);
    }
}
static const void *hjev(const void *c, const void *s, const void *t, const void *u, int l, const void **e) {
    struct hjs *j = hjg();
    hjr(c, s, u, l);
    return j->oev(c, s, t, u, l, e);
}
static const void *hjcf(const void *c, const void *f, const void *t, size_t n, const void *const *a, const void **e) {
    struct hjs *j = hjg();
    __atomic_fetch_add(&j->nc, 1, __ATOMIC_RELAXED);
    if (f && j->nf < 512) {
        int have = 0;
        os_unfair_lock_lock(&j->lk);
        for (int i = 0; i < j->nf; i++) if (j->fn[i] == f) { have = 1; break; }
        if (!have && j->nf < 512) j->fn[j->nf++] = f;
        os_unfair_lock_unlock(&j->lk);
        if (!have && j->gpr && j->scu && j->vts && j->scf) {
            @autoreleasepool {
                const void *nm = j->scu("name");
                const void *ex = NULL;
                const void *v = nm ? j->gpr(c, f, nm, &ex) : NULL;
                if (nm && j->sre) j->sre(nm);
                if (v && !ex) {
                    const void *sv = j->vts(c, v, &ex);
                    if (sv && !ex) {
                        NSString *s = (__bridge_transfer NSString *)j->scf(NULL, sv);
                        if (j->sre) j->sre(sv);
                        if (s.length) {
                            os_unfair_lock_lock(&j->lk);
                            if (j->fl.count < 400) [j->fl addObject:s];
                            os_unfair_lock_unlock(&j->lk);
                        }
                    }
                }
            }
        }
    }
    return j->ocf(c, f, t, n, a, e);
}
static inline NSDictionary * _Nonnull hjin(void) {
    struct hjs *j = hjg();
    if (!j->lg) { j->lg = [NSMutableArray array]; j->fl = [NSMutableArray array]; }
    if (j->hk) return @{@"installed": @YES, @"substrate": @(j->ms != 0)};
    void *h = NULL;
    for (uint32_t i = 0; i < _dyld_image_count() && !h; i++) {
        const char *n = _dyld_get_image_name(i);
        if (n && strstr(n, "JavaScriptCore.framework/JavaScriptCore")) h = dlopen(n, RTLD_NOLOAD | RTLD_LAZY);
    }
    if (!h) return @{@"installed": @NO, @"reason": @"JavaScriptCore not loaded"};
#define HJ(f, n) j->f = (__typeof__(j->f))dlsym(h, n)
    HJ(scf, "JSStringCopyCFString"); HJ(sgl, "JSStringGetLength"); HJ(sgc, "JSStringGetCharactersPtr");
    HJ(cgl, "JSContextGetGlobalContext"); HJ(gcr, "JSGlobalContextRetain"); HJ(cgo, "JSContextGetGlobalObject");
    HJ(cpn, "JSObjectCopyPropertyNames"); HJ(pnc, "JSPropertyNameArrayGetCount"); HJ(pna, "JSPropertyNameArrayGetNameAtIndex");
    HJ(pnr, "JSPropertyNameArrayRelease"); HJ(sre, "JSStringRelease"); HJ(scu, "JSStringCreateWithUTF8CString");
    HJ(gpr, "JSObjectGetProperty"); HJ(vts, "JSValueToStringCopy");
    j->ok = 1;
    typedef void (*msf)(void *, void *, void **);
    msf ms = (msf)dlsym(RTLD_DEFAULT, "MSHookFunction");
    void *ev = dlsym(h, "JSEvaluateScript"), *cf = dlsym(h, "JSObjectCallAsFunction");
    if (!ms || !ev || !cf) return @{@"installed": @NO, @"substrate": @(ms != NULL), @"reason": ms ? @"JSC symbols missing" : @"MSHookFunction unavailable"};
    j->ms = 1;
    ms(ev, (void *)hjev, (void **)&j->oev);
    ms(cf, (void *)hjcf, (void **)&j->ocf);
    j->hk = (j->oev && j->ocf) ? 1 : 0;
    return @{@"installed": @(j->hk != 0), @"substrate": @YES};
}
static inline NSDictionary * _Nonnull hjsd(void) {
    struct hjs *j = hjg();
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    d[@"hooked"] = @(j->hk != 0);
    d[@"substrate"] = @(j->ms != 0);
    if (!j->lg) return d;
    os_unfair_lock_lock(&j->lk);
    d[@"evaluateScriptCalls"] = @(j->ne);
    d[@"callAsFunctionCalls"] = @(j->nc);
    d[@"scripts"] = [j->lg copy];
    d[@"functionNames"] = [j->fl copy];
    int n = j->ncx;
    const void *cx[8];
    memcpy(cx, j->cx, sizeof(cx));
    os_unfair_lock_unlock(&j->lk);
    NSMutableArray *cs = [NSMutableArray array];
    for (int i = 0; i < n; i++) {
        NSMutableArray *nm = [NSMutableArray array];
        if (j->cgo && j->cpn && j->pnc && j->pna && j->scf) {
            const void *g = j->cgo(cx[i]);
            const void *pa = g ? j->cpn(cx[i], g) : NULL;
            if (pa) {
                size_t k = j->pnc(pa);
                for (size_t q = 0; q < k && q < 1500; q++) {
                    const void *s = j->pna(pa, q);
                    if (!s) continue;
                    NSString *x = (__bridge_transfer NSString *)j->scf(NULL, s);
                    if (x) [nm addObject:x];
                }
                if (j->pnr) j->pnr(pa);
            }
        }
        [cs addObject:@{@"ctx": cxh((uint64_t)(uintptr_t)cx[i]), @"globalCount": @(nm.count), @"globals": [nm sortedArrayUsingSelector:@selector(compare:)]}];
    }
    d[@"contexts"] = cs;
    return d;
}
struct hrmi { const char *js; const char *oc; BOOL sy; };
static inline NSArray * _Nonnull hrnm(void) {
    NSMutableArray *out = [NSMutableArray array];
    Protocol *pr = objc_getProtocol("RCTBridgeModule");
    Protocol *tp = objc_getProtocol("RCTTurboModule");
    if (!pr) return out;
    int tot = objc_getClassList(NULL, 0);
    if (tot <= 0) return out;
    Class *buf = (Class *)malloc(sizeof(Class) * tot);
    if (!buf) return out;
    int cnt = MIN(objc_getClassList(buf, tot), tot);
    SEL msel = sel_registerName("moduleName");
    for (int i = 0; i < cnt; i++) {
        Class cls = buf[i];
        const char *cn = class_getName(cls);
        if (!cn || !hsfn(cn)) continue;
        if (strncmp(cn, "NSKVONotifying_", 15) == 0 || strncmp(cn, "_", 1) == 0) continue;
        if (!hcin(cls) || !class_conformsToProtocol(cls, pr)) continue;
        @autoreleasepool {
            NSMutableDictionary *d = [NSMutableDictionary dictionary];
            d[@"class"] = cxs(cn);
            const char *im = class_getImageName(cls);
            if (im) d[@"image"] = [cxs(im) lastPathComponent];
            NSString *mn = nil;
            if (class_getClassMethod(cls, msel)) {
                @try {
                    id v = ((id (*)(Class, SEL))objc_msgSend)(cls, msel);
                    if ([v isKindOfClass:NSString.class]) mn = v;
                } @catch (...) {}
            }
            if (!mn.length) { mn = cxs(cn); if ([mn hasPrefix:@"RCT"]) mn = [mn substringFromIndex:3]; }
            d[@"name"] = mn;
            d[@"turbo"] = @(tp && class_conformsToProtocol(cls, tp));
            NSMutableArray *ms = [NSMutableArray array];
            unsigned int mc = 0;
            Method *ml = class_copyMethodList(object_getClass(cls), &mc);
            for (unsigned int k = 0; k < mc && ms.count < 400; k++) {
                const char *sn = sel_getName(method_getName(ml[k]));
                if (strncmp(sn, "__rct_export__", 14) != 0) continue;
                typedef const void *(*rf)(Class, SEL);
                const void *mi = ((rf)method_getImplementation(ml[k]))(cls, method_getName(ml[k]));
                struct hrmi t;
                if (!mi || !hrd(mi, &t, sizeof(t))) continue;
                NSString *js = hrds(t.js, 200) ?: @"", *oc = hrds(t.oc, 300) ?: @"";
                if (!js.length) { NSRange cr = [oc rangeOfString:@":"]; js = cr.location == NSNotFound ? oc : [oc substringToIndex:cr.location]; }
                [ms addObject:@{@"js": js, @"objc": oc, @"sync": @(t.sy != 0)}];
            }
            if (ml) free(ml);
            d[@"methods"] = ms;
            [out addObject:d];
        }
    }
    free(buf);
    return [out sortedArrayUsingComparator:^NSComparisonResult(NSDictionary *a, NSDictionary *b) { return [a[@"name"] compare:b[@"name"]]; }];
}
struct hmo {
    int ok, rdy;
    void *h;
    char img[1024];
    const void *(*root)(void);
    const void *(*dget)(void);
    void *(*tatt)(const void *);
    void (*tdet)(void *);
    void (*afe)(void (*)(void *, void *), void *);
    const void *(*aimg)(const void *);
    const char *(*inm)(const void *);
    int (*rows)(const void *, int);
    const void *(*cget)(const void *, uint32_t);
    const char *(*cnm)(const void *);
    const char *(*cns)(const void *);
    const void *(*cpar)(const void *);
    const void *(*cmth)(const void *, void **);
    const void *(*cfld)(const void *, void **);
    const void *(*cifs)(const void *, void **);
    const char *(*mnm)(const void *);
    const void *(*msig)(const void *);
    uint32_t (*spc)(const void *);
    uint32_t (*mflg)(const void *, uint32_t *);
    uint32_t (*mtok)(const void *);
    const char *(*fnm)(const void *);
    uint32_t (*fof)(const void *);
    uint32_t (*ffl)(const void *);
    const void *as[2048];
    int na;
};
static inline struct hmo * _Nonnull hmg(void) {
    static struct hmo s;
    return &s;
}
static void hmcb(void *a, void *u) {
    struct hmo *m = hmg();
    if (m->na < 2048) m->as[m->na++] = a;
}
static inline BOOL hmld(void) {
    struct hmo *m = hmg();
    if (m->ok) return m->rdy != 0;
    m->ok = 1;
    for (uint32_t i = 0; i < _dyld_image_count() && !m->h; i++) {
        const char *n = _dyld_get_image_name(i);
        if (!n || !(strstr(n, "libmonosgen") || strstr(n, "libmono-") || strstr(n, "libxamarin"))) continue;
        void *x = dlopen(n, RTLD_NOLOAD | RTLD_LAZY);
        if (x && dlsym(x, "mono_get_root_domain")) { m->h = x; strlcpy(m->img, n, sizeof(m->img)); }
    }
    if (!m->h && dlsym(RTLD_DEFAULT, "mono_get_root_domain")) strlcpy(m->img, "<main executable or static>", sizeof(m->img));
#define HM(f, n) m->f = (__typeof__(m->f))(m->h ? dlsym(m->h, n) : dlsym(RTLD_DEFAULT, n))
    HM(root, "mono_get_root_domain"); HM(dget, "mono_domain_get"); HM(tatt, "mono_thread_attach"); HM(tdet, "mono_thread_detach");
    HM(afe, "mono_assembly_foreach"); HM(aimg, "mono_assembly_get_image"); HM(inm, "mono_image_get_name");
    HM(rows, "mono_image_get_table_rows"); HM(cget, "mono_class_get"); HM(cnm, "mono_class_get_name");
    HM(cns, "mono_class_get_namespace"); HM(cpar, "mono_class_get_parent"); HM(cmth, "mono_class_get_methods");
    HM(cfld, "mono_class_get_fields"); HM(cifs, "mono_class_get_interfaces"); HM(mnm, "mono_method_get_name");
    HM(msig, "mono_method_signature"); HM(spc, "mono_signature_get_param_count"); HM(mflg, "mono_method_get_flags");
    HM(mtok, "mono_method_get_token"); HM(fnm, "mono_field_get_name"); HM(fof, "mono_field_get_offset");
    HM(ffl, "mono_field_get_flags");
    m->rdy = m->root && m->tatt && m->afe && m->aimg && m->inm && m->rows && m->cget && m->cnm && m->cns && m->cmth && m->mnm;
    return m->rdy != 0;
}
static inline NSDictionary * _Nonnull hmif(void) {
    struct hmo *m = hmg();
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    if (!m->ok) return d;
    d[@"image"] = cxs(m->img);
    d[@"apiReady"] = @(m->rdy != 0);
    NSMutableArray *ms = [NSMutableArray array];
#define HMM(f, n) if (!m->f) [ms addObject:@n]
    HMM(root, "mono_get_root_domain"); HMM(tatt, "mono_thread_attach"); HMM(afe, "mono_assembly_foreach");
    HMM(aimg, "mono_assembly_get_image"); HMM(inm, "mono_image_get_name"); HMM(rows, "mono_image_get_table_rows");
    HMM(cget, "mono_class_get"); HMM(cnm, "mono_class_get_name"); HMM(cns, "mono_class_get_namespace");
    HMM(cmth, "mono_class_get_methods"); HMM(mnm, "mono_method_get_name");
    d[@"missing"] = ms;
    return d;
}
static inline void * _Nullable hmat(void) {
    struct hmo *m = hmg();
    if (!m->rdy) return NULL;
    const void *dm = m->root();
    return dm ? m->tatt(dm) : NULL;
}
static inline void hmdt(void * _Nullable t) {
    struct hmo *m = hmg();
    if (t && m->tdet) m->tdet(t);
}
static inline NSArray * _Nonnull hmas(void) {
    struct hmo *m = hmg();
    NSMutableArray *out = [NSMutableArray array];
    if (!m->rdy) return out;
    m->na = 0;
    m->afe(hmcb, NULL);
    for (int i = 0; i < m->na; i++) {
        const void *im = m->aimg(m->as[i]);
        if (!im) continue;
        [out addObject:@{@"name": cxs(m->inm(im)), @"img": @((unsigned long long)(uintptr_t)im)}];
    }
    return out;
}
static inline NSInteger hmic(const void * _Nonnull im) {
    struct hmo *m = hmg();
    return m->rdy ? m->rows(im, 2) : 0;
}
static inline NSDictionary * _Nullable hmcd(const void * _Nonnull im, uint32_t row) {
    struct hmo *m = hmg();
    const void *k = m->cget(im, 0x02000000u | row);
    if (!k) return nil;
    NSMutableDictionary *d = [NSMutableDictionary dictionaryWithCapacity:8];
    d[@"namespace"] = cxs(m->cns(k));
    d[@"name"] = cxs(m->cnm(k));
    const void *pa = m->cpar ? m->cpar(k) : NULL;
    if (pa) {
        NSString *ns = cxs(m->cns(pa)), *nm = cxs(m->cnm(pa));
        d[@"parent"] = ns.length ? [NSString stringWithFormat:@"%@.%@", ns, nm] : nm;
    }
    NSMutableArray *ifs = [NSMutableArray array];
    if (m->cifs) {
        void *it = NULL; const void *x; int n = 0;
        while (n++ < 128 && (x = m->cifs(k, &it))) {
            NSString *ns = cxs(m->cns(x)), *nm = cxs(m->cnm(x));
            [ifs addObject:ns.length ? [NSString stringWithFormat:@"%@.%@", ns, nm] : nm];
        }
    }
    d[@"interfaces"] = ifs;
    NSMutableArray *fs = [NSMutableArray array];
    if (m->cfld && m->fnm) {
        void *it = NULL; const void *f; int n = 0;
        while (n++ < 2048 && (f = m->cfld(k, &it))) {
            NSMutableDictionary *e = [NSMutableDictionary dictionaryWithCapacity:3];
            e[@"name"] = cxs(m->fnm(f));
            if (m->fof) e[@"offset"] = @(m->fof(f));
            if (m->ffl) { uint32_t fl = m->ffl(f); if (fl & 0x10) e[@"static"] = @YES; }
            [fs addObject:e];
        }
    }
    d[@"fields"] = fs;
    NSMutableArray *ms = [NSMutableArray array];
    {
        void *it = NULL; const void *me; int n = 0;
        while (n++ < 4096 && (me = m->cmth(k, &it))) {
            NSMutableDictionary *e = [NSMutableDictionary dictionaryWithCapacity:5];
            e[@"name"] = cxs(m->mnm(me));
            if (m->msig && m->spc) { const void *sg = m->msig(me); if (sg) e[@"params"] = @(m->spc(sg)); }
            if (m->mflg) { uint32_t il = 0; uint32_t fl = m->mflg(me, &il); if (fl & 0x10) e[@"static"] = @YES; if (fl & 0x400) e[@"abstract"] = @YES; }
            if (m->mtok) e[@"token"] = cxh(m->mtok(me));
            [ms addObject:e];
        }
    }
    d[@"methods"] = ms;
    d[@"nf"] = @(fs.count);
    d[@"nm"] = @(ms.count);
    return d;
}
#pragma clang diagnostic pop
#endif
