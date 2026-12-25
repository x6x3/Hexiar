#include <stdint.h>
#include <stdlib.h>
#include <string.h>
#include <stdio.h>
#include <math.h>
#include <ctype.h>
#include <stdatomic.h>
#include <pthread.h>
#include <sys/mman.h>
#include <mach/mach.h>
#include <TargetConditionals.h>
#if TARGET_OS_IPHONE
#include <os/proc.h>
#endif
#include "../Sources/Helpers/MsBr.h"
#define CH (1u << 20)
#define OV 512
#define TCAP ((1u << 20) + 64)
#define SEGN 262144u
#define SEGM 64
#define RMAX 40000
#define WIN 65536
#define PMAX 256
#define XMAX 160
#define MAXR 10000000ull
#define LOWM (150ull << 20)
typedef uint64_t u64;
typedef uint32_t u32;
typedef int64_t i64;
typedef uint8_t u8;
typedef struct {
    int ty, sz, pl;
    double lo, hi;
    i64 il, ih;
    u64 eb;
    u8 pat[PMAX], msk[PMAX];
} msq;
typedef struct {
    u64 a[SEGN];
    u8 t[SEGN];
} seg;
typedef struct {
    u64 lo, hi;
} xr;
typedef struct {
    u64 a, s;
    u8 w;
} rgn;
static seg *sg[SEGM];
static _Atomic u64 rn;
static _Atomic int bsy, stp, trc;
static int sty = -1, slen;
static char err[128];
static msq qs[10];
static xr xl[XMAX];
static int nx;
static u8 *sbuf;
static u64 *tk;
static rgn *rl;
static u32 rc;
static _Atomic u64 dn, tot;
static _Atomic u32 ri, rtot;
static void sete(const char *m) { snprintf(err, sizeof err, "%s", m); }
const char *mse_err(void) { return err; }
int mse_bsy(void) { return atomic_load(&bsy); }
void mse_stp(void) { atomic_store(&stp, 1); }
u64 mse_cnt(void) { return atomic_load(&rn); }
int mse_trc(void) { return atomic_load(&trc); }
int mse_len(void) { return slen; }
int mse_sty(void) { return sty; }
int mse_sz(int ty) {
    switch (ty) {
        case 1: case 5: return 4;
        case 2: case 6: return 8;
        case 3: return 1;
        case 4: return 2;
        default: return 0;
    }
}
double mse_prg(u32 *a, u32 *b, u64 *f) {
    *a = atomic_load(&ri);
    *b = atomic_load(&rtot);
    *f = atomic_load(&rn);
    u64 t = atomic_load(&tot);
    return t ? (double)atomic_load(&dn) / (double)t : 0.0;
}
static u64 avl(void) {
#if TARGET_OS_IPHONE
    return (u64)os_proc_available_memory();
#else
    return 1ull << 33;
#endif
}
static void clr(void) {
    for (int i = 0; i < SEGM; i++) if (sg[i]) { munmap(sg[i], sizeof(seg)); sg[i] = NULL; }
    atomic_store(&rn, 0);
    atomic_store(&trc, 0);
    nx = 0;
}
void mse_clr(void) {
    if (atomic_load(&bsy)) return;
    clr();
    sty = -1;
    slen = 0;
}
static void xadd(u64 lo, u64 hi) {
    if (nx < XMAX) { xl[nx].lo = lo; xl[nx].hi = hi; nx++; }
}
static int emit(u64 a, int ty) {
    u64 n = atomic_load(&rn);
    if (n >= MAXR) { atomic_store(&trc, 1); return 0; }
    u64 si = n / SEGN;
    if (si >= SEGM) { atomic_store(&trc, 1); return 0; }
    if (!sg[si]) {
        if (avl() < LOWM) { atomic_store(&trc, 2); return 0; }
        void *p = mmap(NULL, sizeof(seg), PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0);
        if (p == MAP_FAILED) { atomic_store(&trc, 2); return 0; }
        sg[si] = p;
        xadd((u64)p, (u64)p + sizeof(seg));
    }
    sg[si]->a[n % SEGN] = a;
    sg[si]->t[n % SEGN] = (u8)ty;
    atomic_store(&rn, n + 1);
    return 1;
}
static int ish(const char *s) {
    if (*s == '-' || *s == '+') s++;
    return s[0] == '0' && (s[1] == 'x' || s[1] == 'X');
}
static const char *trm(const char *s, char *o, size_t n) {
    while (*s && isspace((unsigned char)*s)) s++;
    size_t l = strlen(s);
    while (l && isspace((unsigned char)s[l - 1])) l--;
    if (l >= n) l = n - 1;
    memcpy(o, s, l);
    o[l] = 0;
    return o;
}
static int hx(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}
static int qry(msq *q, int ty, const char *src, int nby) {
    char b[600];
    memset(q, 0, sizeof *q);
    q->ty = ty;
    q->sz = mse_sz(ty);
    if (ty == 8) {
        size_t l = strlen(src);
        if (!l) { sete("Empty text"); return -1; }
        if (l > PMAX - 1) l = PMAX - 1;
        memcpy(q->pat, src, l);
        memset(q->msk, 0xff, l);
        q->pl = (int)l;
        q->sz = 1;
        return 0;
    }
    if (ty == 9) {
        const char *p = src;
        int n = 0, real = 0;
        while (*p) {
            while (*p && (isspace((unsigned char)*p) || *p == ',')) p++;
            if (!*p) break;
            if (p[0] == '0' && (p[1] == 'x' || p[1] == 'X')) p += 2;
            if (*p == '?') {
                if (n >= PMAX) break;
                q->pat[n] = 0; q->msk[n] = 0; n++;
                p++;
                if (*p == '?') p++;
                continue;
            }
            if (hx(p[0]) < 0) { sete("Bad hex pattern"); return -1; }
            while (hx(p[0]) >= 0) {
                int hi = hx(p[0]), lo = hx(p[1]);
                if (lo < 0) { q->pat[n] = (u8)hi; q->msk[n] = 0xff; n++; real++; p += 1; break; }
                if (n >= PMAX) break;
                q->pat[n] = (u8)(hi * 16 + lo); q->msk[n] = 0xff; n++; real++;
                p += 2;
                if (n >= PMAX) break;
            }
            if (n >= PMAX) break;
        }
        if (!real) { sete("Pattern needs at least one byte"); return -1; }
        q->pl = n;
        q->sz = 1;
        return 0;
    }
    trm(src, b, sizeof b);
    if (!b[0]) { sete("Enter a value"); return -1; }
    if (ty == 1 || ty == 2) {
        char *e = NULL;
        double d = strtod(b, &e);
        if (e == b || *e || !isfinite(d)) { sete("Not a number"); return -1; }
        if (ty == 1) {
            float f = (float)d;
            if (!isfinite(f)) { sete("Out of range"); return -1; }
            uint32_t bits;
            memcpy(&bits, &f, 4);
            q->eb = bits;
            double tl = fabs((double)f) * 0.05;
            if (tl < 1e-3) tl = 1e-3;
            q->lo = (double)f - tl;
            q->hi = (double)f + tl;
        } else {
            memcpy(&q->eb, &d, 8);
            double tl = fabs(d) * 0.05;
            if (tl < 1e-3) tl = 1e-3;
            q->lo = d - tl;
            q->hi = d + tl;
        }
        if (nby) q->pl = 1;
        return 0;
    }
    if (ty >= 3 && ty <= 6) {
        char *e = NULL;
        i64 v;
        int bits = q->sz * 8;
        if (ish(b)) {
            int ng = b[0] == '-';
            u64 u = strtoull(b + (ng || b[0] == '+' ? 1 : 0), &e, 16);
            if (*e) { sete("Not an integer"); return -1; }
            v = ng ? -(i64)u : (i64)u;
        } else {
            for (char *c = b; *c; c++) if (*c == '.' || *c == 'e' || *c == 'E') { sete("Not an integer"); return -1; }
            if (b[0] == '-') {
                v = strtoll(b, &e, 10);
                if (*e || e == b) { sete("Not an integer"); return -1; }
            } else {
                u64 u = strtoull(b, &e, 10);
                if (*e || e == b) { sete("Not an integer"); return -1; }
                v = (i64)u;
            }
        }
        if (bits < 64) {
            i64 mn = -((i64)1 << (bits - 1)), mx = ((i64)1 << bits) - 1;
            if (v < mn || v > mx) { sete("Out of range for type"); return -1; }
            u64 m = ((u64)1 << bits) - 1, x = (u64)v & m;
            if (x & ((u64)1 << (bits - 1))) x |= ~m;
            v = (i64)x;
        }
        q->eb = (u64)v;
        q->il = q->ih = v;
        if (nby) {
            double t = fabs((double)v) * 0.05;
            if (t < 1) t = 1;
            i64 ti = (i64)(t > 9e18 ? 9e18 : t), lo, hi;
            if (__builtin_sub_overflow(v, ti, &lo)) lo = INT64_MIN;
            if (__builtin_add_overflow(v, ti, &hi)) hi = INT64_MAX;
            q->il = lo; q->ih = hi;
            q->pl = 1;
        }
        return 0;
    }
    sete("Bad type");
    return -1;
}
int mse_enc(int ty, const char *s, uint8_t *out, int max) {
    if (ty == 7) ty = 2;
    msq q;
    if (qry(&q, ty, s, 0) != 0) return -1;
    if (ty == 8 || ty == 9) {
        if (q.pl > max) { sete("Too long"); return -1; }
        if (ty == 9) for (int i = 0; i < q.pl; i++) if (!q.msk[i]) { sete("No wildcards when writing"); return -1; }
        memcpy(out, q.pat, q.pl);
        return q.pl;
    }
    if (q.sz > max) return -1;
    if (ty == 1) { uint32_t b = (uint32_t)q.eb; memcpy(out, &b, 4); return 4; }
    if (ty == 2) { memcpy(out, &q.eb, 8); return 8; }
    memcpy(out, &q.eb, q.sz);
    return q.sz;
}
int mse_rd(uint64_t a, void *o, int n) {
    if (n <= 0) return 0;
    vm_size_t g = 0;
    return vm_read_overwrite(mach_task_self(), (vm_address_t)a, (vm_size_t)n, (vm_address_t)o, &g) == KERN_SUCCESS && g == (vm_size_t)n;
}
int mse_wr(uint64_t a, const void *s, int n) {
    if (n <= 0) return 0;
    task_t t = mach_task_self();
    if (vm_write(t, (vm_address_t)a, (vm_offset_t)s, (mach_msg_type_number_t)n) == KERN_SUCCESS) return 1;
    vm_address_t pg = (vm_address_t)(a & ~((u64)vm_page_size - 1));
    vm_size_t len = (vm_size_t)(((a + (u64)n + vm_page_size - 1) & ~((u64)vm_page_size - 1)) - pg);
    vm_address_t ra = (vm_address_t)a;
    vm_size_t rs = 0;
    vm_region_basic_info_data_64_t bi;
    mach_msg_type_number_t c = VM_REGION_BASIC_INFO_COUNT_64;
    mach_port_t on = 0;
    if (vm_region_64(t, &ra, &rs, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&bi, &c, &on) != KERN_SUCCESS || ra > (vm_address_t)a) return 0;
    if (vm_protect(t, pg, len, FALSE, VM_PROT_READ | VM_PROT_WRITE | VM_PROT_COPY) != KERN_SUCCESS) return 0;
    int ok = vm_write(t, (vm_address_t)a, (vm_offset_t)s, (mach_msg_type_number_t)n) == KERN_SUCCESS;
    vm_protect(t, pg, len, FALSE, bi.protection);
    return ok;
}
int mse_pag(uint64_t from, int n, uint64_t *adr, uint8_t *typ) {
    u64 c = atomic_load(&rn);
    int k = 0;
    for (u64 i = from; i < c && k < n; i++, k++) {
        seg *s = sg[i / SEGN];
        if (!s) break;
        adr[k] = s->a[i % SEGN];
        typ[k] = s->t[i % SEGN];
    }
    return k;
}
static int cmpu(const void *a, const void *b) {
    u64 x = *(const u64 *)a, y = *(const u64 *)b;
    return x < y ? -1 : x > y;
}
static inline void psh(u64 *ta, u32 *tn, u64 a, int ty) {
    if (*tn < TCAP) ta[(*tn)++] = (a << 4) | (u64)ty;
}
static void kern(const msq *q, const u8 *b, size_t n, size_t rd, u64 base, u64 *ta, u32 *tn) {
    int ex = q->pl == 0;
    switch (q->ty) {
        case 1: {
            const uint32_t *p = (const uint32_t *)b;
            size_t c = n / 4;
            if (ex) { uint32_t t = (uint32_t)q->eb; for (size_t i = 0; i < c; i++) if (p[i] == t) psh(ta, tn, base + i * 4, 1); }
            else { float lo = (float)q->lo, hi = (float)q->hi; const float *f = (const float *)b; for (size_t i = 0; i < c; i++) { float x = f[i]; if (x >= lo && x <= hi) psh(ta, tn, base + i * 4, 1); } }
            break;
        }
        case 2: {
            const uint64_t *p = (const uint64_t *)b;
            size_t c = n / 8;
            if (ex) { u64 t = q->eb; for (size_t i = 0; i < c; i++) if (p[i] == t) psh(ta, tn, base + i * 8, 2); }
            else { double lo = q->lo, hi = q->hi; const double *f = (const double *)b; for (size_t i = 0; i < c; i++) { double x = f[i]; if (x >= lo && x <= hi) psh(ta, tn, base + i * 8, 2); } }
            break;
        }
        case 3: {
            const int8_t *p = (const int8_t *)b;
            if (ex) { const u8 *c = b, *e = b + n; u8 t = (u8)q->eb; while (c < e && (c = memchr(c, t, (size_t)(e - c)))) { psh(ta, tn, base + (u64)(c - b), 3); c++; } }
            else for (size_t i = 0; i < n; i++) if (p[i] >= q->il && p[i] <= q->ih) psh(ta, tn, base + i, 3);
            break;
        }
        case 4: {
            const int16_t *p = (const int16_t *)b;
            size_t c = n / 2;
            if (ex) { int16_t t = (int16_t)q->il; for (size_t i = 0; i < c; i++) if (p[i] == t) psh(ta, tn, base + i * 2, 4); }
            else for (size_t i = 0; i < c; i++) if (p[i] >= q->il && p[i] <= q->ih) psh(ta, tn, base + i * 2, 4);
            break;
        }
        case 5: {
            const int32_t *p = (const int32_t *)b;
            size_t c = n / 4;
            if (ex) { int32_t t = (int32_t)q->il; for (size_t i = 0; i < c; i++) if (p[i] == t) psh(ta, tn, base + i * 4, 5); }
            else for (size_t i = 0; i < c; i++) if (p[i] >= q->il && p[i] <= q->ih) psh(ta, tn, base + i * 4, 5);
            break;
        }
        case 6: {
            const int64_t *p = (const int64_t *)b;
            size_t c = n / 8;
            if (ex) { i64 t = q->il; for (size_t i = 0; i < c; i++) if (p[i] == t) psh(ta, tn, base + i * 8, 6); }
            else for (size_t i = 0; i < c; i++) if (p[i] >= q->il && p[i] <= q->ih) psh(ta, tn, base + i * 8, 6);
            break;
        }
        default: {
            int pl = q->pl, k = 0;
            while (k < pl && !q->msk[k]) k++;
            if (k >= pl || (size_t)pl > rd) break;
            u8 f = q->pat[k];
            const u8 *c = b + k, *e = b + n + k;
            if (e > b + rd) e = b + rd;
            while (c < e && (c = memchr(c, f, (size_t)(e - c)))) {
                size_t st = (size_t)(c - b) - (size_t)k;
                c++;
                if (st + (size_t)pl > rd || st >= n) continue;
                int ok = 1;
                for (int j = 0; j < pl; j++) if ((b[st + j] & q->msk[j]) != (q->pat[j] & q->msk[j])) { ok = 0; break; }
                if (ok) psh(ta, tn, base + st, q->ty);
            }
        }
    }
}
static int skp(u32 tag) {
    switch (tag) {
        case 21: case 31: case 32: case 35: case 42: case 51: case 52: case 54: case 55: case 56: case 57: case 58: case 60: case 61: case 88: case 99: return 1;
        default: return 0;
    }
}
static void regs(int needw) {
    rc = 0;
    u64 t = 0;
    vm_address_t a = 0;
    for (;;) {
        vm_size_t s = 0;
        natural_t dp = 0;
        struct vm_region_submap_info_64 in;
        mach_msg_type_number_t c = VM_REGION_SUBMAP_INFO_COUNT_64;
        if (vm_region_recurse_64(mach_task_self(), &a, &s, &dp, (vm_region_recurse_info_t)&in, &c) != KERN_SUCCESS) break;
        if (s == 0) break;
        vm_address_t cur = a;
        a += s;
        if (in.is_submap) continue;
        if (!(in.protection & VM_PROT_READ)) continue;
        if (needw && (!(in.protection & VM_PROT_WRITE) || (in.protection & VM_PROT_EXECUTE))) continue;
        if (skp(in.user_tag)) continue;
        if (in.pages_resident == 0 && in.pages_swapped_out == 0) continue;
        if (rc >= RMAX) break;
        rl[rc].a = cur; rl[rc].s = s; rl[rc].w = (u8)(in.protection & VM_PROT_WRITE);
        rc++;
        t += s;
        if (a == 0) break;
    }
    atomic_store(&tot, t);
    atomic_store(&rtot, rc);
}
static void flush(u64 *ta, u32 n, int srt, const xr *cx, int ncx) {
    if (srt && n > 1) qsort(ta, n, 8, cmpu);
    for (u32 i = 0; i < n; i++) {
        u64 a = ta[i] >> 4;
        int sk = 0;
        for (int j = 0; j < ncx; j++) if (a >= cx[j].lo && a < cx[j].hi) { sk = 1; break; }
        if (sk) continue;
        if (!emit(a, (int)(ta[i] & 15))) { atomic_store(&stp, 1); return; }
    }
}
static int run(const msq *q, int nq) {
    int needw = 1, ovl = 0;
    for (int i = 0; i < nq; i++) if (q[i].ty >= 8) { needw = 0; if (q[i].pl > ovl) ovl = q[i].pl; }
    rl = malloc(sizeof(rgn) * RMAX);
    sbuf = mmap(NULL, CH + OV + 16384, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0);
    tk = mmap(NULL, sizeof(u64) * TCAP, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0);
    if (!rl || sbuf == MAP_FAILED || tk == MAP_FAILED) {
        sete("Out of memory");
        if (rl) free(rl);
        if (sbuf != MAP_FAILED) munmap(sbuf, CH + OV + 16384);
        if (tk != MAP_FAILED) munmap(tk, sizeof(u64) * TCAP);
        return -5;
    }
    xadd((u64)sbuf, (u64)sbuf + CH + OV + 16384);
    xadd((u64)tk, (u64)tk + sizeof(u64) * TCAP);
    xadd((u64)qs, (u64)qs + sizeof qs);
    xadd((u64)rl, (u64)rl + sizeof(rgn) * RMAX);
    regs(needw);
    atomic_store(&dn, 0);
    xr cx[XMAX + 80];
    for (u32 r = 0; r < rc && !atomic_load(&stp); r++) {
        atomic_store(&ri, r + 1);
        u64 ra = rl[r].a, rs = rl[r].s;
        for (u64 off = 0; off < rs && !atomic_load(&stp); off += CH) {
            u64 n = rs - off < CH ? rs - off : CH;
            u64 rd = n + (u64)ovl;
            if (rd > rs - off) rd = rs - off;
            u64 ca = ra + off;
            int ncx = 0;
            if (!mse_rd(ca, sbuf, (int)rd)) {
                u64 ps = vm_page_size;
                for (u64 p = 0; p < rd; p += ps) {
                    u64 l = rd - p < ps ? rd - p : ps;
                    if (!mse_rd(ca + p, sbuf + p, (int)l) && ncx < 80) { cx[ncx].lo = ca + p; cx[ncx].hi = ca + p + l; ncx++; memset(sbuf + p, 0, l); }
                }
            }
            for (int j = 0; j < nx && ncx < XMAX + 80; j++) if (xl[j].hi > ca && xl[j].lo < ca + rd) cx[ncx++] = xl[j];
            u32 tn = 0;
            for (int k = 0; k < nq; k++) kern(&q[k], sbuf, (size_t)n, (size_t)rd, ca, tk, &tn);
            flush(tk, tn, nq > 1, cx, ncx);
            atomic_fetch_add(&dn, n);
        }
    }
    free(rl); rl = NULL;
    munmap(sbuf, CH + OV + 16384);
    munmap(tk, sizeof(u64) * TCAP);
    return 0;
}
int mse_scn(const char *s, int ty, int nby) {
    if (!s) return -1;
    if (atomic_exchange(&bsy, 1)) { sete("Busy"); return -3; }
    atomic_store(&stp, 0);
    err[0] = 0;
    int types[4] = {0, 0, 0, 0}, nt = 0;
    if (ty == 0) { types[0] = 1; types[1] = 2; types[2] = 5; types[3] = 6; nt = 4; }
    else { types[0] = ty == 7 ? 2 : ty; nt = 1; }
    if (ty < 0 || ty > 9) { sete("Bad type"); atomic_store(&bsy, 0); return -1; }
    clr();
    memset(qs, 0, sizeof qs);
    int nq = 0;
    msq tmp;
    for (int i = 0; i < nt; i++) {
        if (qry(&tmp, types[i], s, nby) == 0) qs[nq++] = tmp;
    }
    if (!nq) {
        if (!err[0]) sete("Value does not fit any type");
        atomic_store(&bsy, 0);
        return -1;
    }
    err[0] = 0;
    sty = ty == 7 ? 2 : ty;
    slen = qs[0].ty >= 8 ? qs[0].pl : 0;
    int r = run(qs, nq);
    if (r != 0) sty = -1;
    atomic_store(&bsy, 0);
    return r;
}
static int mch(const msq *q, const u8 *p) {
    switch (q->ty) {
        case 1: { float f; memcpy(&f, p, 4); if (!q->pl) { uint32_t b; memcpy(&b, p, 4); return b == (uint32_t)q->eb; } return f >= (float)q->lo && f <= (float)q->hi; }
        case 2: { double f; memcpy(&f, p, 8); if (!q->pl) { u64 b; memcpy(&b, p, 8); return b == q->eb; } return f >= q->lo && f <= q->hi; }
        case 3: { int8_t v; memcpy(&v, p, 1); return v >= q->il && v <= q->ih; }
        case 4: { int16_t v; memcpy(&v, p, 2); return v >= q->il && v <= q->ih; }
        case 5: { int32_t v; memcpy(&v, p, 4); return v >= q->il && v <= q->ih; }
        case 6: { int64_t v; memcpy(&v, p, 8); return v >= q->il && v <= q->ih; }
        default:
            for (int j = 0; j < q->pl; j++) if ((p[j] & q->msk[j]) != (q->pat[j] & q->msk[j])) return 0;
            return 1;
    }
}
static int isz(const msq *q) { return q->ty >= 8 ? q->pl : q->sz; }
int mse_ref(const char *s, int nby) {
    if (!s) return -1;
    if (atomic_exchange(&bsy, 1)) { sete("Busy"); return -3; }
    atomic_store(&stp, 0);
    err[0] = 0;
    if (sty < 0 || atomic_load(&rn) == 0) { sete("Nothing to refine"); atomic_store(&bsy, 0); return -4; }
    msq q[10];
    memset(q, 0, sizeof q);
    int ok[10] = {0};
    int ts[4] = {sty, 0, 0, 0}, nt = 1;
    if (sty == 0) { ts[0] = 1; ts[1] = 2; ts[2] = 5; ts[3] = 6; nt = 4; }
    int any = 0;
    for (int i = 0; i < nt; i++) if (qry(&q[ts[i]], ts[i], s, nby) == 0) { ok[ts[i]] = 1; any = 1; }
    if (!any) {
        if (!err[0]) sete("Value does not fit");
        atomic_store(&bsy, 0);
        return -1;
    }
    err[0] = 0;
    u64 n = atomic_load(&rn), w = 0, i = 0;
    atomic_store(&rtot, 1);
    atomic_store(&ri, 1);
    atomic_store(&tot, n);
    atomic_store(&dn, 0);
    u8 buf[WIN + 16];
    while (i < n && !atomic_load(&stp)) {
        seg *si = sg[i / SEGN];
        u64 a0 = si->a[i % SEGN];
        u64 j = i, span = 0;
        for (; j < n; j++) {
            seg *sj = sg[j / SEGN];
            int t = sj->t[j % SEGN];
            int z = ok[t] ? isz(&q[t]) : 1;
            u64 e = sj->a[j % SEGN] + (u64)z;
            if (e < a0 || e - a0 > WIN) break;
            span = e - a0;
        }
        if (j == i) j = i + 1;
        int got = span > 0 && mse_rd(a0, buf, (int)span);
        for (u64 k = i; k < j; k++) {
            seg *sk = sg[k / SEGN];
            u64 ad = sk->a[k % SEGN];
            int t = sk->t[k % SEGN];
            if (!ok[t]) continue;
            int z = isz(&q[t]);
            if (z <= 0) continue;
            u8 tb[PMAX + 16];
            const u8 *p;
            if (got && ad >= a0 && ad - a0 + (u64)z <= span) p = buf + (ad - a0);
            else if (z <= PMAX && mse_rd(ad, tb, z)) p = tb;
            else continue;
            if (mch(&q[t], p)) {
                seg *d = sg[w / SEGN];
                d->a[w % SEGN] = ad;
                d->t[w % SEGN] = (u8)t;
                w++;
            }
        }
        i = j;
        atomic_store(&dn, i);
    }
    if (i < n) {
        for (; i < n; i++) {
            seg *si = sg[i / SEGN], *d = sg[w / SEGN];
            d->a[w % SEGN] = si->a[i % SEGN];
            d->t[w % SEGN] = si->t[i % SEGN];
            w++;
        }
    }
    atomic_store(&rn, w);
    for (u64 k = (w + SEGN - 1) / SEGN; k < SEGM; k++) if (sg[k]) { munmap(sg[k], sizeof(seg)); sg[k] = NULL; }
    if (sty >= 8) slen = q[sty].pl;
    atomic_store(&bsy, 0);
    return 0;
}
uint64_t mse_wal(const char *s) {
    if (!s) return 0;
    if (atomic_exchange(&bsy, 1)) { sete("Busy"); return 0; }
    atomic_store(&stp, 0);
    u8 enc[10][PMAX];
    int el[10];
    for (int t = 1; t <= 9; t++) { el[t] = t == 7 ? -1 : mse_enc(t, s, enc[t], PMAX); }
    u64 n = atomic_load(&rn), c = 0;
    atomic_store(&tot, n);
    atomic_store(&dn, 0);
    atomic_store(&rtot, 1);
    atomic_store(&ri, 1);
    for (u64 i = 0; i < n && !atomic_load(&stp); i++) {
        seg *sx = sg[i / SEGN];
        int t = sx->t[i % SEGN];
        if (t >= 1 && t <= 9 && el[t] > 0 && mse_wr(sx->a[i % SEGN], enc[t], el[t])) c++;
        if ((i & 1023) == 0) atomic_store(&dn, i);
    }
    err[0] = 0;
    atomic_store(&bsy, 0);
    return c;
}
