#ifndef OCB_
#define OCB_
#import <objc/runtime.h>
#import <objc/message.h>
#import <dlfcn.h>
#import <mach/mach.h>
#import <mach-o/dyld.h>
#import <mach-o/loader.h>
#import <mach-o/getsect.h>
#import <mach-o/nlist.h>
#import <string.h>
#import <strings.h>
#import <malloc/malloc.h>
#import <pthread.h>
#import <sys/utsname.h>
#import <sys/sysctl.h>
#import <unistd.h>
#import <UIKit/UIKit.h>
static inline BOOL hsfn(const char * _Nonnull n) {
    if (!n || n[0] == '\0') return NO;
    if (strstr(n, "Dealloc")) return NO;
    if (strstr(n, "Zombie")) return NO;
    if (strstr(n, "Ghost")) return NO;
    if (strstr(n, "Forwarding")) return NO;
    if (strstr(n, "Block_layout")) return NO;
    if (strstr(n, "__NSCF")) return NO;
    if (strstr(n, "MessageBuilder")) return NO;
    if (strstr(n, "__NSAtom")) return NO;
    if (strstr(n, "_NSInvocation")) return NO;
    if (strstr(n, "Handler") && strstr(n, "__NS")) return NO;
    if (strstr(n, "KVO") && strstr(n, "Internal")) return NO;
    return YES;
}
static inline Class _Nullable hmcl(Class _Nonnull cls) {
    return objc_getMetaClass(class_getName(cls));
}
static inline BOOL hsfc(Class _Nonnull cls) {
    return hsfn(class_getName(cls));
}
static inline BOOL hhmp(const char * _Nullable p) {
    if (!p) return NO;
    if (strncmp(p, "/System/", 8) == 0 || strncmp(p, "/usr/", 5) == 0) return NO;
    for (const char *q = p; *q; q++) {
        if ((q[0] == 'h' || q[0] == 'H') && strncasecmp(q, "hermes", 6) == 0) return YES;
    }
    return NO;
}
static inline BOOL hcin(Class _Nonnull cls) {
    const char *im = class_getImageName(cls);
    if (hhmp(im)) return YES;
    Class c = cls;
    for (int i = 0; i < 64 && c; i++) {
        const char *n = class_getName(c);
        if (n && (strcmp(n, "NSObject") == 0 || strcmp(n, "NSProxy") == 0)) return YES;
        c = class_getSuperclass(c);
    }
    return NO;
}
static inline unsigned int hmth(Class _Nonnull cls, Method _Nullable * _Nullable * _Nonnull out) {
    *out = NULL;
    if (!hcin(cls)) return 0;
    unsigned int cnt = 0;
    *out = class_copyMethodList(cls, &cnt);
    return cnt;
}
static inline unsigned int hprp(Class _Nonnull cls, objc_property_t _Nullable * _Nullable * _Nonnull out) {
    unsigned int cnt = 0;
    @try {
        *out = class_copyPropertyList(cls, &cnt);
    } @catch (__unused NSException *e) {
        *out = NULL;
        cnt = 0;
    }
    return cnt;
}
static inline unsigned int hivr(Class _Nonnull cls, Ivar _Nullable * _Nullable * _Nonnull out) {
    unsigned int cnt = 0;
    @try {
        *out = class_copyIvarList(cls, &cnt);
    } @catch (__unused NSException *e) {
        *out = NULL;
        cnt = 0;
    }
    return cnt;
}
static inline BOOL hswc(Class _Nonnull cls) {
    uintptr_t bits = *(uintptr_t *)((char *)(__bridge void *)cls + 32);
    return (bits & 3) != 0;
}
static inline NSArray * _Nonnull hprt(Class _Nonnull cls) {
    NSMutableArray *out = [NSMutableArray array];
    unsigned int n = 0;
    Protocol * __unsafe_unretained *l = class_copyProtocolList(cls, &n);
    for (unsigned int i = 0; i < n; i++) if (l[i]) [out addObject:l[i]];
    if (l) free(l);
    return out;
}
static inline NSArray * _Nonnull hpmt(Protocol * _Nonnull p, BOOL req, BOOL inst) {
    NSMutableArray *out = [NSMutableArray array];
    unsigned int n = 0;
    struct objc_method_description *l = protocol_copyMethodDescriptionList(p, req, inst, &n);
    for (unsigned int i = 0; i < n; i++) {
        [out addObject:@{@"name": NSStringFromSelector(l[i].name) ?: @"", @"types": l[i].types ? @(l[i].types) : @""}];
    }
    if (l) free(l);
    return out;
}
static inline NSDictionary * _Nonnull hpin(Protocol * _Nonnull p) {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    d[@"name"] = @(protocol_getName(p));
    NSMutableArray *adpt = [NSMutableArray array];
    unsigned int n = 0;
    Protocol * __unsafe_unretained *l = protocol_copyProtocolList(p, &n);
    for (unsigned int i = 0; i < n; i++) [adpt addObject:@(protocol_getName(l[i]))];
    if (l) free(l);
    d[@"adopts"] = adpt;
    d[@"reqInst"] = hpmt(p, YES, YES);
    d[@"reqClass"] = hpmt(p, YES, NO);
    d[@"optInst"] = hpmt(p, NO, YES);
    d[@"optClass"] = hpmt(p, NO, NO);
    NSMutableArray *prps = [NSMutableArray array];
    unsigned int pn = 0;
    objc_property_t *pl = protocol_copyPropertyList(p, &pn);
    for (unsigned int i = 0; i < pn; i++) {
        const char *a = property_getAttributes(pl[i]);
        [prps addObject:@{@"name": @(property_getName(pl[i])), @"attributes": a ? @(a) : @""}];
    }
    if (pl) free(pl);
    d[@"properties"] = prps;
    return d;
}
static inline NSArray * _Nonnull hicl(const char * _Nonnull path) {
    NSMutableArray *out = [NSMutableArray array];
    unsigned int n = 0;
    const char **l = objc_copyClassNamesForImage(path, &n);
    for (unsigned int i = 0; i < n; i++) {
        NSString *s = hsfn(l[i]) ? [NSString stringWithUTF8String:l[i]] : nil;
        if (s) [out addObject:s];
    }
    if (l) free(l);
    return out;
}
static inline NSArray * _Nonnull htg(UIControl * _Nonnull c) {
    @try { return c.allTargets.allObjects ?: @[]; } @catch (NSException *e) { return @[]; }
}
static inline NSSet * _Nonnull hcnm(void) {
    NSMutableSet *out = [NSMutableSet set];
    int tot = objc_getClassList(NULL, 0);
    if (tot <= 0) return out;
    Class *buf = (Class *)malloc(sizeof(Class) * tot);
    if (!buf) return out;
    int cnt = MIN(objc_getClassList(buf, tot), tot);
    for (int i = 0; i < cnt; i++) {
        const char *n = class_getName(buf[i]);
        NSString *s = n ? [NSString stringWithUTF8String:n] : nil;
        if (s) [out addObject:s];
    }
    free(buf);
    return out;
}
static inline NSDictionary * _Nonnull hiin(uint32_t idx) {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(idx);
    if (!h || h->magic != MH_MAGIC_64) return d;
    d[@"filetype"] = @(h->filetype);
    d[@"cpu"] = @(h->cputype);
    d[@"cpusub"] = @(h->cpusubtype & ~CPU_SUBTYPE_MASK);
    const uint8_t *p = (const uint8_t *)(h + 1);
    for (uint32_t i = 0; i < h->ncmds; i++) {
        const struct load_command *lc = (const struct load_command *)p;
        if (lc->cmd == LC_UUID) {
            const uint8_t *u = ((const struct uuid_command *)lc)->uuid;
            d[@"uuid"] = [[NSUUID alloc] initWithUUIDBytes:u].UUIDString;
        } else if (lc->cmd == LC_ENCRYPTION_INFO_64) {
            const struct encryption_info_command_64 *e = (const struct encryption_info_command_64 *)lc;
            d[@"cryptid"] = @(e->cryptid);
            d[@"cryptoff"] = @(e->cryptoff);
            d[@"cryptsize"] = @(e->cryptsize);
        } else if (lc->cmd == LC_SOURCE_VERSION) {
            d[@"srcver"] = @(((const struct source_version_command *)lc)->version);
        }
        p += lc->cmdsize;
    }
    d[@"ncmds"] = @(h->ncmds);
    return d;
}
static inline NSArray * _Nonnull hsel(uint32_t idx, uint32_t lim) {
    NSMutableArray *out = [NSMutableArray array];
    const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(idx);
    if (!h) return out;
    const char *segs[] = {"__DATA", "__DATA_CONST", "__DATA_DIRTY"};
    for (int s = 0; s < 3; s++) {
        unsigned long sz = 0;
        uint8_t *data = getsectiondata(h, segs[s], "__objc_selrefs", &sz);
        if (!data || !sz) continue;
        const char **refs = (const char **)data;
        unsigned long n = sz / sizeof(char *);
        for (unsigned long i = 0; i < n && out.count < lim; i++) {
            if (refs[i]) [out addObject:@(refs[i])];
        }
        break;
    }
    return out;
}
struct hbd { unsigned long rsv; unsigned long size; };
struct hbk { void *isa; int flg; int rsv; void *inv; struct hbd *desc; };
static inline BOOL hisb(id _Nullable o) {
    static Class bc; if (!bc) bc = NSClassFromString(@"NSBlock");
    return o && bc && [o isKindOfClass:bc];
}
static inline NSString * _Nullable hbsg(id _Nullable b) {
    if (!hisb(b)) return nil;
    struct hbk *blk = (__bridge struct hbk *)b;
    if (!(blk->flg & (1 << 30))) return nil;
    uint8_t *p = (uint8_t *)blk->desc + sizeof(struct hbd);
    if (blk->flg & (1 << 25)) p += 2 * sizeof(void *);
    const char *sig = *(const char **)p;
    return sig ? @(sig) : nil;
}
static inline const void * _Nullable hbin(id _Nullable b) {
    if (!hisb(b)) return NULL;
    return ((__bridge struct hbk *)b)->inv;
}
static inline id _Nullable hbcp(id _Nullable b) {
    if (!hisb(b)) return b;
    return [b copy];
}
static inline BOOL saf(void (^_Nonnull blk)(void)) {
    @try { blk(); return YES; }
    @catch (NSException *e) { NSLog(@"[Hexiar] saf: %@ %@", e.name, e.reason); return NO; }
}
typedef void (^hxb1)(id _Nullable);
typedef void (^hxb2)(id _Nullable, id _Nullable);
typedef void (^hxbi)(NSInteger, id _Nullable);
typedef void (^hxb3)(id _Nullable, id _Nullable, id _Nullable);
static inline id _Nullable hxw1(id _Nullable h, hxb1 _Nonnull pre) {
    if (!h) return nil;
    hxb1 o = (hxb1)h;
    return [^(id a) { pre(a); o(a); } copy];
}
static inline id _Nullable hxw2(id _Nullable h, hxb2 _Nonnull pre) {
    if (!h) return nil;
    hxb2 o = (hxb2)h;
    return [^(id a, id b) { pre(a, b); o(a, b); } copy];
}
static inline id _Nullable hxwi(id _Nullable h, hxbi _Nonnull pre) {
    if (!h) return nil;
    hxbi o = (hxbi)h;
    return [^(NSInteger a, id b) { pre(a, b); o(a, b); } copy];
}
static inline id _Nullable hxw3(id _Nullable h, hxb3 _Nonnull pre) {
    if (!h) return nil;
    hxb3 o = (hxb3)h;
    return [^(id a, id b, id c) { pre(a, b, c); o(a, b, c); } copy];
}
static inline BOOL hxt(void (NS_NOESCAPE ^ _Nonnull f)(void)) {
    @try { f(); return YES; } @catch (NSException *e) { return NO; }
}
static inline NSArray * _Nonnull hthr(void) {
    NSMutableArray *out = [NSMutableArray array];
    thread_act_array_t th = NULL;
    mach_msg_type_number_t cnt = 0;
    if (task_threads(mach_task_self(), &th, &cnt) != KERN_SUCCESS) return out;
    for (mach_msg_type_number_t i = 0; i < cnt; i++) {
        thread_basic_info_data_t bi;
        mach_msg_type_number_t bc = THREAD_BASIC_INFO_COUNT;
        NSMutableDictionary *d = [NSMutableDictionary dictionary];
        d[@"id"] = @((unsigned)th[i]);
        if (thread_info(th[i], THREAD_BASIC_INFO, (thread_info_t)&bi, &bc) == KERN_SUCCESS) {
            d[@"cpu"] = @(bi.cpu_usage / 10.0);
            d[@"state"] = @(bi.run_state);
            d[@"idle"] = @((bi.flags & TH_FLAGS_IDLE) != 0);
            d[@"user"] = @(bi.user_time.seconds + bi.user_time.microseconds / 1e6);
            d[@"sys"] = @(bi.system_time.seconds + bi.system_time.microseconds / 1e6);
        }
        pthread_t pt = pthread_from_mach_thread_np(th[i]);
        if (pt) {
            char nm[64] = {0};
            if (pthread_getname_np(pt, nm, sizeof(nm)) == 0 && nm[0]) d[@"name"] = @(nm);
        }
        [out addObject:d];
        mach_port_deallocate(mach_task_self(), th[i]);
    }
    vm_deallocate(mach_task_self(), (vm_address_t)th, cnt * sizeof(thread_t));
    return out;
}
static inline NSDictionary * _Nonnull hmal(void) {
    malloc_statistics_t st;
    memset(&st, 0, sizeof(st));
    malloc_zone_statistics(NULL, &st);
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    d[@"blocks"] = @(st.blocks_in_use);
    d[@"inUse"] = @(st.size_in_use);
    d[@"maxInUse"] = @(st.max_size_in_use);
    d[@"allocated"] = @(st.size_allocated);
    task_vm_info_data_t vi;
    mach_msg_type_number_t c = TASK_VM_INFO_COUNT;
    if (task_info(mach_task_self(), TASK_VM_INFO, (task_info_t)&vi, &c) == KERN_SUCCESS) {
        d[@"footprint"] = @(vi.phys_footprint);
        d[@"virtual"] = @(vi.virtual_size);
        d[@"resident"] = @(vi.resident_size);
    }
    return d;
}
static inline NSString * _Nonnull hmac(void) {
    struct utsname u;
    uname(&u);
    return @(u.machine);
}
static inline id _Nullable hkvc(id _Nonnull o, NSString * _Nonnull k) {
    @try { return [o valueForKey:k]; } @catch (...) { return nil; }
}
static inline BOOL hskv(id _Nonnull o, NSString * _Nonnull k, id _Nullable v) {
    @try { [o setValue:v forKey:k]; return YES; } @catch (...) { return NO; }
}
static inline NSString * _Nullable hdem(const char * _Nullable n) {
    if (!n || !n[0]) return nil;
    if (n[0] == '_') n++;
    if (strncmp(n, "_Z", 2) != 0) return nil;
    typedef char *(*dmf)(const char *, char *, size_t *, int *);
    static dmf f; static int done;
    if (!done) { done = 1; f = (dmf)dlsym(RTLD_DEFAULT, "__cxa_demangle"); }
    if (!f) return nil;
    int st = 0;
    char *r = f(n, NULL, NULL, &st);
    if (!r) return nil;
    NSString *o = st == 0 ? @(r) : nil;
    free(r);
    return o;
}
static inline NSArray * _Nonnull hsym(uint32_t idx, uint32_t lim) {
    NSMutableArray *out = [NSMutableArray array];
    const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(idx);
    if (!h || h->magic != MH_MAGIC_64) return out;
    intptr_t sld = _dyld_get_image_vmaddr_slide(idx);
    uint64_t tvm = 0, lvm = 0, lfo = 0;
    const struct symtab_command *st = NULL;
    const uint8_t *p = (const uint8_t *)(h + 1);
    for (uint32_t i = 0; i < h->ncmds; i++) {
        const struct load_command *lc = (const struct load_command *)p;
        if (lc->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
            if (strncmp(sg->segname, "__TEXT", 16) == 0) tvm = sg->vmaddr;
            else if (strncmp(sg->segname, "__LINKEDIT", 16) == 0) { lvm = sg->vmaddr; lfo = sg->fileoff; }
        } else if (lc->cmd == LC_SYMTAB) {
            st = (const struct symtab_command *)lc;
        }
        p += lc->cmdsize;
    }
    if (!st || !lvm || !st->nsyms) return out;
    uint8_t *lb = (uint8_t *)(lvm + sld) - lfo;
    const struct nlist_64 *nl = (const struct nlist_64 *)(lb + st->symoff);
    const char *str = (const char *)(lb + st->stroff);
    for (uint32_t i = 0; i < st->nsyms && out.count < lim; i++) {
        if (nl[i].n_type & N_STAB) continue;
        if ((nl[i].n_type & N_TYPE) != N_SECT) continue;
        if (nl[i].n_un.n_strx >= st->strsize) continue;
        const char *nm = str + nl[i].n_un.n_strx;
        if (!nm[0]) continue;
        NSMutableDictionary *d = [NSMutableDictionary dictionaryWithCapacity:4];
        d[@"name"] = @(nm);
        d[@"offset"] = @(nl[i].n_value - tvm);
        d[@"ext"] = @((nl[i].n_type & N_EXT) != 0);
        NSString *dm = hdem(nm);
        if (dm) d[@"demangled"] = dm;
        [out addObject:d];
    }
    return out;
}
static inline BOOL hrd(const void * _Nullable a, void * _Nonnull out, size_t n) {
    if (!a) return NO;
    vm_size_t got = 0;
    return vm_read_overwrite(mach_task_self(), (vm_address_t)a, n, (vm_address_t)out, &got) == KERN_SUCCESS && got == n;
}
static inline NSString * _Nullable hrds(const void * _Nullable a, size_t max) {
    if (!a) return nil;
    char buf[512];
    size_t n = 0;
    while (n < max && n < sizeof(buf) - 1) {
        size_t pg = 0x4000 - (((uintptr_t)a + n) & 0x3fff);
        size_t c = MIN(MIN(pg, 64), max - n);
        if (!hrd((const char *)a + n, buf + n, c)) return nil;
        for (size_t i = 0; i < c; i++) if (buf[n + i] == 0) { return [[NSString alloc] initWithBytes:buf length:n + i encoding:NSUTF8StringEncoding]; }
        n += c;
    }
    return [[NSString alloc] initWithBytes:buf length:n encoding:NSUTF8StringEncoding];
}
static inline const void * _Nullable hrlp(const void * _Nonnull base, BOOL ind) {
    int32_t v;
    if (!hrd(base, &v, 4) || !v) return NULL;
    uintptr_t t = (uintptr_t)base + (intptr_t)(ind ? (v & ~1) : v);
    if (ind && (v & 1)) {
        void *q;
        if (!hrd((void *)t, &q, sizeof(q))) return NULL;
        return q;
    }
    return (const void *)t;
}
static inline NSString * _Nullable hctx(const void * _Nullable d, int dpth) {
    if (!d || dpth > 6) return nil;
    uint32_t fl;
    if (!hrd(d, &fl, 4)) return nil;
    unsigned k = fl & 0x1f;
    const void *par = hrlp((const char *)d + 4, YES);
    NSString *pn = hctx(par, dpth + 1);
    if (k == 0 || k == 3 || k == 16 || k == 17 || k == 18) {
        NSString *n = hrds(hrlp((const char *)d + 8, NO), 256);
        if (!n.length) return pn;
        return pn.length ? [NSString stringWithFormat:@"%@.%@", pn, n] : n;
    }
    return pn;
}
static inline NSString * _Nonnull hsty(const void * _Nullable a) {
    if (!a) return @"";
    char b[256];
    size_t n = 0;
    NSMutableString *o = [NSMutableString string];
    while (n < sizeof(b)) {
        uint8_t c;
        if (!hrd((const char *)a + n, &c, 1)) break;
        if (c == 0) break;
        if (c >= 0x20 && c < 0x7f) { [o appendFormat:@"%c", c]; n++; continue; }
        if (c == 1 || c == 2) {
            const char *p = (const char *)a + n + 1;
            int32_t v;
            if (!hrd(p, &v, 4)) break;
            const void *t = (const char *)p + v;
            if (c == 2) { void *q; if (!hrd(t, &q, 8)) { n += 5; continue; } t = q; }
            NSString *nm = hctx(t, 0);
            [o appendFormat:@"<%@>", nm ?: @"?"];
            n += 5;
        } else if (c >= 3 && c <= 0x17) {
            [o appendString:@"<ref>"]; n += 5;
        } else if (c >= 0x18 && c <= 0x1f) {
            [o appendString:@"<ref>"]; n += 9;
        } else { n++; }
    }
    return o;
}
static inline NSDictionary * _Nonnull hswf(uint32_t idx, uint32_t cap) {
    NSMutableDictionary *r = [NSMutableDictionary dictionary];
    const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(idx);
    if (!h || h->magic != MH_MAGIC_64) return r;
    unsigned long sz = 0;
    uint8_t *t = getsectiondata(h, "__TEXT", "__swift5_types", &sz);
    NSMutableArray *typs = [NSMutableArray array];
    unsigned long tsz = 0;
    uintptr_t tbs = (uintptr_t)getsegmentdata(h, "__TEXT", &tsz);
    if (t && sz) {
        const int32_t *e = (const int32_t *)t;
        for (unsigned long i = 0; i < sz / 4 && typs.count < cap; i++) {
            if (!e[i]) continue;
            const char *d = (const char *)&e[i] + e[i];
            uint32_t fl;
            if (!hrd(d, &fl, 4)) continue;
            unsigned k = fl & 0x1f;
            NSMutableDictionary *o = [NSMutableDictionary dictionary];
            o[@"kind"] = k == 16 ? @"class" : k == 17 ? @"struct" : k == 18 ? @"enum" : @(k);
            o[@"name"] = hctx(d, 0) ?: @"?";
            if (k == 16 || k == 17 || k == 18) {
                const void *fd = hrlp(d + 16, NO);
                uint32_t hd[4];
                if (fd && hrd((const char *)fd + 8, hd, sizeof(hd))) {
                    uint16_t fk = hd[0] & 0xffff, rs = hd[0] >> 16;
                    uint32_t nf = hd[1];
                    NSMutableArray *fs = [NSMutableArray array];
                    if (rs == 12 && nf < 400) {
                        for (uint32_t j = 0; j < nf; j++) {
                            const char *rec = (const char *)fd + 16 + j * 12;
                            uint32_t rf;
                            if (!hrd(rec, &rf, 4)) break;
                            NSString *fn = hrds(hrlp(rec + 8, NO), 128) ?: @"";
                            NSString *ft = hsty(hrlp(rec + 4, NO));
                            [fs addObject:@{@"name": fn, @"type": ft, @"var": @((rf & 2) != 0), @"indirect": @((rf & 1) != 0)}];
                        }
                    }
                    o[@"fieldKind"] = @(fk);
                    o[@"fields"] = fs;
                }
            }
            if (k == 16) {
                uint32_t cd[11];
                if (hrd(d, cd, sizeof(cd))) {
                    BOOL gen = (cd[0] & 0x80) != 0;
                    uint32_t ks = cd[0] >> 16;
                    o[@"flags"] = [NSString stringWithFormat:@"0x%x", cd[0]];
                    o[@"generic"] = @(gen);
                    o[@"fieldCount"] = @(cd[9]);
                    o[@"actor"] = @((ks & 0x80) != 0);
                    if (cd[5]) {
                        const void *sp = hrlp(d + 20, NO);
                        NSString *sn = sp ? hsty(sp) : nil;
                        if ([sn hasPrefix:@"<"] && [sn hasSuffix:@">"]) sn = [sn substringWithRange:NSMakeRange(1, sn.length - 2)];
                        if (sn.length) o[@"superclass"] = sn;
                    }
                    unsigned mi = ks & 3;
                    if ((ks & 0x8000) && !gen && !(ks & 0x2000) && mi <= 1 && tsz) {
                        const char *vp = d + 44 + (mi == 1 ? 12 : 0);
                        uint32_t vh[2];
                        if (hrd(vp, vh, 8) && vh[1] > 0 && vh[1] <= 2048) {
                            NSMutableArray *vt = [NSMutableArray array];
                            BOOL ok = YES;
                            for (uint32_t q = 0; q < vh[1] && ok; q++) {
                                const char *ep = vp + 8 + q * 8;
                                uint32_t ef; int32_t ei;
                                if (!hrd(ep, &ef, 4) || !hrd(ep + 4, &ei, 4)) { ok = NO; break; }
                                if (!ei) continue;
                                uintptr_t tg = (uintptr_t)(ep + 4) + (intptr_t)ei;
                                if (tg < tbs || tg >= tbs + tsz) { ok = NO; break; }
                                static const char *kn[] = {"method", "init", "getter", "setter", "modify", "read"};
                                unsigned kd = ef & 0xf;
                                NSMutableDictionary *me = [NSMutableDictionary dictionaryWithObjectsAndKeys:
                                    (id)(kd < 6 ? @(kn[kd]) : @(kd)), @"kind", @((ef & 0x10) != 0), @"instance",
                                    [NSString stringWithFormat:@"0x%lx", (unsigned long)(tg - (uintptr_t)h)], @"off", nil];
                                Dl_info di;
                                if (dladdr((void *)tg, &di) && di.dli_sname && (uintptr_t)di.dli_saddr == tg) me[@"symbol"] = @(di.dli_sname);
                                [vt addObject:me];
                            }
                            if (ok && vt.count) o[@"vtable"] = vt;
                        }
                    }
                }
            }
            [typs addObject:o];
        }
    }
    r[@"types"] = typs;
    NSMutableArray *prts = [NSMutableArray array];
    t = getsectiondata(h, "__TEXT", "__swift5_protos", &sz);
    if (t && sz) {
        const int32_t *e = (const int32_t *)t;
        for (unsigned long i = 0; i < sz / 4 && prts.count < cap; i++) {
            if (!e[i]) continue;
            NSString *n = hctx((const char *)&e[i] + e[i], 0);
            if (n) [prts addObject:n];
        }
    }
    r[@"protocols"] = prts;
    NSMutableArray *cnfs = [NSMutableArray array];
    t = getsectiondata(h, "__TEXT", "__swift5_proto", &sz);
    if (t && sz) {
        const int32_t *e = (const int32_t *)t;
        for (unsigned long i = 0; i < sz / 4 && cnfs.count < cap * 2; i++) {
            if (!e[i]) continue;
            const char *d = (const char *)&e[i] + e[i];
            const void *pd = hrlp(d, YES);
            uint32_t fl;
            if (!hrd(d + 12, &fl, 4) || !pd) continue;
            uint32_t pf;
            if (!hrd(pd, &pf, 4) || (pf & 0x1f) != 3) continue;
            NSString *pn = hctx(pd, 0);
            unsigned tk = (fl >> 3) & 7;
            NSString *tn = nil;
            const void *tr = hrlp(d + 4, tk == 1 || tk == 3);
            if (tk == 0 || tk == 1) tn = hctx(tr, 0);
            else if (tk == 2) tn = hrds(tr, 256);
            if (pn) [cnfs addObject:@{@"type": tn ?: @"?", @"protocol": pn, @"retroactive": @((fl & (1 << 6)) != 0)}];
        }
    }
    r[@"conformances"] = cnfs;
    return r;
}
static inline NSArray * _Nonnull himp(uint32_t idx, uint32_t lim) {
    NSMutableArray *out = [NSMutableArray array];
    const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(idx);
    if (!h || h->magic != MH_MAGIC_64) return out;
    intptr_t sld = _dyld_get_image_vmaddr_slide(idx);
    uint64_t lvm = 0, lfo = 0;
    const struct symtab_command *st = NULL;
    const uint8_t *p = (const uint8_t *)(h + 1);
    for (uint32_t i = 0; i < h->ncmds; i++) {
        const struct load_command *lc = (const struct load_command *)p;
        if (lc->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
            if (strncmp(sg->segname, "__LINKEDIT", 16) == 0) { lvm = sg->vmaddr; lfo = sg->fileoff; }
        } else if (lc->cmd == LC_SYMTAB) st = (const struct symtab_command *)lc;
        p += lc->cmdsize;
    }
    if (!st || !lvm || !st->nsyms) return out;
    uint8_t *lb = (uint8_t *)(lvm + sld) - lfo;
    const struct nlist_64 *nl = (const struct nlist_64 *)(lb + st->symoff);
    const char *str = (const char *)(lb + st->stroff);
    for (uint32_t i = 0; i < st->nsyms && out.count < lim; i++) {
        if (nl[i].n_type & N_STAB) continue;
        if ((nl[i].n_type & N_TYPE) != N_UNDF || !(nl[i].n_type & N_EXT)) continue;
        if (nl[i].n_un.n_strx >= st->strsize) continue;
        const char *nm = str + nl[i].n_un.n_strx;
        if (nm[0]) [out addObject:@(nm)];
    }
    return out;
}
static inline NSDictionary * _Nonnull hscn(uint32_t idx, NSArray * _Nonnull ndls) {
    NSMutableDictionary *out = [NSMutableDictionary dictionary];
    const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(idx);
    if (!h || h->magic != MH_MAGIC_64) return out;
    const char *secs[][2] = {{"__TEXT", "__cstring"}, {"__TEXT", "__objc_methname"}, {"__TEXT", "__objc_classname"}, {"__TEXT", "__swift5_reflstr"}};
    NSUInteger nn = ndls.count;
    unsigned long seen = 0;
    const char **nd = (const char **)calloc(nn, sizeof(char *));
    for (NSUInteger i = 0; i < nn; i++) nd[i] = [ndls[i] UTF8String];
    for (int s = 0; s < (int)(sizeof(secs) / sizeof(secs[0])); s++) {
        unsigned long sz = 0;
        const char *d = (const char *)getsectiondata(h, secs[s][0], secs[s][1], &sz);
        if (!d || !sz) continue;
        const char *e = d + sz;
        while (d < e && seen < 1500000) {
            seen++;
            size_t l = strnlen(d, e - d);
            if (l >= 3) {
                for (NSUInteger i = 0; i < nn; i++) {
                    if (!nd[i]) continue;
                    if (l < 4096 && strcasestr(d, nd[i])) {
                        NSMutableDictionary *m = out[ndls[i]];
                        if (!m) { m = [NSMutableDictionary dictionaryWithDictionary:@{@"count": @0, @"samples": [NSMutableArray array]}]; out[ndls[i]] = m; }
                        m[@"count"] = @([m[@"count"] intValue] + 1);
                        NSMutableArray *sm = m[@"samples"];
                        if (sm.count < 3) { NSString *x = [[NSString alloc] initWithBytes:d length:MIN(l, 160) encoding:NSUTF8StringEncoding]; if (x) [sm addObject:x]; }
                    }
                }
            }
            d += l + 1;
        }
    }
    free(nd);
    return out;
}
static inline NSDictionary * _Nonnull himx(uint32_t idx) {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(idx);
    if (!h || h->magic != MH_MAGIC_64) return d;
    intptr_t sld = _dyld_get_image_vmaddr_slide(idx);
    d[@"flags"] = @(h->flags);
    d[@"pie"] = @((h->flags & MH_PIE) != 0);
    NSMutableArray *segs = [NSMutableArray array], *deps = [NSMutableArray array], *rp = [NSMutableArray array];
    uint64_t lvm = 0, lfo = 0;
    uint32_t cso = 0, css = 0;
    const uint8_t *p = (const uint8_t *)(h + 1);
    for (uint32_t i = 0; i < h->ncmds; i++) {
        const struct load_command *lc = (const struct load_command *)p;
        switch (lc->cmd) {
        case LC_SEGMENT_64: {
            const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
            char nm[17] = {0}; memcpy(nm, sg->segname, 16);
            NSMutableString *pr = [NSMutableString string];
            [pr appendString:(sg->initprot & VM_PROT_READ) ? @"r" : @"-"];
            [pr appendString:(sg->initprot & VM_PROT_WRITE) ? @"w" : @"-"];
            [pr appendString:(sg->initprot & VM_PROT_EXECUTE) ? @"x" : @"-"];
            [segs addObject:@{@"name": @(nm), @"addr": [NSString stringWithFormat:@"0x%llx", sg->vmaddr + sld], @"size": @(sg->vmsize), @"prot": pr, @"fileoff": @(sg->fileoff), @"filesize": @(sg->filesize)}];
            if (strcmp(nm, "__LINKEDIT") == 0) { lvm = sg->vmaddr; lfo = sg->fileoff; }
            break; }
        case LC_LOAD_DYLIB: case LC_LOAD_WEAK_DYLIB: case LC_REEXPORT_DYLIB: case LC_LAZY_LOAD_DYLIB: {
            const struct dylib_command *dc = (const struct dylib_command *)lc;
            [deps addObject:@{@"name": @((const char *)lc + dc->dylib.name.offset), @"weak": @(lc->cmd == LC_LOAD_WEAK_DYLIB), @"version": @(dc->dylib.current_version)}];
            break; }
        case LC_RPATH: [rp addObject:@((const char *)lc + ((const struct rpath_command *)lc)->path.offset)]; break;
        case LC_CODE_SIGNATURE: { const struct linkedit_data_command *l = (const void *)lc; cso = l->dataoff; css = l->datasize; break; }
        case LC_BUILD_VERSION: { const struct build_version_command *b = (const void *)lc; d[@"platform"] = @(b->platform); d[@"minos"] = [NSString stringWithFormat:@"%u.%u.%u", b->minos >> 16, (b->minos >> 8) & 0xff, b->minos & 0xff]; d[@"sdk"] = [NSString stringWithFormat:@"%u.%u.%u", b->sdk >> 16, (b->sdk >> 8) & 0xff, b->sdk & 0xff]; break; }
        case LC_ENCRYPTION_INFO_64: d[@"encrypted"] = @(((const struct encryption_info_command_64 *)lc)->cryptid != 0); break;
        }
        p += lc->cmdsize;
    }
    d[@"segments"] = segs; d[@"dependencies"] = deps; d[@"rpaths"] = rp;
    d[@"hasSignature"] = @(css > 0);
    if (css > 12 && lvm) {
        const uint8_t *sb = (const uint8_t *)(lvm + sld) - lfo + cso;
        uint32_t hd[3];
        if (hrd(sb, hd, 12) && CFSwapInt32BigToHost(hd[0]) == 0xfade0cc0) {
            uint32_t len = CFSwapInt32BigToHost(hd[1]), cnt = CFSwapInt32BigToHost(hd[2]);
            if (len > css || cnt > 32) len = 0;
            for (uint32_t i = 0; len && i < cnt; i++) {
                uint32_t ix[2];
                if (!hrd(sb + 12 + i * 8, ix, 8)) break;
                uint32_t off = CFSwapInt32BigToHost(ix[1]);
                uint32_t bh[2];
                if (off + 8 > len || !hrd(sb + off, bh, 8)) continue;
                uint32_t bm = CFSwapInt32BigToHost(bh[0]), bl = CFSwapInt32BigToHost(bh[1]);
                if (bm == 0xfade0c02 && bl >= 52 && bl < 65536) {
                    uint8_t cd[56] = {0};
                    if (!hrd(sb + off, cd, MIN(bl, 56u))) continue;
                    uint32_t ver = CFSwapInt32BigToHost(*(uint32_t *)(cd + 8)), fl = CFSwapInt32BigToHost(*(uint32_t *)(cd + 12));
                    uint32_t io = CFSwapInt32BigToHost(*(uint32_t *)(cd + 20));
                    d[@"cdFlags"] = [NSString stringWithFormat:@"0x%x", fl];
                    d[@"adhoc"] = @((fl & 2) != 0);
                    d[@"runtime"] = @((fl & 0x10000) != 0);
                    d[@"cdVersion"] = [NSString stringWithFormat:@"0x%x", ver];
                    d[@"hashType"] = @(cd[37]);
                    NSString *idn = hrds(sb + off + io, 200);
                    if (idn) d[@"identifier"] = idn;
                    if (ver >= 0x20200 && bl >= 52) {
                        uint32_t to = CFSwapInt32BigToHost(*(uint32_t *)(cd + 48));
                        if (to) { NSString *tm = hrds(sb + off + to, 40); if (tm) d[@"teamId"] = tm; }
                    }
                } else if (bm == 0xfade7171 && bl > 8 && bl < 262144) {
                    char *buf = malloc(bl);
                    if (buf && hrd(sb + off + 8, buf, bl - 8)) {
                        NSString *x = [[NSString alloc] initWithBytes:buf length:bl - 8 encoding:NSUTF8StringEncoding];
                        if (x) d[@"entitlementsXml"] = x;
                    }
                    free(buf);
                } else if (bm == 0xfade7172) d[@"derEntitlementsSize"] = @(bl);
            }
        }
    }
    return d;
}
static inline NSDictionary * _Nonnull hvmr(uint32_t lim) {
    NSMutableArray *out = [NSMutableArray array];
    vm_address_t a = 0;
    int rwx = 0, wx = 0, tot = 0;
    uint64_t exec = 0, wr = 0;
    while (1) {
        vm_size_t sz = 0;
        vm_region_basic_info_data_64_t bi;
        mach_msg_type_number_t c = VM_REGION_BASIC_INFO_COUNT_64;
        mach_port_t on;
        if (vm_region_64(mach_task_self(), &a, &sz, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&bi, &c, &on) != KERN_SUCCESS) break;
        tot++;
        int r = (bi.protection & VM_PROT_READ) != 0, w = (bi.protection & VM_PROT_WRITE) != 0, x = (bi.protection & VM_PROT_EXECUTE) != 0;
        if (x) exec += sz;
        if (w) wr += sz;
        if (w && x) wx++;
        if (r && w && x) rwx++;
        BOOL keep = x || (w && sz >= (1 << 20));
        if (keep && out.count < lim) {
            NSMutableDictionary *d = [NSMutableDictionary dictionary];
            d[@"start"] = [NSString stringWithFormat:@"0x%lx", (unsigned long)a];
            d[@"end"] = [NSString stringWithFormat:@"0x%lx", (unsigned long)(a + sz)];
            d[@"size"] = @(sz);
            d[@"prot"] = [NSString stringWithFormat:@"%c%c%c", r ? 'r' : '-', w ? 'w' : '-', x ? 'x' : '-'];
            int mp = bi.max_protection;
            d[@"max"] = [NSString stringWithFormat:@"%c%c%c", (mp & VM_PROT_READ) ? 'r' : '-', (mp & VM_PROT_WRITE) ? 'w' : '-', (mp & VM_PROT_EXECUTE) ? 'x' : '-'];
            d[@"shared"] = @(bi.shared);
            d[@"reserved"] = @(bi.reserved);
            Dl_info di;
            if (dladdr((void *)a, &di) && di.dli_fname) d[@"image"] = @(di.dli_fname);
            [out addObject:d];
        }
        a += sz;
        if (a == 0) break;
    }
    return @{@"regions": out, @"total": @(tot), @"writeExec": @(wx), @"readWriteExec": @(rwx), @"execBytes": @(exec), @"writableBytes": @(wr)};
}
static inline BOOL htrc(void) {
    int mib[4] = {CTL_KERN, KERN_PROC, KERN_PROC_PID, getpid()};
    struct kinfo_proc ki;
    memset(&ki, 0, sizeof(ki));
    size_t n = sizeof(ki);
    if (sysctl(mib, 4, &ki, &n, NULL, 0) != 0) return NO;
    return (ki.kp_proc.p_flag & 0x800) != 0;
}
static inline uint32_t hcsf(void) {
    typedef int (*cf)(pid_t, unsigned int, void *, size_t);
    static cf f; static int done;
    if (!done) { done = 1; f = (cf)dlsym(RTLD_DEFAULT, "csops"); }
    uint32_t fl = 0;
    if (f && f(getpid(), 0, &fl, sizeof(fl)) == 0) return fl;
    return 0;
}
static inline NSDictionary * _Nonnull hcch(void) {
    typedef const void *(*sf)(size_t *);
    static sf f; static int done;
    if (!done) { done = 1; f = (sf)dlsym(RTLD_DEFAULT, "_dyld_get_shared_cache_range"); }
    size_t l = 0;
    const void *b = f ? f(&l) : NULL;
    return @{@"base": [NSString stringWithFormat:@"0x%lx", (unsigned long)b], @"size": @(l)};
}
static inline BOOL hinc(uint32_t idx) {
    typedef const void *(*sf)(size_t *);
    static sf f; static int done;
    if (!done) { done = 1; f = (sf)dlsym(RTLD_DEFAULT, "_dyld_get_shared_cache_range"); }
    size_t l = 0;
    const void *b = f ? f(&l) : NULL;
    const void *h = _dyld_get_image_header(idx);
    return b && h >= b && (const char *)h < (const char *)b + l;
}
struct hi2 {
    int ok;
    int rdy;
    void *h;
    char img[1024];
    const void *(*dom)(void);
    const void **(*asms)(const void *, size_t *);
    const void *(*aimg)(const void *);
    const char *(*inm)(const void *);
    size_t (*icnt)(const void *);
    const void *(*icls)(const void *, size_t);
    const char *(*cnm)(const void *);
    const char *(*cns)(const void *);
    const void *(*cpar)(const void *);
    const void *(*cifs)(const void *, void **);
    const void *(*cmth)(const void *, void **);
    const void *(*cfld)(const void *, void **);
    const void *(*cprp)(const void *, void **);
    const char *(*mnm)(const void *);
    uint32_t (*mpc)(const void *);
    const void *(*mret)(const void *);
    uint32_t (*mflg)(const void *, uint32_t *);
    const char *(*fnm)(const void *);
    size_t (*fof)(const void *);
    const void *(*fty)(const void *);
    int (*ffl)(const void *);
    const char *(*pnm)(const void *);
    const void *(*pget)(const void *);
    const void *(*pset)(const void *);
    char *(*tnm)(const void *);
    void (*fre)(void *);
    void *(*snew)(const char *);
    void *(*tatt)(const void *);
    void (*tdet)(void *);
    const void *(*mpt)(const void *, uint32_t);
    uint32_t (*mprm)(const void *);
    const void *(*cfbn)(const void *, const char *, const char *);
    uint32_t (*cflg)(const void *, uint32_t *);
    const void *(*cfbi)(const void *, const char *, const char *);
    void *(*fsv)(const void *, void *);
    const void *(*oinv)(const void *, const void *, void **, const void **);
    void *(*obn)(const void *, uint32_t);
    const void *(*tcls)(const void *);
    size_t (*osz)(const void *);
    const void *(*cenm)(const void *);
    const void *(*cgti)(const void *);
    int (*cvt)(const void *);
};
static inline struct hi2 * _Nonnull i2g(void) {
    static struct hi2 s;
    return &s;
}
#define i2 (*i2g())
static inline const void * _Nullable i2sy(const char * _Nonnull n) {
    void *p = i2.h ? dlsym(i2.h, n) : NULL;
    return p ? p : dlsym(RTLD_DEFAULT, n);
}
#define I2R(f, n) i2.f = (__typeof__(i2.f))i2sy(n)
static inline BOOL i2ld(void) {
    if (i2.ok) return YES;
    const char *key[] = {"libil2cpp", "GameAssembly", "UnityFramework"};
    for (uint32_t i = 0; i < _dyld_image_count() && !i2.h; i++) {
        const char *n = _dyld_get_image_name(i);
        if (!n) continue;
        for (int k = 0; k < 3; k++) {
            if (!strstr(n, key[k])) continue;
            void *x = dlopen(n, RTLD_NOLOAD | RTLD_LAZY);
            if (x && dlsym(x, "il2cpp_domain_get")) {
                i2.h = x;
                strlcpy(i2.img, n, sizeof(i2.img));
                break;
            }
        }
    }
    const void *f = i2sy("il2cpp_domain_get");
    if (!f) return NO;
    if (!i2.img[0]) {
        Dl_info di;
        if (dladdr(f, &di) && di.dli_fname) strlcpy(i2.img, di.dli_fname, sizeof(i2.img));
    }
    I2R(dom, "il2cpp_domain_get");
    I2R(asms, "il2cpp_domain_get_assemblies");
    I2R(aimg, "il2cpp_assembly_get_image");
    I2R(inm, "il2cpp_image_get_name");
    I2R(icnt, "il2cpp_image_get_class_count");
    I2R(icls, "il2cpp_image_get_class");
    I2R(cnm, "il2cpp_class_get_name");
    I2R(cns, "il2cpp_class_get_namespace");
    I2R(cpar, "il2cpp_class_get_parent");
    I2R(cifs, "il2cpp_class_get_interfaces");
    I2R(cmth, "il2cpp_class_get_methods");
    I2R(cfld, "il2cpp_class_get_fields");
    I2R(cprp, "il2cpp_class_get_properties");
    I2R(mnm, "il2cpp_method_get_name");
    I2R(mpc, "il2cpp_method_get_param_count");
    I2R(mret, "il2cpp_method_get_return_type");
    I2R(mflg, "il2cpp_method_get_flags");
    I2R(fnm, "il2cpp_field_get_name");
    I2R(fof, "il2cpp_field_get_offset");
    I2R(fty, "il2cpp_field_get_type");
    I2R(ffl, "il2cpp_field_get_flags");
    I2R(pnm, "il2cpp_property_get_name");
    I2R(pget, "il2cpp_property_get_get_method");
    I2R(pset, "il2cpp_property_get_set_method");
    I2R(tnm, "il2cpp_type_get_name");
    I2R(fre, "il2cpp_free");
    I2R(snew, "il2cpp_string_new");
    I2R(tatt, "il2cpp_thread_attach");
    I2R(tdet, "il2cpp_thread_detach");
    I2R(mpt, "il2cpp_method_get_param");
    I2R(mprm, "il2cpp_method_get_param_count");
    I2R(cfbn, "il2cpp_class_from_name");
    I2R(cflg, "il2cpp_class_get_flags");
    I2R(cfbi, "il2cpp_class_from_il2cpp_type");
    I2R(fsv, "il2cpp_field_static_get_value");
    I2R(oinv, "il2cpp_runtime_invoke");
    I2R(obn, "il2cpp_object_new");
    I2R(tcls, "il2cpp_type_get_class_or_element_class");
    I2R(osz, "il2cpp_class_instance_size");
    I2R(cenm, "il2cpp_class_enum_basetype");
    I2R(cgti, "il2cpp_class_get_type");
    I2R(cvt, "il2cpp_class_is_valuetype");
    i2.rdy = i2.dom && i2.asms && i2.aimg && i2.inm && i2.icnt && i2.icls && i2.cnm && i2.cns && i2.cpar
        && i2.cmth && i2.cfld && i2.cprp && i2.mnm && i2.mpc && i2.fnm && i2.fof && i2.pnm && i2.tnm;
    i2.ok = 1;
    return YES;
}
static inline uintptr_t i2bs(void) {
    Dl_info di;
    if (i2.dom && dladdr((const void *)i2.dom, &di) && di.dli_fbase) return (uintptr_t)di.dli_fbase;
    return 0;
}
static inline NSDictionary * _Nonnull i2if(void) {
    NSMutableDictionary *d = [NSMutableDictionary dictionary];
    if (!i2.ok) return d;
    d[@"image"] = @(i2.img);
    d[@"apiReady"] = @(i2.rdy != 0);
    d[@"stringNew"] = @(i2.snew != NULL);
    uintptr_t b = i2bs();
    if (b) {
        d[@"base"] = [NSString stringWithFormat:@"0x%lx", (unsigned long)b];
        for (uint32_t i = 0; i < _dyld_image_count(); i++) {
            if ((uintptr_t)_dyld_get_image_header(i) == b) {
                d[@"slide"] = [NSString stringWithFormat:@"0x%lx", (unsigned long)_dyld_get_image_vmaddr_slide(i)];
                break;
            }
        }
    }
    NSMutableArray *ms = [NSMutableArray array];
#define I2M(f, n) if (!i2.f) [ms addObject:@n]
    I2M(dom, "il2cpp_domain_get"); I2M(asms, "il2cpp_domain_get_assemblies"); I2M(aimg, "il2cpp_assembly_get_image");
    I2M(inm, "il2cpp_image_get_name"); I2M(icnt, "il2cpp_image_get_class_count"); I2M(icls, "il2cpp_image_get_class");
    I2M(cnm, "il2cpp_class_get_name"); I2M(cns, "il2cpp_class_get_namespace"); I2M(cpar, "il2cpp_class_get_parent");
    I2M(cifs, "il2cpp_class_get_interfaces"); I2M(cmth, "il2cpp_class_get_methods"); I2M(cfld, "il2cpp_class_get_fields");
    I2M(cprp, "il2cpp_class_get_properties"); I2M(mnm, "il2cpp_method_get_name"); I2M(mpc, "il2cpp_method_get_param_count");
    I2M(fnm, "il2cpp_field_get_name"); I2M(fof, "il2cpp_field_get_offset"); I2M(pnm, "il2cpp_property_get_name");
    I2M(tnm, "il2cpp_type_get_name"); I2M(snew, "il2cpp_string_new");
    d[@"missing"] = ms;
    return d;
}
static inline const void * _Nullable i2dm(void) {
    return i2.ok && i2.dom ? i2.dom() : NULL;
}
static inline void * _Nullable i2at(void) {
    const void *dm = i2dm();
    return dm && i2.tatt ? i2.tatt(dm) : NULL;
}
static inline void i2dt(void * _Nullable t) {
    if (t && i2.tdet) i2.tdet(t);
}
static inline NSString * _Nonnull i2s(const char * _Nullable c) {
    if (!c) return @"";
    NSString *s = [NSString stringWithUTF8String:c];
    return s ?: @"";
}
static inline NSString * _Nonnull i2tn(const void * _Nullable t) {
    if (!t || !i2.tnm) return @"";
    char *c = i2.tnm(t);
    if (!c) return @"";
    NSString *s = i2s(c);
    if (i2.fre) i2.fre(c);
    return s;
}
static inline NSString * _Nonnull i2kn(const void * _Nullable k) {
    if (!k) return @"";
    NSString *ns = i2s(i2.cns(k)), *nm = i2s(i2.cnm(k));
    return ns.length ? [NSString stringWithFormat:@"%@.%@", ns, nm] : nm;
}
static inline NSArray * _Nonnull i2as(void) {
    NSMutableArray *out = [NSMutableArray array];
    const void *dm = i2dm();
    if (!dm || !i2.rdy) return out;
    size_t n = 0;
    const void **l = i2.asms(dm, &n);
    for (size_t i = 0; l && i < n && i < 4096; i++) {
        const void *im = l[i] ? i2.aimg(l[i]) : NULL;
        if (!im) continue;
        [out addObject:@{@"name": i2s(i2.inm(im)), @"img": @((unsigned long long)(uintptr_t)im)}];
    }
    return out;
}
static inline size_t i2ic(const void * _Nonnull im) {
    return i2.rdy ? i2.icnt(im) : 0;
}
static inline const void * _Nullable i2ik(const void * _Nonnull im, size_t i) {
    return i2.rdy ? i2.icls(im, i) : NULL;
}
static inline uintptr_t i2mp(const void * _Nullable m) {
    void *p = NULL;
    return hrd(m, &p, sizeof(p)) ? (uintptr_t)p : 0;
}
static inline NSString * _Nonnull i2ra(uintptr_t a, uintptr_t b) {
    return [NSString stringWithFormat:@"0x%lx", (unsigned long)((b && a >= b) ? a - b : a)];
}
static inline NSArray * _Nonnull i2pt(const void * _Nonnull m) {
    NSMutableArray *a = [NSMutableArray array];
    if (!i2.mpt || !i2.tnm) return a;
    uint32_t n = i2.mpc(m);
    for (uint32_t j = 0; j < n && j < 32; j++) {
        const void *t = i2.mpt(m, j);
        if (!t) { [a addObject:@""]; continue; }
        [a addObject:i2tn(t)];
    }
    return a;
}
static inline NSArray * _Nonnull i2ev(const void * _Nonnull k) {
    NSMutableArray *a = [NSMutableArray array];
    if (!i2.cfld || !i2.fnm || !i2.ffl || !i2.fsv) return a;
    void *it = NULL;
    const void *f;
    int n = 0;
    while (n++ < 4096 && (f = i2.cfld(k, &it))) {
        int fl = i2.ffl(f);
        if (!(fl & 0x10) || !(fl & 0x40)) continue;
        uint8_t buf[8];
        memset(buf, 0, 8);
        @try { i2.fsv(f, buf); } @catch (...) { continue; }
        int64_t v;
        memcpy(&v, buf, 8);
        [a addObject:@{@"n": i2s(i2.fnm(f)), @"v": @(v)}];
    }
    return a;
}
static inline NSDictionary * _Nullable i2sv(const void * _Nonnull k, const void * _Nonnull f) {
    if (!i2.fsv) return nil;
    uint8_t buf[64];
    memset(buf, 0, sizeof(buf));
    @try { i2.fsv(f, buf); } @catch (...) { return nil; }
    uint64_t v;
    memcpy(&v, buf, 8);
    return @{@"raw": [NSString stringWithFormat:@"0x%llx", (unsigned long long)v], @"p": @(v != 0)};
}
static inline NSDictionary * _Nonnull i2cd(const void * _Nonnull k, uintptr_t b) {
    NSMutableDictionary *d = [NSMutableDictionary dictionaryWithCapacity:10];
    d[@"namespace"] = i2s(i2.cns(k));
    d[@"name"] = i2s(i2.cnm(k));
    d[@"parent"] = i2kn(i2.cpar(k));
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
            NSMutableDictionary *e = [NSMutableDictionary dictionaryWithCapacity:5];
            e[@"name"] = i2s(i2.fnm(f));
            e[@"offset"] = @((long long)i2.fof(f));
            e[@"type"] = i2tn(i2.fty ? i2.fty(f) : NULL);
            int fl = i2.ffl ? i2.ffl(f) : 0;
            if (fl & 0x10) {
                e[@"static"] = @YES;
                NSDictionary *sv = i2sv(k, f);
                if (sv) e[@"sval"] = sv;
            }
            if (fl & 0x40) e[@"const"] = @YES;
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
            NSMutableDictionary *e = [NSMutableDictionary dictionaryWithCapacity:7];
            e[@"name"] = i2s(i2.mnm(m));
            e[@"params"] = @(i2.mpc(m));
            e[@"ret"] = i2tn(i2.mret ? i2.mret(m) : NULL);
            NSArray *pt = i2pt(m);
            if (pt.count) e[@"ptypes"] = pt;
            uint32_t il = 0;
            uint32_t fl = i2.mflg ? i2.mflg(m, &il) : 0;
            if (fl & 0x10) e[@"static"] = @YES;
            if (fl & 0x400) e[@"abstract"] = @YES;
            if (fl & 0x40) e[@"virtual"] = @YES;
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
    d[@"nf"] = @(fs.count);
    d[@"nm"] = @(ms.count);
    d[@"np"] = @(ps.count);
    if (i2.cvt && i2.cvt(k) && i2.cenm) {
        NSArray *ev = i2ev(k);
        if (ev.count) d[@"enumValues"] = ev;
    }
    if (i2.osz) d[@"isize"] = @(i2.osz(k));
    return d;
}
#import "CxBr.h"
#import "VaBr.h"
#import "TrBr.h"
#import "MsBr.h"
#import "IxBr.h"
#import "IxEx.h"
#endif
