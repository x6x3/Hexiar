#ifndef VAB_
#define VAB_
#import <mach/mach.h>
#import <mach/vm_region.h>
#import <math.h>
#ifndef LC_DYLD_CHAINED_FIXUPS
#define LC_DYLD_CHAINED_FIXUPS 0x80000034
#endif
struct vcs { char sg[17]; char sc[17]; uint32_t fl, r1, r2; uint64_t ad, sz; };
struct vi {
    const struct mach_header_64 *h;
    intptr_t sl;
    const uint8_t *lb;
    const struct nlist_64 *nl;
    uint32_t ns, ss;
    const char *st;
    const struct dysymtab_command *ds;
    const struct linkedit_data_command *fs, *cf;
    const struct dyld_info_command *di;
    const struct encryption_info_command_64 *en;
    const struct segment_command_64 *sg[48];
    int nsg;
    const char *dl[192];
    int ndl;
    struct vcs sc[192];
    int nc;
    uint64_t xa, xs;
};
struct vsm { uint64_t a; uint32_t x; };
static int vab = 0;
static inline void vbud(int n) { vab = n; }
static inline NSString * _Nonnull va16(const char * _Nonnull p) {
    NSString *s = [[NSString alloc] initWithBytes:p length:strnlen(p, 16) encoding:NSUTF8StringEncoding];
    return s ?: @"";
}
static inline BOOL vald(uint32_t idx, struct vi * _Nonnull o) {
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
        if (lc->cmdsize < 8) break;
        switch (lc->cmd) {
        case LC_SEGMENT_64: {
            const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
            if (o->nsg < 48) o->sg[o->nsg++] = sg;
            if (strncmp(sg->segname, "__LINKEDIT", 16) == 0) { lv = sg->vmaddr; lf = sg->fileoff; }
            if (strncmp(sg->segname, "__TEXT", 16) == 0) { o->xa = sg->vmaddr; o->xs = sg->vmsize; }
            const struct section_64 *s = (const struct section_64 *)(sg + 1);
            for (uint32_t j = 0; j < sg->nsects && o->nc < 192; j++) {
                struct vcs *c = &o->sc[o->nc++];
                memcpy(c->sg, s[j].segname, 16); c->sg[16] = 0;
                memcpy(c->sc, s[j].sectname, 16); c->sc[16] = 0;
                c->fl = s[j].flags; c->r1 = s[j].reserved1; c->r2 = s[j].reserved2; c->ad = s[j].addr; c->sz = s[j].size;
            }
            break;
        }
        case LC_SYMTAB: sy = (const struct symtab_command *)lc; break;
        case LC_DYSYMTAB: o->ds = (const struct dysymtab_command *)lc; break;
        case LC_FUNCTION_STARTS: o->fs = (const struct linkedit_data_command *)lc; break;
        case LC_DYLD_CHAINED_FIXUPS: o->cf = (const struct linkedit_data_command *)lc; break;
        case LC_DYLD_INFO:
        case LC_DYLD_INFO_ONLY: o->di = (const struct dyld_info_command *)lc; break;
        case LC_ENCRYPTION_INFO_64: o->en = (const struct encryption_info_command_64 *)lc; break;
        case LC_LOAD_DYLIB:
        case LC_LOAD_WEAK_DYLIB:
        case LC_REEXPORT_DYLIB:
        case LC_LOAD_UPWARD_DYLIB:
        case LC_LAZY_LOAD_DYLIB: {
            const struct dylib_command *dc = (const struct dylib_command *)lc;
            if (o->ndl < 192) o->dl[o->ndl++] = (const char *)lc + dc->dylib.name.offset;
            break;
        }
        }
        p += lc->cmdsize;
    }
    if (lv) o->lb = (const uint8_t *)(lv + o->sl) - lf;
    if (sy && o->lb && sy->nsyms) {
        o->nl = (const struct nlist_64 *)(o->lb + sy->symoff);
        o->st = (const char *)(o->lb + sy->stroff);
        o->ns = sy->nsyms;
        o->ss = sy->strsize;
    }
    return YES;
}
static inline BOOL vatx(const struct vi * _Nonnull v, int sc) {
    if (sc < 1 || sc > v->nc) return NO;
    const struct vcs *c = &v->sc[sc - 1];
    return (c->fl & (S_ATTR_PURE_INSTRUCTIONS | S_ATTR_SOME_INSTRUCTIONS)) != 0 || strcmp(c->sc, "__text") == 0;
}
static inline BOOL vatr(const struct vi * _Nonnull v, uint64_t * _Nonnull a, uint64_t * _Nonnull e) {
    for (int i = 0; i < v->nc; i++) {
        if (strcmp(v->sc[i].sg, "__TEXT") == 0 && strcmp(v->sc[i].sc, "__text") == 0) {
            *a = v->sc[i].ad + v->sl; *e = *a + v->sc[i].sz;
            return YES;
        }
    }
    return NO;
}
static inline NSString * _Nullable vad(const char * _Nullable n) {
    if (!n || !n[0]) return nil;
    if (n[0] == '_' && n[1] == 'Z') return cxd(n);
    if (!strncmp(n, "$s", 2) || !strncmp(n, "_$s", 3) || !strncmp(n, "$S", 2) || !strncmp(n, "_Tt", 3)) {
        typedef char *(*sdf)(const char *, size_t, char *, size_t *, uint32_t);
        static sdf f; static int done;
        if (!done) { done = 1; f = (sdf)dlsym(RTLD_DEFAULT, "swift_demangle"); }
        if (!f) return nil;
        char *r = f(n, strlen(n), NULL, NULL, 0);
        if (!r) return nil;
        NSString *s = cxs(r);
        free(r);
        return [s isEqualToString:cxs(n)] ? nil : s;
    }
    return nil;
}
static inline NSString * _Nullable vanm(uint64_t a) {
    if (!a || vab <= 0) return nil;
    vab--;
    Dl_info di;
    if (!dladdr((const void *)(uintptr_t)a, &di) || !di.dli_sname) return nil;
    if ((uint64_t)(uintptr_t)di.dli_saddr != a) return nil;
    return vad(di.dli_sname) ?: cxs(di.dli_sname);
}
static inline NSMutableDictionary * _Nonnull var_(uint64_t va, uint64_t base) {
    NSMutableDictionary *d = [NSMutableDictionary dictionaryWithCapacity:6];
    d[@"va"] = cxh(va);
    d[@"rva"] = cxh(va >= base ? va - base : va);
    return d;
}
static inline int vacm(const void *p, const void *q) {
    uint64_t a = ((const struct vsm *)p)->a, b = ((const struct vsm *)q)->a;
    return a < b ? -1 : a > b;
}
static inline struct vsm * _Nullable vasb(const struct vi * _Nonnull v, uint32_t * _Nonnull n) {
    *n = 0;
    if (!v->nl) return NULL;
    struct vsm *t = (struct vsm *)malloc(sizeof(struct vsm) * (v->ns + 1));
    if (!t) return NULL;
    for (uint32_t i = 0; i < v->ns; i++) {
        const struct nlist_64 *e = &v->nl[i];
        if ((e->n_type & N_STAB) || (e->n_type & N_TYPE) != N_SECT || e->n_un.n_strx >= v->ss || !e->n_un.n_strx) continue;
        if (!vatx(v, e->n_sect)) continue;
        t[*n].a = e->n_value; t[*n].x = e->n_un.n_strx; (*n)++;
    }
    qsort(t, *n, sizeof(struct vsm), vacm);
    return t;
}
static inline const char * _Nullable vasf(const struct vi * _Nonnull v, const struct vsm * _Nullable t, uint32_t n, uint64_t a, BOOL * _Nullable ex) {
    if (!t || !n) return NULL;
    uint32_t lo = 0, hi = n;
    while (lo < hi) { uint32_t m = (lo + hi) / 2; if (t[m].a <= a) lo = m + 1; else hi = m; }
    if (!lo) return NULL;
    const struct vsm *r = &t[lo - 1];
    if (ex) *ex = r->a == a;
    if (a - r->a > 0x100000) return NULL;
    return v->st + r->x;
}
static inline NSString * _Nullable vasn(const struct vi * _Nonnull v, const struct vsm * _Nullable t, uint32_t n, uint64_t va) {
    BOOL ex = NO;
    const char *s = vasf(v, t, n, va - v->sl, &ex);
    if (s && ex) { const char *q = s[0] == '_' ? s + 1 : s; return vad(q) ?: cxs(q); }
    return vanm(va);
}
static inline NSString * _Nonnull valn(const struct vi * _Nonnull v, int64_t o) {
    if (o == 0) return @"self";
    if (o == -1) return @"main-executable";
    if (o == -2) return @"flat-lookup";
    if (o > 0 && o <= v->ndl) return cxs(v->dl[o - 1]);
    return @"";
}
static inline NSString * _Nonnull vapr(uint32_t p) {
    char b[4] = {(p & 1) ? 'r' : '-', (p & 2) ? 'w' : '-', (p & 4) ? 'x' : '-', 0};
    return cxs(b);
}
static inline NSString * _Nonnull vaty(uint32_t t) {
    static const char *n[] = {"regular", "zerofill", "cstring_literals", "4byte_literals", "8byte_literals", "literal_pointers",
        "non_lazy_symbol_pointers", "lazy_symbol_pointers", "symbol_stubs", "mod_init_func_pointers", "mod_term_func_pointers",
        "coalesced", "gb_zerofill", "interposing", "16byte_literals", "dtrace_dof", "lazy_dylib_symbol_pointers",
        "thread_local_regular", "thread_local_zerofill", "thread_local_variables", "thread_local_variable_pointers",
        "thread_local_init_function_pointers", "init_func_offsets"};
    return t < 23 ? cxs(n[t]) : [NSString stringWithFormat:@"type_%u", t];
}
static inline NSDictionary * _Nonnull vasg(uint32_t idx) {
    struct vi v;
    NSMutableDictionary *r = [NSMutableDictionary dictionary];
    if (!vald(idx, &v)) return r;
    uint64_t b = (uint64_t)(uintptr_t)v.h;
    r[@"slide"] = cxh((uint64_t)v.sl);
    r[@"base"] = cxh(b);
    NSMutableArray *sg = [NSMutableArray array], *sc = [NSMutableArray array];
    for (int i = 0; i < v.nsg; i++) {
        const struct segment_command_64 *g = v.sg[i];
        NSString *gn = va16(g->segname);
        NSMutableDictionary *d = var_(g->vmaddr + v.sl, b);
        d[@"name"] = gn;
        d[@"vmaddr"] = cxh(g->vmaddr);
        d[@"vmsize"] = @(g->vmsize);
        d[@"fileoff"] = @(g->fileoff);
        d[@"filesize"] = @(g->filesize);
        d[@"prot"] = vapr(g->initprot);
        d[@"maxprot"] = vapr(g->maxprot);
        d[@"sections"] = @(g->nsects);
        [sg addObject:d];
        const struct section_64 *s = (const struct section_64 *)(g + 1);
        for (uint32_t j = 0; j < g->nsects; j++) {
            NSMutableDictionary *e = var_(s[j].addr + v.sl, b);
            e[@"segment"] = gn;
            e[@"name"] = va16(s[j].sectname);
            e[@"vmaddr"] = cxh(s[j].addr);
            e[@"size"] = @(s[j].size);
            e[@"offset"] = @(s[j].offset);
            e[@"align"] = @(1u << (s[j].align > 31 ? 0 : s[j].align));
            e[@"type"] = vaty(s[j].flags & SECTION_TYPE);
            e[@"flags"] = cxh(s[j].flags);
            if (s[j].reserved1) e[@"reserved1"] = @(s[j].reserved1);
            if (s[j].reserved2) e[@"reserved2"] = @(s[j].reserved2);
            [sc addObject:e];
        }
    }
    r[@"segments"] = sg;
    r[@"sections"] = sc;
    if (v.en) r[@"encryption"] = @{@"cryptid": @(v.en->cryptid), @"cryptoff": @(v.en->cryptoff), @"cryptsize": @(v.en->cryptsize)};
    return r;
}
static inline uint64_t vau(const uint8_t * _Nonnull * _Nonnull p, const uint8_t * _Nonnull e) {
    uint64_t r = 0; int s = 0;
    while (*p < e) {
        uint8_t b = *(*p)++;
        if (s < 64) r |= (uint64_t)(b & 0x7f) << s;
        s += 7;
        if (!(b & 0x80)) break;
    }
    return r;
}
static inline int64_t vasi(const uint8_t * _Nonnull * _Nonnull p, const uint8_t * _Nonnull e) {
    int64_t r = 0; int s = 0; uint8_t b = 0;
    while (*p < e) {
        b = *(*p)++;
        if (s < 64) r |= (int64_t)(b & 0x7f) << s;
        s += 7;
        if (!(b & 0x80)) break;
    }
    if (s < 64 && (b & 0x40)) r |= -((int64_t)1 << s);
    return r;
}
static inline uint32_t vafc(const struct vi * _Nonnull v, uint64_t * _Nullable out, uint32_t max) {
    if (!v->fs || !v->lb || !v->fs->datasize) return 0;
    const uint8_t *p = v->lb + v->fs->dataoff, *e = p + v->fs->datasize;
    uint64_t a = v->xa;
    uint32_t n = 0;
    while (p < e) {
        uint64_t d = vau(&p, e);
        if (!d) break;
        a += d;
        if (out && n < max) out[n] = a;
        n++;
    }
    return n;
}
static inline NSDictionary * _Nonnull vafs(uint32_t idx, uint32_t cap) {
    struct vi v;
    NSMutableDictionary *r = [NSMutableDictionary dictionary];
    if (!vald(idx, &v)) return r;
    uint64_t b = (uint64_t)(uintptr_t)v.h;
    uint32_t tot = vafc(&v, NULL, 0);
    uint32_t m = tot < cap ? tot : cap;
    uint64_t *f = (uint64_t *)malloc(sizeof(uint64_t) * (m + 1));
    uint32_t sn = 0;
    struct vsm *t = vasb(&v, &sn);
    NSMutableArray *o = [NSMutableArray arrayWithCapacity:m];
    if (f) {
        vafc(&v, f, m);
        for (uint32_t i = 0; i < m; i++) {
            NSMutableDictionary *d = var_(f[i] + v.sl, b);
            if (i + 1 < m) d[@"size"] = @(f[i + 1] - f[i]);
            BOOL ex = NO;
            const char *s = vasf(&v, t, sn, f[i], &ex);
            if (s && ex) { const char *q = s[0] == '_' ? s + 1 : s; d[@"name"] = vad(q) ?: cxs(q); }
            [o addObject:d];
        }
        free(f);
    }
    if (t) free(t);
    r[@"count"] = @(tot);
    r[@"list"] = o;
    return r;
}
static inline int vask(const char * _Nonnull nm) {
    size_t n = strlen(nm);
    if (n < 6) return 0;
    if (strncmp(nm, "_$s", 3) && strncmp(nm, "$s", 2) && strncmp(nm, "__$s", 4)) return 0;
    const char *e = nm + n - 2;
    if (e[0] == 'W' && e[1] == 'V') return 1;
    if (e[0] == 'W' && e[1] == 'P') return 2;
    if (e[0] == 'M' && e[1] == 'f') return 3;
    if (e[0] == 'M' && e[1] == 'n') return 4;
    if (e[0] == 'M' && e[1] == 'c') return 5;
    return 0;
}
static inline NSDictionary * _Nonnull vasy(uint32_t idx, uint32_t cap) {
    struct vi v;
    NSMutableDictionary *r = [NSMutableDictionary dictionary];
    r[@"count"] = @0;
    if (!vald(idx, &v) || !v.nl) return r;
    uint64_t b = (uint64_t)(uintptr_t)v.h;
    BOOL tl = (v.h->flags & MH_TWOLEVEL) != 0;
    NSMutableArray *fn = [NSMutableArray array], *da = [NSMutableArray array], *un = [NSMutableArray array];
    NSMutableArray *sk[5];
    for (int i = 0; i < 5; i++) sk[i] = [NSMutableArray array];
    uint32_t dcap = cap * 3 / 4, ucap = cap - dcap, nu = 0, nd = 0, nf = 0, na = 0;
    for (int pass = 0; pass < 2; pass++) {
        for (uint32_t i = 0; i < v.ns; i++) {
            const struct nlist_64 *e = &v.nl[i];
            if (e->n_type & N_STAB) continue;
            BOOL ext = (e->n_type & N_EXT) != 0;
            if ((pass == 0) != ext) continue;
            if (e->n_un.n_strx >= v.ss || !e->n_un.n_strx) continue;
            const char *nm = v.st + e->n_un.n_strx;
            const char *dn = nm[0] == '_' ? nm + 1 : nm;
            uint32_t ty = e->n_type & N_TYPE;
            if (ty == N_UNDF) {
                nu++;
                if (un.count >= ucap) continue;
                NSMutableDictionary *d = [NSMutableDictionary dictionaryWithCapacity:6];
                d[@"name"] = cxs(nm);
                NSString *dm = vad(dn);
                if (dm) d[@"demangled"] = dm;
                if (tl) {
                    int o = GET_LIBRARY_ORDINAL(e->n_desc);
                    if (o == DYNAMIC_LOOKUP_ORDINAL) o = -2; else if (o == EXECUTABLE_ORDINAL) o = -1;
                    d[@"ordinal"] = @(o);
                    d[@"library"] = valn(&v, o);
                }
                if (e->n_desc & N_WEAK_REF) d[@"weak"] = @YES;
                [un addObject:d];
                continue;
            }
            if (ty == N_ABS) { na++; continue; }
            if (ty != N_SECT) continue;
            int k = vask(nm);
            BOOL fx = vatx(&v, e->n_sect);
            uint64_t va = e->n_value + v.sl;
            if (k && sk[k - 1].count < 1000) {
                NSMutableDictionary *d = var_(va, b);
                d[@"name"] = cxs(nm);
                NSString *dm = vad(dn);
                if (dm) d[@"demangled"] = dm;
                [sk[k - 1] addObject:d];
            }
            if (fx) nf++; else nd++;
            if (fn.count + da.count >= dcap) continue;
            NSMutableDictionary *d = var_(va, b);
            d[@"name"] = cxs(nm);
            NSString *dm = vad(dn);
            if (dm) d[@"demangled"] = dm;
            d[@"external"] = @(ext);
            if (e->n_sect && e->n_sect <= v.nc) d[@"section"] = cxs(v.sc[e->n_sect - 1].sc);
            if (e->n_desc & N_WEAK_DEF) d[@"weak"] = @YES;
            [fx ? fn : da addObject:d];
        }
    }
    r[@"count"] = @(nf + nd + nu + na);
    r[@"definedFunctions"] = @(nf);
    r[@"definedData"] = @(nd);
    r[@"undefinedCount"] = @(nu);
    r[@"absolute"] = @(na);
    r[@"functions"] = fn;
    r[@"data"] = da;
    r[@"undefined"] = un;
    r[@"swift"] = @{@"valueWitness": sk[0], @"witnessTables": sk[1], @"metadata": sk[2], @"nominalDescriptors": sk[3], @"conformances": sk[4]};
    return r;
}
static inline void vaml(const uint8_t * _Nullable lp, NSMutableArray * _Nonnull out, NSString * _Nonnull cn, NSString * _Nonnull kd, uint32_t cap, uint64_t base, BOOL pr) {
    uint32_t hd[2];
    if (!lp || !hrd(lp, hd, 8)) return;
    BOOL sm = (hd[0] & 0x80000000) != 0, dr = (hd[0] & 0x40000000) != 0;
    uint32_t es = hd[0] & 0xfffc, n = hd[1];
    if (!es || n > 30000) return;
    for (uint32_t j = 0; j < n && out.count < cap; j++) {
        const uint8_t *e = lp + 8 + (uint64_t)j * es;
        const char *nm = NULL, *ty = NULL;
        uint64_t imp = 0;
        if (sm) {
            int32_t x[3];
            if (!hrd(e, x, 12)) break;
            if (dr) nm = (const char *)(e + x[0]);
            else { uint64_t sp; if (hrd(e + x[0], &sp, 8)) nm = (const char *)(uintptr_t)cxp(sp); }
            ty = (const char *)(e + 4 + x[1]);
            imp = (uint64_t)(uintptr_t)(e + 8) + (int64_t)x[2];
        } else {
            uint64_t w[3];
            if (!hrd(e, w, pr ? 16 : 24)) break;
            nm = (const char *)(uintptr_t)cxp(w[0]);
            ty = (const char *)(uintptr_t)cxp(w[1]);
            imp = pr ? 0 : cxp(w[2]);
        }
        NSString *sn = hrds(nm, 256);
        if (!sn.length) continue;
        NSMutableDictionary *d = [NSMutableDictionary dictionaryWithCapacity:7];
        d[@"class"] = cn; d[@"kind"] = kd; d[@"selector"] = sn; d[@"slot"] = @(j);
        d[@"entry"] = cxh((uint64_t)(uintptr_t)e);
        NSString *ts = hrds(ty, 256);
        if (ts) d[@"types"] = ts;
        if (imp) { d[@"va"] = cxh(imp); d[@"rva"] = cxh(imp >= base ? imp - base : imp); }
        [out addObject:d];
    }
}
static inline uint64_t varo(Class _Nonnull c) {
    uint64_t bits;
    if (!hrd((const char *)(__bridge void *)c + 32, &bits, 8)) return 0;
    uint64_t p = bits & 0x00007ffffffffff8ULL;
    if (!p) return 0;
    uint32_t fl;
    if (!hrd((const void *)(uintptr_t)p, &fl, 4)) return 0;
    if (!(fl & 0x80000000)) return p;
    uint64_t ro;
    if (!hrd((const char *)(uintptr_t)p + 8, &ro, 8)) return 0;
    if (ro & 1) {
        uint64_t x = cxp(ro & ~1ULL), r2;
        if (!hrd((const void *)(uintptr_t)x, &r2, 8)) return 0;
        return cxp(r2);
    }
    return cxp(ro);
}
static inline NSDictionary * _Nonnull vaoc(uint32_t idx, uint32_t cap, uint32_t capm) {
    struct vi v;
    NSMutableDictionary *r = [NSMutableDictionary dictionary];
    if (!vald(idx, &v)) return r;
    uint64_t b = (uint64_t)(uintptr_t)v.h;
    const char *path = _dyld_get_image_name(idx);
    unsigned int n = 0;
    const char **nms = path ? objc_copyClassNamesForImage(path, &n) : NULL;
    NSMutableArray *cl = [NSMutableArray array], *me = [NSMutableArray array], *iv = [NSMutableArray array], *pa = [NSMutableArray array], *ca = [NSMutableArray array];
    NSMutableSet *ps = [NSMutableSet set];
    for (unsigned int i = 0; i < n && cl.count < cap; i++) {
        Class c = objc_getClass(nms[i]);
        if (!c) continue;
        Class mc = object_getClass(c);
        NSString *cn = cxs(nms[i]);
        NSMutableDictionary *d = var_((uint64_t)(uintptr_t)(__bridge void *)c, b);
        d[@"name"] = cn;
        d[@"meta"] = cxh((uint64_t)(uintptr_t)(__bridge void *)mc);
        uint64_t ro = varo(c), mro = mc ? varo(mc) : 0;
        if (ro) d[@"ro"] = cxh(ro);
        if (mro) d[@"metaRo"] = cxh(mro);
        Class sc = class_getSuperclass(c);
        if (sc) d[@"superclass"] = cxs(class_getName(sc));
        [cl addObject:d];
        for (int pass = 0; pass < 2; pass++) {
            Class k = pass ? mc : c;
            if (!k) continue;
            unsigned int mn = 0;
            Method *ml = class_copyMethodList(k, &mn);
            for (unsigned int j = 0; j < mn && me.count < capm; j++) {
                uint64_t ip = cxp((uint64_t)(uintptr_t)method_getImplementation(ml[j]));
                NSMutableDictionary *e = var_(ip, b);
                e[@"class"] = cn; e[@"kind"] = pass ? @"+" : @"-"; e[@"slot"] = @(j);
                e[@"selector"] = cxs(sel_getName(method_getName(ml[j])));
                const char *te = method_getTypeEncoding(ml[j]);
                if (te) e[@"types"] = cxs(te);
                [me addObject:e];
            }
            if (ml) free(ml);
        }
        unsigned int in = 0;
        Ivar *il = class_copyIvarList(c, &in);
        for (unsigned int j = 0; j < in && iv.count < capm; j++) {
            uint64_t ip = (uint64_t)(uintptr_t)(void *)il[j], op = 0;
            hrd((const void *)(uintptr_t)ip, &op, 8);
            NSMutableDictionary *e = [NSMutableDictionary dictionaryWithCapacity:6];
            e[@"class"] = cn;
            e[@"name"] = cxs(ivar_getName(il[j]));
            e[@"ivar"] = cxh(ip);
            e[@"offsetVA"] = cxh(cxp(op));
            e[@"offset"] = @(ivar_getOffset(il[j]));
            [iv addObject:e];
        }
        if (il) free(il);
        unsigned int pn = 0;
        Protocol * __unsafe_unretained *pl = class_copyProtocolList(c, &pn);
        for (unsigned int j = 0; j < pn && pa.count < cap; j++) {
            uint64_t pp = (uint64_t)(uintptr_t)(__bridge void *)pl[j];
            if ([ps containsObject:@(pp)]) continue;
            [ps addObject:@(pp)];
            NSString *pnm = cxs(protocol_getName(pl[j]));
            NSMutableDictionary *e = [NSMutableDictionary dictionaryWithCapacity:6];
            e[@"name"] = pnm; e[@"va"] = cxh(pp);
            NSMutableArray *pm = [NSMutableArray array];
            uint64_t lw[7];
            if (hrd((const void *)(uintptr_t)pp, lw, 56)) {
                static const char *ln[] = {"instance", "class", "optionalInstance", "optionalClass"};
                for (int q = 0; q < 4; q++) {
                    uint64_t lp = cxp(lw[3 + q]);
                    if (lp) vaml((const uint8_t *)(uintptr_t)lp, pm, pnm, cxs(ln[q]), 400, b, YES);
                }
            }
            e[@"methods"] = pm;
            [pa addObject:e];
        }
        if (pl) free(pl);
    }
    if (nms) free(nms);
    unsigned long cs = 0;
    uint8_t *ct = (uint8_t *)getsectiondata(v.h, "__DATA", "__objc_catlist", &cs);
    if (!ct) ct = (uint8_t *)getsectiondata(v.h, "__DATA_CONST", "__objc_catlist", &cs);
    if (!ct) ct = (uint8_t *)getsectiondata(v.h, "__DATA_DIRTY", "__objc_catlist", &cs);
    for (unsigned long i = 0; ct && i < cs / 8 && ca.count < capm; i++) {
        uint64_t cp = cxp(((uint64_t *)ct)[i]), w[4];
        if (!cp || !hrd((const void *)(uintptr_t)cp, w, 32)) continue;
        NSString *catn = hrds((const void *)(uintptr_t)cxp(w[0]), 256) ?: @"?";
        uint64_t cls = cxp(w[1]);
        NSString *cn = cls ? cxs(class_getName((__bridge Class)(void *)(uintptr_t)cls)) : @"?";
        NSString *full = [NSString stringWithFormat:@"%@(%@)", cn, catn];
        NSMutableArray *cm = [NSMutableArray array];
        if (cxp(w[2])) vaml((const uint8_t *)(uintptr_t)cxp(w[2]), cm, full, @"-", 2000, b, NO);
        if (cxp(w[3])) vaml((const uint8_t *)(uintptr_t)cxp(w[3]), cm, full, @"+", 2000, b, NO);
        NSMutableDictionary *e = var_(cp, b);
        e[@"category"] = catn; e[@"class"] = cn; e[@"methods"] = cm;
        [ca addObject:e];
    }
    r[@"classes"] = cl; r[@"methods"] = me; r[@"ivars"] = iv; r[@"protocols"] = pa; r[@"categories"] = ca;
    r[@"totalClasses"] = @(n);
    return r;
}
static inline NSDictionary * _Nonnull vasw(uint32_t idx, uint32_t cap) {
    struct vi v;
    NSMutableDictionary *r = [NSMutableDictionary dictionary];
    if (!vald(idx, &v)) return r;
    const struct mach_header_64 *h = v.h;
    uint64_t b = (uint64_t)(uintptr_t)h;
    uint32_t sn = 0;
    struct vsm *tb = vasb(&v, &sn);
    unsigned long sz = 0, tsz = 0;
    uintptr_t tbs = (uintptr_t)getsegmentdata(h, "__TEXT", &tsz);
    NSMutableArray *ty = [NSMutableArray array], *pr = [NSMutableArray array], *wi = [NSMutableArray array], *vt = [NSMutableArray array], *pc = [NSMutableArray array];
    uint8_t *t = getsectiondata(h, "__TEXT", "__swift5_types", &sz);
    for (unsigned long i = 0; t && i < sz / 4 && ty.count < cap; i++) {
        const int32_t *e = (const int32_t *)t;
        if (!e[i]) continue;
        const char *d = (const char *)&e[i] + e[i];
        uint32_t fl;
        if (!hrd(d, &fl, 4)) continue;
        unsigned k = fl & 0x1f;
        NSString *nm = hctx(d, 0) ?: @"?";
        NSMutableDictionary *o = var_((uint64_t)(uintptr_t)d, b);
        o[@"name"] = nm;
        o[@"kind"] = k == 16 ? @"class" : k == 17 ? @"struct" : k == 18 ? @"enum" : @(k);
        if (k >= 16 && k <= 18) {
            const void *ac = hrlp(d + 12, NO), *fd = hrlp(d + 16, NO);
            if (ac) o[@"accessor"] = cxh((uint64_t)(uintptr_t)ac);
            if (fd) o[@"fieldDescriptor"] = cxh((uint64_t)(uintptr_t)fd);
        }
        [ty addObject:o];
        if (k != 16) continue;
        uint32_t cd[11];
        if (!hrd(d, cd, sizeof(cd))) continue;
        BOOL gen = (cd[0] & 0x80) != 0;
        uint32_t ks = cd[0] >> 16;
        unsigned mi = ks & 3;
        if (!((ks & 0x8000) && !gen && !(ks & 0x2000) && mi <= 1 && tsz)) continue;
        const char *vp = d + 44 + (mi == 1 ? 12 : 0);
        uint32_t vh[2];
        if (!hrd(vp, vh, 8) || !vh[1] || vh[1] > 2048) continue;
        NSMutableArray *sl = [NSMutableArray array];
        for (uint32_t q = 0; q < vh[1]; q++) {
            const char *ep = vp + 8 + q * 8;
            uint32_t ef; int32_t ei;
            if (!hrd(ep, &ef, 4) || !hrd(ep + 4, &ei, 4)) break;
            if (!ei) continue;
            uintptr_t tg = (uintptr_t)(ep + 4) + (intptr_t)ei;
            if (tg < tbs || tg >= tbs + tsz) break;
            static const char *kn[] = {"method", "init", "getter", "setter", "modify", "read"};
            unsigned kd = ef & 0xf;
            NSMutableDictionary *e2 = var_(tg, b);
            e2[@"slot"] = @(q);
            e2[@"kind"] = kd < 6 ? cxs(kn[kd]) : [NSString stringWithFormat:@"%u", kd];
            e2[@"instance"] = @((ef & 0x10) != 0);
            NSString *sy = vasn(&v, tb, sn, tg);
            if (sy) e2[@"name"] = sy;
            [sl addObject:e2];
        }
        if (sl.count) {
            NSMutableDictionary *vd = var_((uint64_t)(uintptr_t)vp, b);
            vd[@"class"] = nm; vd[@"descriptor"] = cxh((uint64_t)(uintptr_t)d); vd[@"entries"] = sl;
            [vt addObject:vd];
        }
    }
    t = getsectiondata(h, "__TEXT", "__swift5_protos", &sz);
    for (unsigned long i = 0; t && i < sz / 4 && pr.count < cap; i++) {
        const int32_t *e = (const int32_t *)t;
        if (!e[i]) continue;
        const char *d = (const char *)&e[i] + e[i];
        NSString *n = hctx(d, 0);
        if (!n) continue;
        NSMutableDictionary *o = var_((uint64_t)(uintptr_t)d, b);
        o[@"name"] = n;
        [pr addObject:o];
    }
    t = getsectiondata(h, "__TEXT", "__swift5_proto", &sz);
    for (unsigned long i = 0; t && i < sz / 4 && pc.count < cap; i++) {
        const int32_t *e = (const int32_t *)t;
        if (!e[i]) continue;
        const char *d = (const char *)&e[i] + e[i];
        const void *pd = hrlp(d, YES);
        uint32_t fl;
        if (!hrd(d + 12, &fl, 4) || !pd) continue;
        uint32_t pf, nreq = 0;
        if (!hrd(pd, &pf, 4) || (pf & 0x1f) != 3) continue;
        hrd((const char *)pd + 16, &nreq, 4);
        NSString *pn = hctx(pd, 0) ?: @"?";
        unsigned tk = (fl >> 3) & 7;
        NSString *tn = nil;
        const void *tr = hrlp(d + 4, tk == 1 || tk == 3);
        if (tk == 0 || tk == 1) tn = hctx(tr, 0);
        else if (tk == 2) tn = hrds(tr, 256);
        NSMutableDictionary *o = var_((uint64_t)(uintptr_t)d, b);
        o[@"type"] = tn ?: @"?"; o[@"protocol"] = pn;
        const void *wp = (fl & 0x10000) ? NULL : hrlp(d + 8, NO);
        if (wp) o[@"witnessTable"] = cxh((uint64_t)(uintptr_t)wp);
        [pc addObject:o];
        if (!wp) continue;
        NSMutableArray *en = [NSMutableArray array];
        uint32_t wn = nreq + 1 > 64 ? 64 : nreq + 1;
        for (uint32_t q = 1; q < wn; q++) {
            uint64_t w;
            if (!hrd((const char *)wp + q * 8, &w, 8)) break;
            uint64_t p = cxp(w);
            if (p < tbs || p >= tbs + tsz) continue;
            NSMutableDictionary *e2 = var_(p, b);
            e2[@"slot"] = @(q - 1);
            NSString *sy = vasn(&v, tb, sn, p);
            if (sy) e2[@"name"] = sy;
            [en addObject:e2];
        }
        if (en.count) {
            NSMutableDictionary *wd = var_((uint64_t)(uintptr_t)wp, b);
            wd[@"type"] = tn ?: @"?"; wd[@"protocol"] = pn; wd[@"entries"] = en;
            [wi addObject:wd];
        }
    }
    if (tb) free(tb);
    r[@"types"] = ty; r[@"protocols"] = pr; r[@"conformances"] = pc; r[@"witnesses"] = wi; r[@"vtables"] = vt;
    return r;
}
static inline NSArray * _Nonnull vacx(uint32_t idx, uint32_t cap) {
    struct vi v;
    NSMutableArray *o = [NSMutableArray array];
    if (!vald(idx, &v) || !v.nl) return o;
    uint64_t b = (uint64_t)(uintptr_t)v.h, xa, xe;
    if (!vatr(&v, &xa, &xe)) return o;
    uint32_t sn = 0;
    struct vsm *tb = vasb(&v, &sn);
    for (uint32_t i = 0; i < v.ns && o.count < cap; i++) {
        const struct nlist_64 *e = &v.nl[i];
        if ((e->n_type & N_STAB) || (e->n_type & N_TYPE) != N_SECT || e->n_un.n_strx >= v.ss) continue;
        const char *nm = v.st + e->n_un.n_strx;
        if (strncmp(nm, "__ZTV", 5)) continue;
        NSString *cn = cxd(nm + 1) ?: cxs(nm);
        if ([cn hasPrefix:@"vtable for "]) cn = [cn substringFromIndex:11];
        uint64_t va = e->n_value + v.sl;
        for (uint32_t q = 0; q < 256 && o.count < cap; q++) {
            uint64_t w;
            if (!hrd((const void *)(uintptr_t)(va + 16 + q * 8), &w, 8)) break;
            uint64_t p = cxp(w);
            if (!p) break;
            NSString *sy = nil;
            if (p >= xa && p < xe) sy = vasn(&v, tb, sn, p);
            else {
                Dl_info di;
                if (vab > 0 && (vab--, dladdr((const void *)(uintptr_t)p, &di)) && di.dli_sname && strstr(di.dli_sname, "__cxa_") && strstr(di.dli_sname, "virtual")) sy = cxs(di.dli_sname);
                else break;
            }
            NSMutableDictionary *d = var_(p, b);
            d[@"slot"] = @(q); d[@"class"] = cn; d[@"vtable"] = cxh(va);
            if (sy) d[@"name"] = sy;
            [o addObject:d];
        }
    }
    if (tb) free(tb);
    return o;
}
static inline NSDictionary * _Nonnull vail(uint32_t cap) {
    NSMutableDictionary *r = [NSMutableDictionary dictionary];
    NSMutableArray *o = [NSMutableArray array];
    r[@"entries"] = o;
    if (!i2ld() || !i2dm() || !i2.rdy) return r;
    void *th = i2at();
    uintptr_t bs = i2bs();
    uint32_t tot = 0, virt = 0;
    for (NSDictionary *a in i2as()) {
        NSString *an = a[@"name"];
        BOOL sy = NO;
        for (NSString *p in @[@"mscorlib", @"System", @"Mono.", @"UnityEngine", @"Unity.", @"netstandard", @"Newtonsoft", @"Facades", @"I18N"]) if ([an hasPrefix:p]) sy = YES;
        if (sy) continue;
        const void *im = (const void *)(uintptr_t)[a[@"img"] unsignedLongLongValue];
        size_t cc = im ? i2ic(im) : 0;
        for (size_t i = 0; i < cc && o.count < cap; i++) {
            const void *k = i2ik(im, i);
            if (!k) continue;
            NSString *kn = i2kn(k);
            void *it = NULL;
            const void *m;
            int n = 0;
            while (n++ < 8192 && (m = i2.cmth(k, &it)) && o.count < cap) {
                tot++;
                uint64_t mp = i2mp(m);
                if (!mp) continue;
                const char *mn = i2.mnm(m);
                uint64_t off = 0, w[4];
                if (!hrd((const char *)m + 8, w, 32)) continue;
                if (w[1] == (uint64_t)(uintptr_t)mn) off = 0x48; else if (w[2] == (uint64_t)(uintptr_t)mn) off = 0x50;
                if (!off) continue;
                uint16_t sl;
                if (!hrd((const char *)m + off, &sl, 2) || sl == 0xffff) continue;
                virt++;
                NSMutableDictionary *d = var_(mp, bs);
                d[@"slot"] = @(sl); d[@"class"] = kn; d[@"name"] = [NSString stringWithFormat:@"%@::%@", kn, i2s(mn)];
                d[@"methodInfo"] = cxh((uint64_t)(uintptr_t)m);
                if (off == 0x50) { uint64_t vp = i2mp((const char *)m + 8); if (vp && vp != mp) d[@"virtualVa"] = cxh(vp); }
                [o addObject:d];
            }
        }
    }
    i2dt(th);
    r[@"methods"] = @(tot); r[@"virtual"] = @(virt);
    return r;
}
static inline NSDictionary * _Nonnull vagt(uint32_t idx, uint32_t cap) {
    struct vi v;
    NSMutableDictionary *r = [NSMutableDictionary dictionary];
    if (!vald(idx, &v) || !v.ds || !v.nl) return r;
    uint64_t b = (uint64_t)(uintptr_t)v.h;
    const uint32_t *ind = (const uint32_t *)(v.lb + v.ds->indirectsymoff);
    uint32_t nind = v.ds->nindirectsyms;
    BOOL tl = (v.h->flags & MH_TWOLEVEL) != 0;
    NSMutableArray *got = [NSMutableArray array], *lz = [NSMutableArray array], *stb = [NSMutableArray array];
    for (int i = 0; i < v.nc; i++) {
        const struct vcs *s = &v.sc[i];
        uint32_t ty = s->fl & SECTION_TYPE;
        BOOL ptr = ty == S_NON_LAZY_SYMBOL_POINTERS || ty == S_LAZY_SYMBOL_POINTERS || ty == S_LAZY_DYLIB_SYMBOL_POINTERS;
        if (!ptr && ty != S_SYMBOL_STUBS) continue;
        uint32_t es = ptr ? 8 : s->r2;
        if (!es) continue;
        uint64_t cn = s->sz / es;
        for (uint64_t k = 0; k < cn; k++) {
            NSMutableArray *dst = ptr ? (ty == S_NON_LAZY_SYMBOL_POINTERS ? got : lz) : stb;
            if (dst.count >= cap) break;
            uint64_t va = s->ad + v.sl + k * es;
            uint32_t xi = s->r1 + (uint32_t)k;
            uint32_t si = xi < nind ? ind[xi] : 0xffffffffu;
            NSMutableDictionary *d = var_(va, b);
            d[@"section"] = cxs(s->sc);
            d[@"index"] = @(k);
            if (si != INDIRECT_SYMBOL_LOCAL && si != INDIRECT_SYMBOL_ABS && si < v.ns && v.nl[si].n_un.n_strx < v.ss) {
                const char *nm = v.st + v.nl[si].n_un.n_strx;
                d[@"symbol"] = cxs(nm);
                NSString *dm = vad(nm[0] == '_' ? nm + 1 : nm);
                if (dm) d[@"demangled"] = dm;
                if (tl) {
                    int o = GET_LIBRARY_ORDINAL(v.nl[si].n_desc);
                    if (o == DYNAMIC_LOOKUP_ORDINAL) o = -2; else if (o == EXECUTABLE_ORDINAL) o = -1;
                    d[@"library"] = valn(&v, o);
                }
            } else d[@"local"] = @YES;
            if (ptr) {
                uint64_t w;
                if (hrd((const void *)(uintptr_t)va, &w, 8)) {
                    uint64_t p = cxp(w);
                    d[@"value"] = cxh(p);
                    NSString *rn = vanm(p);
                    if (rn) d[@"resolved"] = rn;
                }
            } else {
                const uint32_t *ip = (const uint32_t *)(uintptr_t)va;
                uint64_t pg = 0, add = 0, slot = 0;
                BOOL ad = NO;
                for (int q = 0; q < 4 && q < (int)(es / 4); q++) {
                    uint32_t x = ip[q];
                    if ((x & 0x9F000000) == 0x90000000) {
                        int64_t imm = (int64_t)(((x >> 5) & 0x7ffff) << 2 | ((x >> 29) & 3));
                        if (imm & 0x100000) imm |= ~0xfffffLL;
                        pg = ((va + q * 4) & ~0xfffULL) + (uint64_t)(imm << 12);
                        ad = YES;
                    } else if ((x & 0xFF800000) == 0x91000000 && ad) {
                        add = ((x >> 10) & 0xfff) << (((x >> 22) & 1) ? 12 : 0);
                    } else if ((x & 0xFFC00000) == 0xF9400000 && ad) {
                        slot = pg + add + (((x >> 10) & 0xfff) << 3);
                        break;
                    }
                }
                if (slot) d[@"slot"] = cxh(slot);
            }
            [dst addObject:d];
        }
    }
    r[@"got"] = got; r[@"lazyPointers"] = lz; r[@"stubs"] = stb;
    return r;
}
static inline void vabi(const struct vi * _Nonnull v, const uint8_t *p, const uint8_t *e, BOOL lz, NSMutableArray * _Nonnull out, uint32_t cap, uint32_t * _Nonnull tot) {
    int64_t ord = 0, add = 0;
    uint8_t ty = 1;
    int sg = 0;
    uint64_t off = 0;
    const char *sym = "";
    uint8_t fl = 0;
    uint64_t b = (uint64_t)(uintptr_t)v->h;
#define VBE do { (*tot)++; if (out.count < cap && sg >= 0 && sg < v->nsg) { \
    NSMutableDictionary *d = var_(v->sg[sg]->vmaddr + off + v->sl, b); \
    d[@"segment"] = va16(v->sg[sg]->segname); d[@"offset"] = @(off); d[@"type"] = @(ty); d[@"symbol"] = cxs(sym); \
    NSString *dm = vad(sym[0] == '_' ? sym + 1 : sym); if (dm) d[@"demangled"] = dm; \
    d[@"ordinal"] = @(ord); d[@"library"] = valn(v, ord); if (add) d[@"addend"] = @(add); if (fl & 1) d[@"weak"] = @YES; \
    [out addObject:d]; } } while (0)
    while (p < e) {
        uint8_t op = *p & BIND_OPCODE_MASK, im = *p & BIND_IMMEDIATE_MASK;
        p++;
        switch (op) {
        case BIND_OPCODE_DONE: if (!lz) return; break;
        case BIND_OPCODE_SET_DYLIB_ORDINAL_IMM: ord = im; break;
        case BIND_OPCODE_SET_DYLIB_ORDINAL_ULEB: ord = (int64_t)vau(&p, e); break;
        case BIND_OPCODE_SET_DYLIB_SPECIAL_IMM: ord = im ? (int8_t)(BIND_OPCODE_MASK | im) : 0; break;
        case BIND_OPCODE_SET_SYMBOL_TRAILING_FLAGS_IMM: fl = im; sym = (const char *)p; while (p < e && *p) p++; p++; break;
        case BIND_OPCODE_SET_TYPE_IMM: ty = im; break;
        case BIND_OPCODE_SET_ADDEND_SLEB: add = vasi(&p, e); break;
        case BIND_OPCODE_SET_SEGMENT_AND_OFFSET_ULEB: sg = im; off = vau(&p, e); break;
        case BIND_OPCODE_ADD_ADDR_ULEB: off += vau(&p, e); break;
        case BIND_OPCODE_DO_BIND: VBE; off += 8; break;
        case BIND_OPCODE_DO_BIND_ADD_ADDR_ULEB: VBE; off += vau(&p, e) + 8; break;
        case BIND_OPCODE_DO_BIND_ADD_ADDR_IMM_SCALED: VBE; off += (uint64_t)im * 8 + 8; break;
        case BIND_OPCODE_DO_BIND_ULEB_TIMES_SKIPPING_ULEB: {
            uint64_t c = vau(&p, e), sk = vau(&p, e);
            for (uint64_t k = 0; k < c && k < 1000000; k++) { VBE; off += sk + 8; }
            break;
        }
        case BIND_OPCODE_THREADED: if (im == 0) vau(&p, e); break;
        default: return;
        }
    }
#undef VBE
}
static inline void vari(const struct vi * _Nonnull v, const uint8_t *p, const uint8_t *e, NSMutableArray * _Nonnull out, uint32_t cap, uint32_t * _Nonnull tot) {
    uint8_t ty = 1;
    int sg = 0;
    uint64_t off = 0, b = (uint64_t)(uintptr_t)v->h;
#define VRE do { (*tot)++; if (out.count < cap && sg >= 0 && sg < v->nsg) { \
    NSMutableDictionary *d = var_(v->sg[sg]->vmaddr + off + v->sl, b); \
    d[@"segment"] = va16(v->sg[sg]->segname); d[@"offset"] = @(off); \
    d[@"type"] = ty == 1 ? @"pointer" : ty == 2 ? @"text_abs32" : ty == 3 ? @"text_pcrel32" : @(ty); [out addObject:d]; } } while (0)
    while (p < e) {
        uint8_t op = *p & REBASE_OPCODE_MASK, im = *p & REBASE_IMMEDIATE_MASK;
        p++;
        switch (op) {
        case REBASE_OPCODE_DONE: return;
        case REBASE_OPCODE_SET_TYPE_IMM: ty = im; break;
        case REBASE_OPCODE_SET_SEGMENT_AND_OFFSET_ULEB: sg = im; off = vau(&p, e); break;
        case REBASE_OPCODE_ADD_ADDR_ULEB: off += vau(&p, e); break;
        case REBASE_OPCODE_ADD_ADDR_IMM_SCALED: off += (uint64_t)im * 8; break;
        case REBASE_OPCODE_DO_REBASE_IMM_TIMES: for (uint8_t k = 0; k < im; k++) { VRE; off += 8; } break;
        case REBASE_OPCODE_DO_REBASE_ULEB_TIMES: { uint64_t c = vau(&p, e); for (uint64_t k = 0; k < c && k < 4000000; k++) { VRE; off += 8; } break; }
        case REBASE_OPCODE_DO_REBASE_ADD_ADDR_ULEB: VRE; off += vau(&p, e) + 8; break;
        case REBASE_OPCODE_DO_REBASE_ULEB_TIMES_SKIPPING_ULEB: {
            uint64_t c = vau(&p, e), sk = vau(&p, e);
            for (uint64_t k = 0; k < c && k < 4000000; k++) { VRE; off += sk + 8; }
            break;
        }
        default: return;
        }
    }
#undef VRE
}
static inline NSDictionary * _Nonnull vabd(uint32_t idx, uint32_t cap) {
    struct vi v;
    NSMutableDictionary *r = [NSMutableDictionary dictionary];
    if (!vald(idx, &v) || !v.lb) return r;
    NSMutableArray *bi = [NSMutableArray array], *lb = [NSMutableArray array], *wb = [NSMutableArray array], *rb = [NSMutableArray array];
    uint32_t tb = 0, tl = 0, tw = 0, tr = 0;
    if (v.di) {
        const struct dyld_info_command *d = v.di;
        if (d->bind_size) vabi(&v, v.lb + d->bind_off, v.lb + d->bind_off + d->bind_size, NO, bi, cap, &tb);
        if (d->lazy_bind_size) vabi(&v, v.lb + d->lazy_bind_off, v.lb + d->lazy_bind_off + d->lazy_bind_size, YES, lb, cap, &tl);
        if (d->weak_bind_size) vabi(&v, v.lb + d->weak_bind_off, v.lb + d->weak_bind_off + d->weak_bind_size, NO, wb, cap, &tw);
        if (d->rebase_size) vari(&v, v.lb + d->rebase_off, v.lb + d->rebase_off + d->rebase_size, rb, cap, &tr);
        r[@"format"] = @"dyld_info";
    } else if (v.cf && v.cf->datasize >= 28) {
        const uint8_t *c = v.lb + v.cf->dataoff;
        const uint32_t *hd = (const uint32_t *)c;
        uint32_t ic = hd[4], fmt = hd[5];
        uint32_t es = fmt == 1 ? 4 : fmt == 2 ? 8 : 16;
        r[@"format"] = @"chained_fixups";
        r[@"chainedImports"] = @(ic);
        for (uint32_t i = 0; i < ic && i < cap && (uint64_t)hd[2] + (uint64_t)(i + 1) * es <= v.cf->datasize; i++) {
            const uint8_t *ep = c + hd[2] + (uint64_t)i * es;
            int64_t lib; uint64_t no; BOOL wk;
            if (fmt == 3) { uint64_t x; memcpy(&x, ep, 8); lib = (int16_t)(x & 0xffff); wk = (x >> 16) & 1; no = x >> 32; }
            else { uint32_t x; memcpy(&x, ep, 4); lib = x & 0xff; wk = (x >> 8) & 1; no = x >> 9; if (lib > 0xf0) lib = (int8_t)lib; }
            if (hd[3] + no >= v.cf->datasize) continue;
            const char *nm = (const char *)(c + hd[3] + no);
            NSMutableDictionary *d = [NSMutableDictionary dictionaryWithCapacity:6];
            d[@"symbol"] = cxs(nm);
            NSString *dm = vad(nm[0] == '_' ? nm + 1 : nm);
            if (dm) d[@"demangled"] = dm;
            d[@"ordinal"] = @(lib); d[@"library"] = valn(&v, lib);
            if (wk) d[@"weak"] = @YES;
            [bi addObject:d];
        }
        tb = ic;
    }
    r[@"bind"] = bi; r[@"lazyBindOps"] = lb; r[@"weakBind"] = wb; r[@"rebase"] = rb;
    r[@"bindTotal"] = @(tb); r[@"lazyBindTotal"] = @(tl); r[@"weakBindTotal"] = @(tw); r[@"rebaseTotal"] = @(tr);
    return r;
}
static inline NSDictionary * _Nonnull vaob(uint32_t idx, uint32_t cap) {
    struct vi v;
    NSMutableDictionary *r = [NSMutableDictionary dictionary];
    if (!vald(idx, &v)) return r;
    uint64_t b = (uint64_t)(uintptr_t)v.h, xa = 0, xe = 0;
    BOOL hx = vatr(&v, &xa, &xe);
    uint32_t sn = 0;
    struct vsm *tb = vasb(&v, &sn);
    NSMutableArray *ht = [NSMutableArray array], *dl = [NSMutableArray array], *he = [NSMutableArray array], *tr = [NSMutableArray array], *wx = [NSMutableArray array];
    for (int i = 0; i < v.nsg; i++) {
        const struct segment_command_64 *g = v.sg[i];
        if ((g->initprot & VM_PROT_WRITE) && (g->initprot & VM_PROT_EXECUTE)) {
            NSMutableDictionary *d = var_(g->vmaddr + v.sl, b);
            d[@"segment"] = va16(g->segname); d[@"size"] = @(g->vmsize); d[@"prot"] = vapr(g->initprot);
            [wx addObject:d];
        }
    }
    if (hx) {
        for (int i = 0; i < v.nc && ht.count < cap; i++) {
            const struct vcs *s = &v.sc[i];
            if (strncmp(s->sg, "__DATA", 6) && strncmp(s->sg, "__AUTH", 6)) continue;
            uint32_t ty = s->fl & SECTION_TYPE;
            if (ty != S_REGULAR && ty != S_COALESCED) continue;
            if (!strncmp(s->sc, "__objc", 6) || !strncmp(s->sc, "__swift", 7) || !strncmp(s->sc, "__got", 5) || !strncmp(s->sc, "__auth", 6) || !strncmp(s->sc, "__mod_", 6) || !strncmp(s->sc, "__init_o", 8) || !strncmp(s->sc, "__cfstring", 10)) continue;
            const uint64_t *w = (const uint64_t *)(uintptr_t)(s->ad + v.sl);
            uint64_t q = s->sz / 8, run = 0, st = 0;
            for (uint64_t k = 0; k <= q && ht.count < cap; k++) {
                uint64_t x = k < q ? cxp(w[k]) : 0;
                BOOL in = k < q && x >= xa && x < xe && !(x & 3);
                if (in) { if (!run) st = k; run++; continue; }
                if (run >= 8) {
                    BOOL vt = NO;
                    if (st >= 2) {
                        uint64_t p1 = cxp(w[st - 1]), p2 = w[st - 2];
                        if (p1 && !(p1 >= xa && p1 < xe) && (p2 == 0 || (int64_t)p2 < 0 || p2 < 0x10000)) vt = YES;
                    }
                    if (!vt) {
                        NSMutableDictionary *d = var_((uint64_t)(uintptr_t)&w[st], b);
                        d[@"section"] = [NSString stringWithFormat:@"%s,%s", s->sg, s->sc];
                        d[@"count"] = @(run);
                        NSMutableArray *f = [NSMutableArray array];
                        for (uint64_t z = 0; z < 4 && z < run; z++) {
                            uint64_t tv = cxp(w[st + z]);
                            NSMutableDictionary *e = var_(tv, b);
                            NSString *n = vasn(&v, tb, sn, tv);
                            if (n) e[@"name"] = n;
                            [f addObject:e];
                        }
                        d[@"first"] = f;
                        [ht addObject:d];
                    }
                }
                run = 0;
            }
        }
        uint32_t fn = vafc(&v, NULL, 0);
        uint64_t *fa = (uint64_t *)malloc(sizeof(uint64_t) * (fn + 1));
        if (fa) vafc(&v, fa, fn);
        const uint32_t *ip = (const uint32_t *)(uintptr_t)xa;
        uint64_t ni = (xe - xa) / 4;
        uint32_t nd = 0;
        for (uint64_t k = 6; k < ni; k++) {
            uint32_t x = ip[k];
            BOOL br = (x & 0xFFFFFC1F) == 0xD61F0000 || (x & 0xFFFFFC1F) == 0xD63F0000 || (x & 0xFFFFFC00) == 0xD71F0800 || (x & 0xFFFFFC00) == 0xD73F0800;
            if (!br) continue;
            uint32_t rn = (x >> 5) & 31;
            BOOL hit = NO;
            for (int z = 1; z <= 6; z++) {
                uint32_t p = ip[k - z];
                if ((p & 0xFFE0FC00) == 0xF8607800 && (p & 31) == rn) { hit = YES; break; }
            }
            if (!hit) continue;
            nd++;
            if (dl.count >= cap) continue;
            uint64_t site = xa + k * 4, fs = 0, fe = 0;
            if (fa && fn) {
                uint32_t lo = 0, hi = fn;
                uint64_t st = site - v.sl;
                while (lo < hi) { uint32_t m = (lo + hi) / 2; if (fa[m] <= st) lo = m + 1; else hi = m; }
                if (lo) { fs = fa[lo - 1] + v.sl; fe = lo < fn ? fa[lo] + v.sl : xe; }
            }
            BOOL lp = NO;
            if (fs && fe > fs) {
                uint64_t a = fs, c = 0;
                while (a < fe && c++ < 8000) {
                    uint32_t y = *(const uint32_t *)(uintptr_t)a;
                    int64_t im = 0; BOOL bc = NO;
                    if ((y & 0xFC000000) == 0x14000000) { im = (int32_t)(y << 6) >> 6; bc = YES; }
                    else if ((y & 0xFF000010) == 0x54000000 || (y & 0x7E000000) == 0x34000000) { im = (int32_t)(y << 8) >> 13; bc = YES; }
                    if (bc && im < 0) {
                        int64_t tg = (int64_t)a + im * 4;
                        if (tg >= (int64_t)fs && tg <= (int64_t)site && a >= site) { lp = YES; break; }
                    }
                    a += 4;
                }
            }
            NSMutableDictionary *d = var_(site, b);
            d[@"register"] = @(rn); d[@"loop"] = @(lp);
            if (fs) {
                d[@"functionVa"] = cxh(fs);
                NSString *n = vasn(&v, tb, sn, fs);
                if (n) d[@"function"] = n;
            }
            [dl addObject:d];
        }
        r[@"dispatchTotal"] = @(nd);
        uint32_t ntr = 0;
        for (uint32_t k = 0; k + 1 < fn && fa; k++) {
            uint64_t sz = fa[k + 1] - fa[k];
            if (sz < 4 || sz > 16) continue;
            uint64_t pc = fa[k] + v.sl, tg = 0;
            const uint32_t *f = (const uint32_t *)(uintptr_t)pc;
            NSString *kn = nil;
            if ((f[0] & 0xFC000000) == 0x14000000) {
                int64_t im = (int32_t)(f[0] << 6) >> 6;
                tg = pc + (uint64_t)(im * 4);
                kn = @"branch";
            } else if ((f[0] & 0x9F000000) == 0x90000000 && sz >= 12) {
                int64_t im = (int64_t)(((f[0] >> 5) & 0x7ffff) << 2 | ((f[0] >> 29) & 3));
                if (im & 0x100000) im |= ~0xfffffLL;
                uint64_t pg = (pc & ~0xfffULL) + (uint64_t)(im << 12);
                if ((f[1] & 0xFF800000) == 0x91000000) {
                    tg = pg + (((f[1] >> 10) & 0xfff) << (((f[1] >> 22) & 1) ? 12 : 0));
                    kn = @"adrp-br";
                } else if ((f[1] & 0xFFC00000) == 0xF9400000) {
                    uint64_t sl = pg + (((f[1] >> 10) & 0xfff) << 3), w;
                    if (hrd((const void *)(uintptr_t)sl, &w, 8)) { tg = cxp(w); kn = @"got-stub"; }
                }
            }
            if (!kn) continue;
            ntr++;
            if (tr.count >= cap) continue;
            NSMutableDictionary *d = var_(pc, b);
            d[@"kind"] = kn; d[@"size"] = @(sz); d[@"target"] = cxh(tg);
            NSString *n = vasn(&v, tb, sn, tg);
            if (n) d[@"targetName"] = n;
            NSString *n2 = vasn(&v, tb, sn, pc);
            if (n2) d[@"name"] = n2;
            [tr addObject:d];
        }
        r[@"trampolineTotal"] = @(ntr);
        if (fa) free(fa);
    }
    uint32_t hist[256];
    for (int i = 0; i < v.nc; i++) {
        const struct vcs *s = &v.sc[i];
        uint32_t ty = s->fl & SECTION_TYPE;
        if (ty == S_ZEROFILL || ty == S_GB_ZEROFILL || ty == S_THREAD_LOCAL_ZEROFILL || s->sz < 4096 || !strcmp(s->sg, "__LINKEDIT")) continue;
        const uint8_t *p = (const uint8_t *)(uintptr_t)(s->ad + v.sl);
        uint64_t nc = s->sz / 4096;
        double sum = 0, mx = 0;
        uint32_t hi = 0;
        NSMutableArray *hot = [NSMutableArray array];
        for (uint64_t c = 0; c < nc; c++) {
            memset(hist, 0, sizeof(hist));
            const uint8_t *q = p + c * 4096;
            for (int z = 0; z < 4096; z++) hist[q[z]]++;
            double en = 0;
            for (int z = 0; z < 256; z++) if (hist[z]) { double f = hist[z] / 4096.0; en -= f * log2(f); }
            sum += en;
            if (en > mx) mx = en;
            if (en > 7.3) { hi++; if (hot.count < 8) [hot addObject:cxh((uint64_t)(uintptr_t)q)]; }
        }
        double avg = nc ? sum / nc : 0;
        if ((avg > 7.0 || hi >= 4) && he.count < cap) {
            NSMutableDictionary *d = var_(s->ad + v.sl, b);
            d[@"section"] = [NSString stringWithFormat:@"%s,%s", s->sg, s->sc];
            d[@"size"] = @(s->sz); d[@"avgEntropy"] = @(round(avg * 1000) / 1000); d[@"maxEntropy"] = @(round(mx * 1000) / 1000);
            d[@"highPages"] = @(hi); d[@"pages"] = @(nc); d[@"hotPages"] = hot;
            [he addObject:d];
        }
    }
    if (tb) free(tb);
    r[@"handlerTables"] = ht; r[@"dispatchLoops"] = dl; r[@"highEntropy"] = he; r[@"trampolines"] = tr; r[@"wxSegments"] = wx;
    if (v.en) r[@"encrypted"] = @(v.en->cryptid != 0);
    return r;
}
static inline NSArray * _Nonnull vawx(uint32_t cap) {
    NSMutableArray *o = [NSMutableArray array];
    vm_address_t a = 0;
    for (int n = 0; n < 400000 && o.count < cap; n++) {
        vm_size_t sz = 0;
        vm_region_basic_info_data_64_t inf;
        mach_msg_type_number_t cnt = VM_REGION_BASIC_INFO_COUNT_64;
        mach_port_t on = 0;
        if (vm_region_64(mach_task_self(), &a, &sz, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&inf, &cnt, &on) != KERN_SUCCESS) break;
        if ((inf.protection & VM_PROT_WRITE) && (inf.protection & VM_PROT_EXECUTE)) {
            NSMutableDictionary *d = [NSMutableDictionary dictionary];
            d[@"start"] = cxh(a); d[@"end"] = cxh(a + sz); d[@"size"] = @(sz);
            d[@"prot"] = vapr(inf.protection); d[@"maxprot"] = vapr(inf.max_protection); d[@"shared"] = @(inf.shared != 0);
            Dl_info di;
            if (dladdr((const void *)a, &di) && di.dli_fname) d[@"image"] = cxs(di.dli_fname);
            [o addObject:d];
        }
        if (!sz) break;
        a += sz;
    }
    return o;
}
#endif
