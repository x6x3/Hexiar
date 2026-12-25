#include <stdint.h>
#include <string.h>
#include <stdlib.h>
#include <stdatomic.h>
#include <pthread.h>
#include <unistd.h>
#include <time.h>
#include <math.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <mach-o/dyld.h>
#include <mach-o/loader.h>
#include "../Sources/Helpers/TrBr.h"
#define TRM 0x0000007fffffffffull
#define TR_RN 16384
#define TR_SN 8192
#define TR_FT (1u << 17)
typedef uint64_t u64;
typedef uint32_t u32;
uint64_t trn(void) { return clock_gettime_nsec_np(CLOCK_UPTIME_RAW); }
static int trr(const void *a, void *o, size_t n) {
    vm_size_t g = 0;
    return vm_read_overwrite(mach_task_self(), (vm_address_t)a, n, (vm_address_t)o, &g) == KERN_SUCCESS && g == n;
}
struct trh {
    volatile int on;
    int ty;
    u64 tgt;
    void *orig;
    _Atomic u64 cnt;
    _Atomic u32 smp;
    u32 bk[TR_NB];
};
static struct trh trH[TR_NH];
static trev trG[TR_RN];
static _Atomic u64 trD;
static _Atomic u64 trP;
static volatile u64 trS, trC;
static u64 trT;
#define SIG void *a0, void *a1, void *a2, void *a3, void *a4, void *a5, void *a6, void *a7, double f0, double f1, double f2, double f3, double f4, double f5, double f6, double f7
#define CAL a0, a1, a2, a3, a4, a5, a6, a7, f0, f1, f2, f3, f4, f5, f6, f7
static u32 trp(int n, u64 *t0) {
    struct trh *h = &trH[n];
    atomic_fetch_add(&h->cnt, 1);
    u64 t = trn();
    *t0 = t;
    u32 s = (u32)(((t - trT) / 1000000000ull) % TR_NB);
    h->bk[s]++;
    return atomic_fetch_add(&h->smp, 1);
}
static void tre(int n, u64 t0, u32 sm, void *a0, void *a1, void *a2, void *a3, void *a4, void *a5, void *a6, void *a7,
                double f0, double f1, double f2, double f3, u64 ret, double rd, void **fp) {
    u64 t = trn();
    u64 sc = t / 1000000000ull;
    if (sc != trS) { trS = sc; trC = 0; }
    if (++trC > 10000) { atomic_fetch_add(&trP, 1); return; }
    u64 i = atomic_fetch_add(&trD, 1);
    trev *e = &trG[i % TR_RN];
    e->seq = 0;
    e->ts = t0; e->dur = t - t0; e->hk = (u32)n;
    e->tid = 0;
    pthread_threadid_np(NULL, &e->tid);
    e->x[0] = (u64)a0; e->x[1] = (u64)a1; e->x[2] = (u64)a2; e->x[3] = (u64)a3;
    e->x[4] = (u64)a4; e->x[5] = (u64)a5; e->x[6] = (u64)a6; e->x[7] = (u64)a7;
    e->d[0] = f0; e->d[1] = f1; e->d[2] = f2; e->d[3] = f3;
    e->ret = ret; e->rd = rd;
    memset(e->bt, 0, sizeof(e->bt));
    if (sm < 300 && fp) {
        void **p = fp;
        for (int k = 0; k < 5 && p; k++) {
            void *fr[2];
            if (!trr(p, fr, 16)) break;
            e->bt[k] = (u64)fr[1] & TRM;
            if ((u64)fr[0] <= (u64)p) break;
            p = (void **)fr[0];
        }
    }
    e->lr = e->bt[0];
    e->seq = i + 1;
}
static __attribute__((noinline)) u64 tci(int n, SIG, void **fp) {
    struct trh *h = &trH[n];
    typedef u64 (*F)(SIG);
    F o = (F)h->orig;
    if (!o) return 0;
    if (!h->on) return o(CAL);
    u64 t0;
    u32 sm = trp(n, &t0);
    u64 r = o(CAL);
    tre(n, t0, sm, a0, a1, a2, a3, a4, a5, a6, a7, f0, f1, f2, f3, r, 0, fp);
    return r;
}
static __attribute__((noinline)) double tcf(int n, SIG, void **fp) {
    struct trh *h = &trH[n];
    typedef double (*F)(SIG);
    F o = (F)h->orig;
    if (!o) return 0;
    if (!h->on) return o(CAL);
    u64 t0;
    u32 sm = trp(n, &t0);
    double r = o(CAL);
    u64 rb;
    memcpy(&rb, &r, 8);
    tre(n, t0, sm, a0, a1, a2, a3, a4, a5, a6, a7, f0, f1, f2, f3, rb, r, fp);
    return r;
}
#define SL(n) \
static __attribute__((noinline, disable_tail_calls)) u64 hi##n(SIG) { return tci(n, CAL, (void **)__builtin_frame_address(0)); } \
static __attribute__((noinline, disable_tail_calls)) double hf##n(SIG) { return tcf(n, CAL, (void **)__builtin_frame_address(0)); }
SL(0)
SL(1)
SL(2)
SL(3)
SL(4)
SL(5)
SL(6)
SL(7)
SL(8)
SL(9)
SL(10)
SL(11)
SL(12)
SL(13)
SL(14)
SL(15)
SL(16)
SL(17)
SL(18)
SL(19)
SL(20)
SL(21)
SL(22)
SL(23)
SL(24)
SL(25)
SL(26)
SL(27)
SL(28)
SL(29)
SL(30)
SL(31)
SL(32)
SL(33)
SL(34)
SL(35)
SL(36)
SL(37)
SL(38)
SL(39)
SL(40)
SL(41)
SL(42)
SL(43)
SL(44)
SL(45)
SL(46)
SL(47)
SL(48)
SL(49)
SL(50)
SL(51)
SL(52)
SL(53)
SL(54)
SL(55)
SL(56)
SL(57)
SL(58)
SL(59)
SL(60)
SL(61)
SL(62)
SL(63)
static void *trI[TR_NH] = {hi0,hi1,hi2,hi3,hi4,hi5,hi6,hi7,hi8,hi9,hi10,hi11,hi12,hi13,hi14,hi15,hi16,hi17,hi18,hi19,hi20,hi21,hi22,hi23,hi24,hi25,hi26,hi27,hi28,hi29,hi30,hi31,hi32,hi33,hi34,hi35,hi36,hi37,hi38,hi39,hi40,hi41,hi42,hi43,hi44,hi45,hi46,hi47,hi48,hi49,hi50,hi51,hi52,hi53,hi54,hi55,hi56,hi57,hi58,hi59,hi60,hi61,hi62,hi63};
static void *trF[TR_NH] = {hf0,hf1,hf2,hf3,hf4,hf5,hf6,hf7,hf8,hf9,hf10,hf11,hf12,hf13,hf14,hf15,hf16,hf17,hf18,hf19,hf20,hf21,hf22,hf23,hf24,hf25,hf26,hf27,hf28,hf29,hf30,hf31,hf32,hf33,hf34,hf35,hf36,hf37,hf38,hf39,hf40,hf41,hf42,hf43,hf44,hf45,hf46,hf47,hf48,hf49,hf50,hf51,hf52,hf53,hf54,hf55,hf56,hf57,hf58,hf59,hf60,hf61,hf62,hf63};
typedef void (*mshk)(void *, void *, void **);
int trh_add(u64 tgt, int ty) {
    static mshk ms;
    if (!ms) ms = (mshk)dlsym(RTLD_DEFAULT, "MSHookFunction");
    if (!ms) return -2;
    for (int i = 0; i < TR_NH; i++) if (trH[i].tgt == tgt && trH[i].orig) return i;
    for (int i = 0; i < TR_NH; i++) {
        if (trH[i].tgt) continue;
        struct trh *h = &trH[i];
        h->tgt = tgt;
        h->ty = ty;
        h->on = 1;
        void *o = NULL;
        ms((void *)tgt, ty ? trF[i] : trI[i], &o);
        if (!o) { h->tgt = 0; h->on = 0; return -3; }
        h->orig = o;
        return i;
    }
    return -1;
}
void trh_on(int s, int on) { if (s >= 0 && s < TR_NH) trH[s].on = on; }
u64 trh_cnt(int s) { return s >= 0 && s < TR_NH ? atomic_load(&trH[s].cnt) : 0; }
u32 trh_bk(int s, u32 *out, int max) {
    if (s < 0 || s >= TR_NH) return 0;
    int n = max < TR_NB ? max : TR_NB;
    memcpy(out, trH[s].bk, n * 4);
    return n;
}
u64 trh_drp(void) { return atomic_load(&trP); }
void trh_rst(void) {
    trT = trn();
    atomic_store(&trD, 0);
    atomic_store(&trP, 0);
    memset(trG, 0, sizeof(trG));
    for (int i = 0; i < TR_NH; i++) { atomic_store(&trH[i].cnt, 0); atomic_store(&trH[i].smp, 0); memset(trH[i].bk, 0, sizeof(trH[i].bk)); }
}
u64 trh_hd(void) { return atomic_load(&trD); }
int trh_evs(u64 aft, trev *out, int max) {
    u64 hd = atomic_load(&trD);
    u64 st = hd > TR_RN ? hd - TR_RN : 0;
    int n = 0;
    for (u64 i = st; i < hd && n < max; i++) {
        trev *e = &trG[i % TR_RN];
        if (e->seq != i + 1) continue;
        trev c = *e;
        if (c.seq != i + 1 || c.seq <= aft) continue;
        out[n++] = c;
    }
    return n;
}
int trb_info(u32 idx, u64 *base, u64 *tlo, u64 *thi, u64 *end) {
    const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(idx);
    if (!h || h->magic != MH_MAGIC_64) return 0;
    intptr_t sl = _dyld_get_image_vmaddr_slide(idx);
    u64 xa = 0, mx = 0;
    const uint8_t *p = (const uint8_t *)(h + 1);
    *base = (u64)h; *tlo = 0; *thi = 0;
    for (u32 i = 0; i < h->ncmds; i++) {
        const struct load_command *lc = (const struct load_command *)p;
        if (lc->cmdsize < 8) break;
        if (lc->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
            if (!strncmp(sg->segname, "__TEXT", 16)) { xa = sg->vmaddr; *tlo = sg->vmaddr + sl; *thi = sg->vmaddr + sg->vmsize + sl; }
            if (sg->vmaddr + sg->vmsize > mx && strncmp(sg->segname, "__PAGEZERO", 16)) mx = sg->vmaddr + sg->vmsize;
        }
        p += lc->cmdsize;
    }
    *end = mx - xa + (u64)h;
    return *tlo != 0;
}
u32 trb_fns(u32 idx, u64 *out, u32 max) {
    const struct mach_header_64 *h = (const struct mach_header_64 *)_dyld_get_image_header(idx);
    if (!h || h->magic != MH_MAGIC_64) return 0;
    intptr_t sl = _dyld_get_image_vmaddr_slide(idx);
    u64 xa = 0, lv = 0, lf = 0;
    const struct linkedit_data_command *fs = NULL;
    const uint8_t *p = (const uint8_t *)(h + 1);
    for (u32 i = 0; i < h->ncmds; i++) {
        const struct load_command *lc = (const struct load_command *)p;
        if (lc->cmdsize < 8) break;
        if (lc->cmd == LC_SEGMENT_64) {
            const struct segment_command_64 *sg = (const struct segment_command_64 *)lc;
            if (!strncmp(sg->segname, "__TEXT", 16)) xa = sg->vmaddr;
            if (!strncmp(sg->segname, "__LINKEDIT", 16)) { lv = sg->vmaddr; lf = sg->fileoff; }
        }
        if (lc->cmd == LC_FUNCTION_STARTS) fs = (const struct linkedit_data_command *)lc;
        p += lc->cmdsize;
    }
    if (!fs || !fs->datasize) return 0;
    const uint8_t *q = (const uint8_t *)(lv + sl - lf) + fs->dataoff, *e = q + fs->datasize;
    u64 a = xa;
    u32 n = 0;
    while (q < e) {
        u64 d = 0;
        int sh = 0;
        while (q < e) { uint8_t b = *q++; d |= (u64)(b & 0x7f) << sh; sh += 7; if (!(b & 0x80)) break; }
        if (!d) break;
        a += d;
        if (out && n < max) out[n] = a + sl;
        n++;
    }
    return n;
}
static u64 *tfA;
static u32 tfN;
static u64 tfL, tfH;
void trs_fn(const u64 *a, u32 n, u64 lo, u64 hi) {
    u64 *c = (u64 *)malloc((n + 1) * 8);
    if (!c) return;
    memcpy(c, a, n * 8);
    tfA = c; tfN = n; tfL = lo; tfH = hi;
}
static u64 tfs(u64 pc) {
    pc &= TRM;
    if (!tfA || pc < tfL || pc >= tfH) return 0;
    u32 lo = 0, hi = tfN;
    while (lo < hi) {
        u32 m = (lo + hi) / 2;
        if (tfA[m] <= pc) lo = m + 1; else hi = m;
    }
    return lo ? tfA[lo - 1] : 0;
}
static trfq tqT[TR_FT];
static u64 tqL[8], tqA;
static trsm tsR[TR_SN];
static _Atomic u64 tsH;
static volatile int tsR_;
static volatile u32 tsLb;
static u32 tsUs;
static pthread_t tsT;
static void tqa(u64 f, u32 lab, int slf) {
    u64 k = f | ((u64)lab << 56);
    u32 h = (u32)((k * 0x9E3779B97F4A7C15ull) >> 40) & (TR_FT - 1);
    for (u32 j = 0; j < 64; j++) {
        trfq *e = &tqT[(h + j) & (TR_FT - 1)];
        if (!e->key) e->key = k;
        if (e->key == k) { if (slf) e->slf++; else e->inc++; return; }
    }
}
static void *tsp(void *x) {
    pthread_setname_np("hxs");
    mach_port_t me = mach_thread_self();
    while (tsR_) {
        usleep(tsUs);
        thread_act_array_t th = NULL;
        mach_msg_type_number_t n = 0;
        if (task_threads(mach_task_self(), &th, &n) != KERN_SUCCESS) continue;
        for (mach_msg_type_number_t i = 0; i < n; i++) {
            thread_t t = th[i];
            if (t == me) continue;
            thread_basic_info_data_t bi;
            mach_msg_type_number_t bc = THREAD_BASIC_INFO_COUNT;
            if (thread_info(t, THREAD_BASIC_INFO, (thread_info_t)&bi, &bc) != KERN_SUCCESS) continue;
            if (bi.run_state == TH_STATE_WAITING || bi.run_state == TH_STATE_HALTED || (bi.flags & TH_FLAGS_IDLE)) continue;
            if (thread_suspend(t) != KERN_SUCCESS) continue;
            u64 fr[5] = {0, 0, 0, 0, 0};
            arm_thread_state64_t st;
            mach_msg_type_number_t sc = ARM_THREAD_STATE64_COUNT;
            int ok = thread_get_state(t, ARM_THREAD_STATE64, (thread_state_t)&st, &sc) == KERN_SUCCESS;
            if (ok) {
                fr[0] = (u64)arm_thread_state64_get_pc(st) & TRM;
                u64 fp = (u64)arm_thread_state64_get_fp(st) & TRM;
                for (int k = 1; k < 5 && fp; k++) {
                    u64 w[2];
                    if (!trr((void *)fp, w, 16)) break;
                    fr[k] = w[1] & TRM;
                    if ((w[0] & TRM) <= fp) break;
                    fp = w[0] & TRM;
                }
            }
            thread_resume(t);
            if (!ok) continue;
            u32 lab = tsLb;
            u64 fn[5];
            int hit = 0, slf = 0;
            for (int k = 0; k < 5; k++) { fn[k] = tfs(fr[k]); if (fn[k]) hit = 1; }
            tqA++;
            tqL[lab & 7]++;
            if (!hit) continue;
            for (int k = 0; k < 5; k++) {
                if (!fn[k]) continue;
                int dup = 0;
                for (int j = 0; j < k; j++) if (fn[j] == fn[k]) dup = 1;
                if (dup) continue;
                if (!slf) { tqa(fn[k], lab & 7, 1); slf = 1; } else tqa(fn[k], lab & 7, 0);
            }
            u64 q = atomic_fetch_add(&tsH, 1);
            trsm *m = &tsR[q % TR_SN];
            m->ts = trn(); m->tid = (u64)t; m->lab = lab;
            for (int k = 0; k < 5; k++) m->f[k] = fr[k];
        }
        for (mach_msg_type_number_t i = 0; i < n; i++) mach_port_deallocate(mach_task_self(), th[i]);
        vm_deallocate(mach_task_self(), (vm_address_t)th, n * sizeof(thread_t));
    }
    return NULL;
}
int trs_go(u32 hz) {
    if (tsR_ || !tfA) return 0;
    if (hz < 10) hz = 10;
    if (hz > 1000) hz = 1000;
    tsUs = 1000000 / hz;
    tsR_ = 1;
    if (pthread_create(&tsT, NULL, tsp, NULL)) { tsR_ = 0; return 0; }
    return 1;
}
void trs_stop(void) {
    if (!tsR_) return;
    tsR_ = 0;
    pthread_join(tsT, NULL);
}
int trs_run(void) { return tsR_; }
void trs_lab(u32 l) { tsLb = l & 7; }
u32 trs_cur(void) { return tsLb; }
u32 trs_fq(trfq *out, u32 max) {
    u32 n = 0;
    for (u32 i = 0; i < TR_FT && n < max; i++) if (tqT[i].key) out[n++] = tqT[i];
    return n;
}
void trs_tot(u64 *o, u64 *all) { memcpy(o, tqL, sizeof(tqL)); *all = tqA; }
void trs_clr(void) {
    int r = tsR_;
    u32 hz = tsUs ? 1000000 / tsUs : 100;
    if (r) trs_stop();
    memset(tqT, 0, sizeof(tqT));
    memset(tqL, 0, sizeof(tqL));
    tqA = 0;
    atomic_store(&tsH, 0);
    memset(tsR, 0, sizeof(tsR));
    if (r) trs_go(hz);
}
int trs_smp(u64 since, trsm *out, int max) {
    u64 hd = atomic_load(&tsH);
    u64 st = hd > TR_SN ? hd - TR_SN : 0;
    int n = 0;
    for (u64 i = st; i < hd && n < max; i++) {
        trsm c = tsR[i % TR_SN];
        if (c.ts < since || !c.ts) continue;
        out[n++] = c;
    }
    return n;
}
u64 trs_cnt(void) { return tqA; }
static pthread_mutex_t tmL = PTHREAD_MUTEX_INITIALIZER;
static u64 *tmA, *tmV;
static u64 tmN, tmC;
static int tmT, tmX, tmB;
static unsigned char *tmK;
double trm_dec(int ty, u64 r) {
    if (ty == 0) { uint32_t b = (uint32_t)r; float f; memcpy(&f, &b, 4); return f; }
    if (ty == 1) { double d; memcpy(&d, &r, 8); return d; }
    if (ty == 2) return (double)(int32_t)(uint32_t)r;
    return (double)(int64_t)r;
}
int trm_rd(u64 a, int ty, u64 *raw) {
    u64 v = 0;
    size_t w = (ty == 0 || ty == 2) ? 4 : 8;
    if (!trr((void *)a, &v, w)) return 0;
    *raw = v;
    return 1;
}
static int tmm(int mode, double a, double b, double old, double cur) {
    if (isnan(cur) || isinf(cur)) return 0;
    switch (mode) {
    case 0: return fabs(cur - a) <= b;
    case 1: return cur >= a && cur <= b;
    case 2: return cur != old;
    case 3: return cur == old;
    case 4: return cur > old;
    case 5: return cur < old;
    case 6: return fabs((cur - old) - a) <= b;
    }
    return 0;
}
u64 trm_first(int ty, int mode, double a, double b, u64 cap) {
    pthread_mutex_lock(&tmL);
    tmB = 1;
    free(tmA); free(tmV);
    tmA = tmV = NULL; tmN = 0; tmX = 0; tmT = ty;
    tmC = cap > 4000000 ? 4000000 : cap;
    tmA = (u64 *)malloc(tmC * 8);
    tmV = (u64 *)malloc(tmC * 8);
    if (!tmK) tmK = (unsigned char *)malloc(1 << 20);
    if (!tmA || !tmV || !tmK) { free(tmA); free(tmV); tmA = tmV = NULL; tmB = 0; pthread_mutex_unlock(&tmL); return 0; }
    size_t w = (ty == 0 || ty == 2) ? 4 : 8;
    vm_address_t addr = 0;
    for (;;) {
        vm_size_t sz = 0;
        vm_region_basic_info_data_64_t bi;
        mach_msg_type_number_t c = VM_REGION_BASIC_INFO_COUNT_64;
        mach_port_t on;
        if (vm_region_64(mach_task_self(), &addr, &sz, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&bi, &c, &on) != KERN_SUCCESS) break;
        int rw = (bi.protection & (VM_PROT_READ | VM_PROT_WRITE)) == (VM_PROT_READ | VM_PROT_WRITE) && !(bi.protection & VM_PROT_EXECUTE);
        if (rw && sz <= (1ull << 30)) {
            for (vm_address_t o = 0; o < sz && !tmX; o += (1 << 20)) {
                size_t len = sz - o < (1 << 20) ? sz - o : (1 << 20);
                if (!trr((void *)(addr + o), tmK, len)) continue;
                for (size_t k = 0; k + w <= len; k += w) {
                    u64 raw = 0;
                    memcpy(&raw, tmK + k, w);
                    double v = trm_dec(ty, raw);
                    if (!tmm(mode, a, b, 0, v)) continue;
                    u64 ad = addr + o + k;
                    if ((ad >= (u64)tmA && ad < (u64)tmA + tmC * 8) || (ad >= (u64)tmV && ad < (u64)tmV + tmC * 8) || (ad >= (u64)tmK && ad < (u64)tmK + (1 << 20))) continue;
                    if (tmN >= tmC) { tmX = 1; break; }
                    tmA[tmN] = ad; tmV[tmN] = raw; tmN++;
                }
            }
        }
        if (tmX) break;
        addr += sz;
        if (!addr) break;
    }
    u64 r = tmN;
    tmB = 0;
    pthread_mutex_unlock(&tmL);
    return r;
}
u64 trm_next(int mode, double a, double b) {
    pthread_mutex_lock(&tmL);
    tmB = 1;
    u64 k = 0;
    for (u64 i = 0; i < tmN; i++) {
        u64 raw;
        if (!trm_rd(tmA[i], tmT, &raw)) continue;
        double cur = trm_dec(tmT, raw), old = trm_dec(tmT, tmV[i]);
        if (!tmm(mode, a, b, old, cur)) continue;
        tmA[k] = tmA[i]; tmV[k] = raw; k++;
    }
    tmN = k;
    tmB = 0;
    pthread_mutex_unlock(&tmL);
    return k;
}
u64 trm_cnt(void) { return tmN; }
int trm_trunc(void) { return tmX; }
int trm_busy(void) { return tmB; }
int trm_item(u64 i, u64 *ad, double *old, double *cur) {
    int r = 0;
    if (pthread_mutex_trylock(&tmL)) return 0;
    if (i < tmN) {
        u64 raw;
        *ad = tmA[i];
        *old = trm_dec(tmT, tmV[i]);
        *cur = trm_rd(tmA[i], tmT, &raw) ? trm_dec(tmT, raw) : NAN;
        r = 1;
    }
    pthread_mutex_unlock(&tmL);
    return r;
}
void trm_clr(void) {
    pthread_mutex_lock(&tmL);
    free(tmA); free(tmV);
    tmA = tmV = NULL; tmN = 0; tmX = 0;
    pthread_mutex_unlock(&tmL);
}
