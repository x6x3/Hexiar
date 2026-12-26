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
#include <malloc/malloc.h>
#include <sys/socket.h>
#include <netinet/in.h>
#include <arpa/inet.h>
#include <signal.h>
#include <setjmp.h>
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
    volatile int lf;
    volatile u32 cap;
    volatile u64 sec;
    u32 sc;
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
static u64 trL[64];
static volatile u32 trN;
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
static int trg(struct trh *h, void *a0) {
    if (h->lf) {
        u32 n = trN > 64 ? 64 : trN;
        int f = 0;
        for (u32 i = 0; i < n; i++) if (trL[i] == (u64)a0) { f = 1; break; }
        if (!f) return 0;
    }
    if (h->cap) {
        u64 s = trn() / 1000000000ull;
        if (s != h->sec) { h->sec = s; h->sc = 0; }
        if (++h->sc > h->cap) { h->on = 0; return 0; }
    }
    return 1;
}
static __attribute__((noinline)) u64 tci(int n, SIG, void **fp) {
    struct trh *h = &trH[n];
    typedef u64 (*F)(SIG);
    F o = (F)h->orig;
    if (!o) return 0;
    if (!h->on || !trg(h, a0)) return o(CAL);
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
    if (!h->on || !trg(h, a0)) return o(CAL);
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
SL(64)
SL(65)
SL(66)
SL(67)
SL(68)
SL(69)
SL(70)
SL(71)
SL(72)
SL(73)
SL(74)
SL(75)
SL(76)
SL(77)
SL(78)
SL(79)
SL(80)
SL(81)
SL(82)
SL(83)
SL(84)
SL(85)
SL(86)
SL(87)
SL(88)
SL(89)
SL(90)
SL(91)
SL(92)
SL(93)
SL(94)
SL(95)
SL(96)
SL(97)
SL(98)
SL(99)
SL(100)
SL(101)
SL(102)
SL(103)
SL(104)
SL(105)
SL(106)
SL(107)
SL(108)
SL(109)
SL(110)
SL(111)
SL(112)
SL(113)
SL(114)
SL(115)
SL(116)
SL(117)
SL(118)
SL(119)
SL(120)
SL(121)
SL(122)
SL(123)
SL(124)
SL(125)
SL(126)
SL(127)
SL(128)
SL(129)
SL(130)
SL(131)
SL(132)
SL(133)
SL(134)
SL(135)
SL(136)
SL(137)
SL(138)
SL(139)
SL(140)
SL(141)
SL(142)
SL(143)
SL(144)
SL(145)
SL(146)
SL(147)
SL(148)
SL(149)
SL(150)
SL(151)
SL(152)
SL(153)
SL(154)
SL(155)
SL(156)
SL(157)
SL(158)
SL(159)
SL(160)
SL(161)
SL(162)
SL(163)
SL(164)
SL(165)
SL(166)
SL(167)
SL(168)
SL(169)
SL(170)
SL(171)
SL(172)
SL(173)
SL(174)
SL(175)
SL(176)
SL(177)
SL(178)
SL(179)
SL(180)
SL(181)
SL(182)
SL(183)
SL(184)
SL(185)
SL(186)
SL(187)
SL(188)
SL(189)
SL(190)
SL(191)
static void *trI[TR_NH] = {hi0,hi1,hi2,hi3,hi4,hi5,hi6,hi7,hi8,hi9,hi10,hi11,hi12,hi13,hi14,hi15,hi16,hi17,hi18,hi19,hi20,hi21,hi22,hi23,hi24,hi25,hi26,hi27,hi28,hi29,hi30,hi31,hi32,hi33,hi34,hi35,hi36,hi37,hi38,hi39,hi40,hi41,hi42,hi43,hi44,hi45,hi46,hi47,hi48,hi49,hi50,hi51,hi52,hi53,hi54,hi55,hi56,hi57,hi58,hi59,hi60,hi61,hi62,hi63,hi64,hi65,hi66,hi67,hi68,hi69,hi70,hi71,hi72,hi73,hi74,hi75,hi76,hi77,hi78,hi79,hi80,hi81,hi82,hi83,hi84,hi85,hi86,hi87,hi88,hi89,hi90,hi91,hi92,hi93,hi94,hi95,hi96,hi97,hi98,hi99,hi100,hi101,hi102,hi103,hi104,hi105,hi106,hi107,hi108,hi109,hi110,hi111,hi112,hi113,hi114,hi115,hi116,hi117,hi118,hi119,hi120,hi121,hi122,hi123,hi124,hi125,hi126,hi127,hi128,hi129,hi130,hi131,hi132,hi133,hi134,hi135,hi136,hi137,hi138,hi139,hi140,hi141,hi142,hi143,hi144,hi145,hi146,hi147,hi148,hi149,hi150,hi151,hi152,hi153,hi154,hi155,hi156,hi157,hi158,hi159,hi160,hi161,hi162,hi163,hi164,hi165,hi166,hi167,hi168,hi169,hi170,hi171,hi172,hi173,hi174,hi175,hi176,hi177,hi178,hi179,hi180,hi181,hi182,hi183,hi184,hi185,hi186,hi187,hi188,hi189,hi190,hi191};
static void *trF[TR_NH] = {hf0,hf1,hf2,hf3,hf4,hf5,hf6,hf7,hf8,hf9,hf10,hf11,hf12,hf13,hf14,hf15,hf16,hf17,hf18,hf19,hf20,hf21,hf22,hf23,hf24,hf25,hf26,hf27,hf28,hf29,hf30,hf31,hf32,hf33,hf34,hf35,hf36,hf37,hf38,hf39,hf40,hf41,hf42,hf43,hf44,hf45,hf46,hf47,hf48,hf49,hf50,hf51,hf52,hf53,hf54,hf55,hf56,hf57,hf58,hf59,hf60,hf61,hf62,hf63,hf64,hf65,hf66,hf67,hf68,hf69,hf70,hf71,hf72,hf73,hf74,hf75,hf76,hf77,hf78,hf79,hf80,hf81,hf82,hf83,hf84,hf85,hf86,hf87,hf88,hf89,hf90,hf91,hf92,hf93,hf94,hf95,hf96,hf97,hf98,hf99,hf100,hf101,hf102,hf103,hf104,hf105,hf106,hf107,hf108,hf109,hf110,hf111,hf112,hf113,hf114,hf115,hf116,hf117,hf118,hf119,hf120,hf121,hf122,hf123,hf124,hf125,hf126,hf127,hf128,hf129,hf130,hf131,hf132,hf133,hf134,hf135,hf136,hf137,hf138,hf139,hf140,hf141,hf142,hf143,hf144,hf145,hf146,hf147,hf148,hf149,hf150,hf151,hf152,hf153,hf154,hf155,hf156,hf157,hf158,hf159,hf160,hf161,hf162,hf163,hf164,hf165,hf166,hf167,hf168,hf169,hf170,hf171,hf172,hf173,hf174,hf175,hf176,hf177,hf178,hf179,hf180,hf181,hf182,hf183,hf184,hf185,hf186,hf187,hf188,hf189,hf190,hf191};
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
void trh_flt(int s, int lf, u32 cap) {
    if (s < 0 || s >= TR_NH) return;
    trH[s].lf = lf;
    trH[s].cap = cap;
    trH[s].sc = 0;
}
void trh_loc(const u64 *a, u32 n) {
    if (n > 64) n = 64;
    trN = 0;
    for (u32 i = 0; i < n; i++) trL[i] = a[i];
    trN = n;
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

u64 trs_fnof(u64 pc) { return tfs(pc); }
int trh_safe(u64 tgt) {
    u32 w[40];
    u32 n = 40;
    if (!trr((void *)tgt, w, sizeof(w))) { n = 12; if (!trr((void *)tgt, w, n * 4)) return 0; }
    int w8 = 0;
    for (u32 i = 0; i < n; i++) {
        u32 x = w[i];
        u32 rd = x & 31, rn = (x >> 5) & 31, rm = (x >> 16) & 31, r2 = (x >> 10) & 31;
        int rr = 0, rw = 0;
        if ((x & 0xfc000000) == 0x14000000 || (x & 0xfc000000) == 0x94000000 || (x >> 25) == 0x6b) break;
        if (((x >> 27) & 1) && !((x >> 25) & 1)) {
            int ld = (x >> 22) & 1, v = (x >> 26) & 1, pr = ((x >> 27) & 7) == 5;
            rr |= rn == 8;
            if (!v) {
                if (ld) rw |= rd == 8; else rr |= rd == 8;
                if (pr) { if (ld) rw |= r2 == 8; else rr |= r2 == 8; }
                if (!pr && ((x >> 21) & 1) && ((x >> 10) & 3) == 2) rr |= rm == 8;
            } else {
                int q = pr ? (((x >> 30) & 3) == 2) : (((x >> 23) & 1) && ((x >> 30) & 3) == 0);
                if (!ld && q && (rd < 8 || (pr && r2 < 8))) return 0;
            }
        } else if (((x >> 26) & 7) == 4) {
            u32 sc = (x >> 23) & 7;
            if (sc >= 2 && sc != 5) rr |= rn == 8;
            if (sc == 7) rr |= rm == 8;
            rw = rd == 8;
        } else if (((x >> 26) & 7) == 5) {
            if ((x & 0x7e000000) == 0x34000000 || (x & 0x7e000000) == 0x36000000) rr |= rd == 8;
        } else if (((x >> 25) & 7) == 5) {
            rr |= rn == 8 || rm == 8 || (((x >> 24) & 0x1f) == 0x1b && r2 == 8);
            rw = rd == 8;
        } else if (((x >> 25) & 7) == 7) {
            if (!((x >> 28) & 1) && ((x >> 30) & 1) && (rn < 8 || rm < 8)) return 0;
            rr |= rn == 8 || rm == 8;
        }
        if (rr && !w8) return 0;
        if (rw) w8 = 1;
    }
    return 1;
}
void trs_rate(u32 hz) {
    if (hz < 10) hz = 10;
    if (hz > 1000) hz = 1000;
    tsUs = 1000000 / hz;
}
typedef uint8_t u8;
static _Thread_local sigjmp_buf twJ;
static _Thread_local volatile sig_atomic_t twP;
static struct sigaction twO[2];
static void twSg(int s) {
    if (twP) siglongjmp(twJ, 1);
    struct sigaction *o = s == SIGSEGV ? &twO[0] : &twO[1];
    sigaction(s, o, NULL);
    raise(s);
}
static void twGd(int on) {
    if (on) {
        struct sigaction sa;
        memset(&sa, 0, sizeof(sa));
        sa.sa_handler = twSg;
        sigemptyset(&sa.sa_mask);
        sigaction(SIGSEGV, &sa, &twO[0]);
        sigaction(SIGBUS, &sa, &twO[1]);
        twP = 1;
    } else {
        twP = 0;
        sigaction(SIGSEGV, &twO[0], NULL);
        sigaction(SIGBUS, &twO[1], NULL);
    }
}
#define TW_MX 12000
static int twh(u64 w) { return w >= 0x100000000ull && w < 0x800000000000ull && !(w & 7); }
static int twi(u64 *h, u64 k) {
    u32 i = (u32)((k >> 3) * 0x9E3779B1u) & 65535;
    for (u32 j = 0; j < 65536; j++) {
        u64 *p = &h[(i + j) & 65535];
        if (!*p) { *p = k; return 1; }
        if (*p == k) return 0;
    }
    return 0;
}
u32 trw_reg(const u64 *roots, u32 nr, u32 dp, u64 ilo, u64 ihi, trwn *out, u32 max) {
    twGd(1);
    u64 *sn = (u64 *)calloc(65536, 8);
    u64 *qa = (u64 *)malloc(TW_MX * 8);
    u8 *qd = (u8 *)malloc(TW_MX);
    u8 *qf = (u8 *)malloc(TW_MX);
    u8 *bf = (u8 *)malloc(0x400);
    u32 qh = 0, qt = 0, no = 0;
    u64 dl = trn() + 1500000000ull;
    u32 bud = 300000;
    if (!sn || !qa || !qd || !qf || !bf) goto done;
    for (u32 i = 0; i < nr && qt < TW_MX; i++) {
        if (twh(roots[i]) && twi(sn, roots[i])) { qa[qt] = roots[i]; qd[qt] = 0; qf[qt] = 8; qt++; }
    }
    while (qh < qt && no < max) {
        if ((no & 63) == 0 && trn() > dl) break;
        u64 a = qa[qh];
        u32 d = qd[qh], fl = qf[qh];
        qh++;
        if (sigsetjmp(twJ, 1) != 0) continue;
        u32 n = 0x400;
        if (!trr((void *)a, bf, n)) { n = 0x80; if (!trr((void *)a, bf, n)) continue; }
        u64 *w = (u64 *)bf;
        u32 nw = n / 8;
        u64 vt = w[0] & TRM;
        int im = vt >= ilo && vt < ihi;
        int sy = !im && vt >= 0x180000000ull && vt < 0x400000000ull && !(fl & 8);
        trwn *o = &out[no++];
        o->a = a; o->vt = im ? vt : 0; o->sz = n;
        o->fl = (im ? 1 : 0) | (fl & 2) | (sy ? 4 : 0) | (d << 8);
        if (d >= dp || sy) continue;
        int nv = 0;
        for (u32 i = 0; i + 2 < nw && nv < 4 && bud > 600; i++) {
            u64 b = w[i], e = w[i + 1], c = w[i + 2];
            if (!twh(b) || !twh(e) || !twh(c) || b >= e || e > c || c - b > 0x800000) continue;
            u64 len = e - b;
            int hit = 0;
            bud -= 40;
            for (u32 st = 8; st <= 16 && !hit; st += 8) {
                if (len % st) continue;
                u64 ne = len / st;
                if (ne < 1 || ne > 1024) continue;
                u32 tot = ne < 32 ? (u32)ne : 32, good = 0;
                for (u32 k = 0; k < tot; k++) {
                    u64 p;
                    if (!trr((void *)(b + k * st), &p, 8)) break;
                    if (twh(p)) good++;
                }
                if (good < 1 || good * 10 < tot * 7) continue;
                hit = 1;
                bud = bud > 520 ? bud - 520 : 0;
                for (u64 k = 0; k < ne && k < 512; k++) {
                    u64 p;
                    if (!trr((void *)(b + k * st), &p, 8)) break;
                    if (twh(p) && qt < TW_MX && twi(sn, p)) { qa[qt] = p; qd[qt] = (u8)(d + 1); qf[qt] = 2; qt++; }
                }
            }
            for (u32 st = 24; st <= 512 && !hit; st += 8) {
                if (len % st) continue;
                u64 ne = len / st;
                if (ne < 3 || ne > 256) continue;
                u32 tot = ne < 8 ? (u32)ne : 8, good = 0;
                for (u32 k = 0; k < tot; k++) {
                    u64 p;
                    if (!trr((void *)(b + k * st), &p, 8)) break;
                    p &= TRM;
                    if (p >= ilo && p < ihi) good++;
                }
                if (good < 3 || good * 10 < tot * 8) continue;
                hit = 1;
                for (u64 k = 0; k < ne && qt < TW_MX; k++) {
                    u64 ea = b + k * st;
                    if (twi(sn, ea)) { qa[qt] = ea; qd[qt] = (u8)(d + 1); qf[qt] = 2; qt++; }
                }
            }
            if (hit) nv++;
        }
        for (u32 i = 1; i < nw; i++) {
            u64 p = w[i];
            if (twh(p) && qt < TW_MX - 1200 && twi(sn, p)) { qa[qt] = p; qd[qt] = (u8)(d + 1); qf[qt] = 0; qt++; }
        }
    }
done:
    twGd(0);
    free(sn); free(qa); free(qd); free(qf); free(bf);
    return no;
}
typedef struct { u64 ilo, ihi; u32 mn, mx, n, max; trwn *o; u64 dl; } twc;
static kern_return_t twr(task_t t, vm_address_t a, vm_size_t s, void **o) { *o = (void *)a; return KERN_SUCCESS; }
static void twb(task_t t, void *cx, unsigned ty, vm_range_t *r, unsigned n) {
    twc *x = (twc *)cx;
    if (trn() > x->dl) { x->n = x->n; return; }
    for (unsigned i = 0; i < n && x->n < x->max; i++) {
        if (r[i].size < x->mn || r[i].size > x->mx || (r[i].address & 7)) continue;
        u64 w;
        if (!trr((void *)r[i].address, &w, 8)) continue;
        w &= TRM;
        if (w < x->ilo || w >= x->ihi) continue;
        trwn *o = &x->o[x->n++];
        o->a = r[i].address; o->vt = w; o->sz = (u32)r[i].size; o->fl = 1;
    }
}
u32 trw_heap(u64 ilo, u64 ihi, u32 mn, u32 mx, trwn *out, u32 max) {
    vm_address_t *z = NULL;
    unsigned zn = 0;
    if (malloc_get_all_zones(0, NULL, &z, &zn) != KERN_SUCCESS || !z) return 0;
    twc c = {ilo, ihi, mn, mx, 0, max, out, trn() + 3000000000ull};
    twGd(1);
    for (unsigned i = 0; i < zn && c.n < max; i++) {
        malloc_zone_t *zo = (malloc_zone_t *)z[i];
        if (!zo || !zo->introspect || !zo->introspect->enumerator) continue;
        if (sigsetjmp(twJ, 1) != 0) continue;
        zo->introspect->enumerator(mach_task_self(), &c, MALLOC_PTR_IN_USE_RANGE_TYPE, (vm_address_t)zo, twr, twb);
    }
    twGd(0);
    return c.n;
}
typedef struct { const u64 *tg; u32 nt, n, max; u64 lo, hi; trwn *o; u8 *bf; u64 dl; } trc2;
static void trb(task_t t, void *cx, unsigned ty, vm_range_t *r, unsigned n) {
    trc2 *x = (trc2 *)cx;
    for (unsigned i = 0; i < n && x->n < x->max; i++) {
        if (trn() > x->dl) return;
        if (r[i].size < 0x40 || r[i].size > 0x4000 || (r[i].address & 7)) continue;
        if (!trr((void *)r[i].address, x->bf, r[i].size)) continue;
        int hit = -1;
        u32 ho = 0;
        for (size_t k = 0; k + 8 <= r[i].size && hit < 0; k += 8) {
            u64 q;
            memcpy(&q, x->bf + k, 8);
            if (q < x->lo || q > x->hi) continue;
            for (u32 j = 0; j < x->nt; j++) if (q == x->tg[j]) { hit = (int)j; ho = (u32)k; break; }
        }
        if (hit < 0 || r[i].address == x->tg[hit]) continue;
        int self = 0;
        for (u32 j = 0; j < x->nt; j++) if (x->tg[j] == r[i].address) self = 1;
        if (self) continue;
        u64 w = 0;
        memcpy(&w, x->bf, 8);
        trwn *o = &x->o[x->n++];
        o->a = r[i].address; o->vt = w & TRM; o->sz = (u32)r[i].size; o->fl = (u32)hit | (ho << 8);
    }
}
u32 trw_refs(const u64 *tg, u32 nt, trwn *out, u32 max) {
    if (!nt || nt > 64) return 0;
    vm_address_t *z = NULL;
    unsigned zn = 0;
    if (malloc_get_all_zones(0, NULL, &z, &zn) != KERN_SUCCESS || !z) return 0;
    trc2 c = {tg, nt, 0, max, ~0ull, 0, out, (u8 *)malloc(0x4000), trn() + 4000000000ull};
    if (!c.bf) return 0;
    for (u32 j = 0; j < nt; j++) { if (tg[j] < c.lo) c.lo = tg[j]; if (tg[j] > c.hi) c.hi = tg[j]; }
    twGd(1);
    for (unsigned i = 0; i < zn && c.n < max; i++) {
        malloc_zone_t *zo = (malloc_zone_t *)z[i];
        if (!zo || !zo->introspect || !zo->introspect->enumerator) continue;
        if (sigsetjmp(twJ, 1) != 0) continue;
        zo->introspect->enumerator(mach_task_self(), &c, MALLOC_PTR_IN_USE_RANGE_TYPE, (vm_address_t)zo, twr, trb);
    }
    twGd(0);
    free(c.bf);
    return c.n;
}
u32 trw_kids(u64 base, trwn *out, u32 max) {
    u64 b[0x60];
    if (!trr((void *)base, b, sizeof(b))) return 0;
    u32 n = 0;
    for (u32 i = 1; i < 0x60 && n < max; i++) {
        u64 q = b[i];
        if (q < 0x100000000ull || q >= 0x800000000000ull || (q & 7) || q == base) continue;
        size_t s = malloc_size((const void *)q);
        if (s < 0x30 || s > 0x2000) continue;
        u64 w = 0;
        trr((const void *)q, &w, 8);
        out[n].a = q; out[n].vt = w & TRM; out[n].sz = (u32)s; out[n].fl = i * 8; n++;
    }
    return n;
}
int trw_rd(u64 a, void *o, u32 n) { return trr((const void *)a, o, n); }
#define TF_OBJ 640
#define TF_WIN 0x300
#define TF_SL (TF_WIN / 4)
typedef struct { u64 a; u32 fail, dead, init, sz; } tgo;
static tgo tgO[TF_OBJ];
static trfd *tgS;
static u32 tgN;
static u64 tgH[2048];
static pthread_mutex_t tgL = PTHREAD_MUTEX_INITIALIZER;
static u64 tfT0, tfTk, tfCg;
static u32 tfAl;
static inline float tff(u32 r) { float f; memcpy(&f, &r, 4); return f; }
static inline int tfv(float f) { return isfinite(f) && fabsf(f) < 1e7f && (f == 0 || fabsf(f) > 1e-6f); }
static void tfi(trfd *s, u32 ms, u32 d, u32 gk) {
    s->sinc++; s->ssum += d; s->gk |= gk;
    if (s->lti) {
        u32 g = ms - s->lti;
        if (g >= 250 && g <= 2000) { s->sper++; s->sgap += g; }
    }
    s->lti = ms;
}
static void tfe(trfd *s, float fn) {
    if (s->rlen >= 3 && s->lt > s->rt0) {
        float du = (float)(s->lt - s->rt0) / 1000.f, dd = fabsf(s->runl - s->run0);
        if (du >= 0.4f && dd > 0.05f) {
            s->crate = dd / du;
            if (s->rdir == 1) {
                if (s->runl <= 0.1f * s->run0 + 0.05f) {
                    s->cdn++;
                    if (s->jmv > 0 && fabsf(s->run0 - s->jmv) <= 0.15f * s->jmv) s->cdk++;
                } else s->cdp++;
            } else if (s->rdir == 2 && fn <= 0.1f * s->runl) s->cun++;
        }
    }
    s->rdir = 0; s->rlen = 0;
}
static void tfc(trfd *s, u32 nw, u32 ms, u32 g) {
    u32 od = s->raw;
    s->raw = nw;
    float fo = tff(od), fn = tff(nw);
    int fok = tfv(fo) && tfv(fn);
    if (!s->nch && tfv(fo)) { s->mn = fo; s->mx = fo; }
    s->nch++;
    if (g == 1) s->chm++; else if (g == 0) s->chi++; else if (g == 2) s->cha++;
    if (fok) {
        float d = fn - fo, th = fmaxf(2.f, 0.25f * fabsf(fo));
        if (fn < s->mn) s->mn = fn;
        if (fn > s->mx) s->mx = fn;
        s->sad += fabsf(d);
        if (d > 0) s->up++; else if (d < 0) s->dn++;
        if (d <= -1.f && fo <= 10000.f && fn >= 0.f) s->drp++;
        if (fo == floorf(fo) && fn == floorf(fn) && fo >= 0 && fn < 1e6f) {
            if (d >= 1.f && d <= 10.f) tfi(s, ms, (u32)d, 2);
            else if (d <= -10.f) s->big++;
        }
        if (d > 0 && fo <= 0.05f && fn >= 0.5f && fn <= 3000.f) {
            tfe(s, fn); s->jup++; s->jmv = fn;
        } else if (d < 0 && d >= -th) {
            if (s->rdir != 1) { tfe(s, fn); s->rdir = 1; s->run0 = fo; s->rt0 = s->lt ? s->lt : ms; }
            s->rlen++; s->runl = fn;
        } else if (d > 0 && d <= th) {
            if (s->rdir != 2) { tfe(s, fn); s->rdir = 2; s->run0 = fo; s->rt0 = s->lt ? s->lt : ms; }
            s->rlen++; s->runl = fn;
        } else tfe(s, fn);
    }
    int32_t io = (int32_t)od, in = (int32_t)nw;
    if (io >= 0 && in >= 0 && in < 1000000 && io < 1000000) {
        int64_t di = (int64_t)in - io;
        if (di >= 1 && di <= 10) tfi(s, ms, (u32)di, 1);
        else if (di <= -10) s->big++;
    }
    s->lt = ms ? ms : 1;
}
static int tfh(u64 a) {
    u32 i = (u32)((a >> 3) * 0x9E3779B1u) & 2047;
    for (u32 j = 0; j < 2048; j++) {
        u64 *p = &tgH[(i + j) & 2047];
        if (!*p) { *p = a; return 1; }
        if (*p == a) return 0;
    }
    return 0;
}
u32 trf_add(const u64 *a, u32 n) {
    pthread_mutex_lock(&tgL);
    if (!tgS) { tgS = (trfd *)calloc((size_t)TF_OBJ * TF_SL, sizeof(trfd)); if (tgS) tfT0 = trn(); }
    u32 k = 0;
    for (u32 i = 0; i < n && tgS && tgN < TF_OBJ; i++) {
        if (!a[i] || (a[i] & 3)) continue;
        if (!tfh(a[i])) continue;
        memset(&tgO[tgN], 0, sizeof(tgo));
        tgO[tgN].a = a[i];
        tgN++; k++;
    }
    pthread_mutex_unlock(&tgL);
    return k;
}
u32 trf_tick(void) {
    if (pthread_mutex_trylock(&tgL)) return 0;
    if (!tgS) { pthread_mutex_unlock(&tgL); return 0; }
    u64 now = trn();
    u32 ms = (u32)((now - tfT0) / 1000000ull);
    u32 lb = tsLb & 7;
    u32 g = lb == 1 ? 1 : (lb == 0 ? 0 : ((lb == 2 || lb == 3 || lb == 6) ? 2 : 3));
    u32 chg = 0, al = 0;
    u32 buf[TF_SL];
    for (u32 i = 0; i < tgN; i++) {
        tgo *o = &tgO[i];
        if (o->dead) continue;
        u32 n = o->sz ? o->sz : TF_WIN;
        if (!trr((void *)o->a, buf, n)) {
            if (n == TF_WIN && trr((void *)o->a, buf, 0x100)) { o->sz = 0x100; n = 0x100; }
            else { if (++o->fail >= 5) o->dead = 1; continue; }
        }
        al++;
        o->fail = 0;
        trfd *s = &tgS[(size_t)i * TF_SL];
        u32 sl = n / 4;
        if (!o->init) { for (u32 k = 0; k < sl; k++) s[k].raw = buf[k]; o->init = 1; continue; }
        for (u32 k = 0; k < sl; k++) {
            if (buf[k] == s[k].raw) continue;
            tfc(&s[k], buf[k], ms, g);
            chg++;
        }
    }
    tfTk++; tfCg += chg; tfAl = al;
    pthread_mutex_unlock(&tgL);
    return chg;
}
u32 trf_sum(trfs *out, u32 max, u32 minch) {
    pthread_mutex_lock(&tgL);
    u32 n = 0;
    for (u32 i = 0; tgS && i < tgN && n < max; i++) {
        trfd *s = &tgS[(size_t)i * TF_SL];
        u32 sl = (tgO[i].sz ? tgO[i].sz : TF_WIN) / 4;
        for (u32 k = 0; k < sl && n < max; k++) {
            if (s[k].nch < minch) continue;
            out[n].addr = tgO[i].a + k * 4; out[n].obj = i; out[n].off = k * 4; out[n].d = s[k];
            if (out[n].d.rdir == 1) tfe(&out[n].d, 0);
            n++;
        }
    }
    pthread_mutex_unlock(&tgL);
    return n;
}
int trf_slot(u32 obj, u32 off, trfd *out) {
    int r = 0;
    pthread_mutex_lock(&tgL);
    if (tgS && obj < tgN && off < (tgO[obj].sz ? tgO[obj].sz : TF_WIN) && tgO[obj].init) { *out = tgS[(size_t)obj * TF_SL + off / 4]; r = 1; }
    pthread_mutex_unlock(&tgL);
    return r;
}
int trf_obj(u32 i, u64 *a, u32 *sz) {
    int r = 0;
    pthread_mutex_lock(&tgL);
    if (i < tgN) { *a = tgO[i].a; *sz = tgO[i].dead ? 0 : (tgO[i].sz ? tgO[i].sz : TF_WIN); r = 1; }
    pthread_mutex_unlock(&tgL);
    return r;
}
u32 trf_nobj(void) { return tgN; }
void trf_stat(u32 *al, u64 *tk, u64 *cg) { *al = tfAl; *tk = tfTk; *cg = tfCg; }
void trf_clr(void) {
    pthread_mutex_lock(&tgL);
    free(tgS);
    tgS = NULL; tgN = 0; tfTk = 0; tfCg = 0; tfAl = 0;
    memset(tgO, 0, sizeof(tgO));
    memset(tgH, 0, sizeof(tgH));
    pthread_mutex_unlock(&tgL);
}
#define TK_N 256
#define TK_S 16
typedef struct { u64 t; u32 len; u8 dir, n; u8 b[40]; } tks;
typedef struct {
    int fd;
    u32 port, chk;
    char ip[48];
    _Atomic u64 sp, sb, rp, rb;
    u64 t0, t1;
    _Atomic u32 ns;
    tks s[TK_S];
} tkf;
static tkf tkT[TK_N];
static volatile int tkM[1024];
static _Atomic int tkU;
static volatile int tkOn;
static pthread_mutex_t tkL = PTHREAD_MUTEX_INITIALIZER;
static ssize_t (*tkSn)(int, const void *, size_t, int);
static ssize_t (*tkSt)(int, const void *, size_t, int, const struct sockaddr *, socklen_t);
static ssize_t (*tkSm)(int, const struct msghdr *, int);
static ssize_t (*tkRc)(int, void *, size_t, int);
static ssize_t (*tkRf)(int, void *, size_t, int, struct sockaddr *, socklen_t *);
static int tkfmt(const struct sockaddr *sa, char *ip, u32 *port) {
    if (sa->sa_family == AF_INET) {
        const struct sockaddr_in *p = (const struct sockaddr_in *)sa;
        inet_ntop(AF_INET, &p->sin_addr, ip, 48);
        *port = ntohs(p->sin_port);
        return 1;
    }
    if (sa->sa_family == AF_INET6) {
        const struct sockaddr_in6 *p = (const struct sockaddr_in6 *)sa;
        inet_ntop(AF_INET6, &p->sin6_addr, ip, 48);
        *port = ntohs(p->sin6_port);
        return 1;
    }
    return 0;
}
static tkf *tkg(int fd, const struct sockaddr *dst) {
    if (fd < 0 || fd >= 1024) return NULL;
    int k = tkM[fd];
    tkf *e = k ? &tkT[k - 1] : NULL;
    if (e && !dst && (++e->chk & 255)) return e;
    struct sockaddr_storage ss;
    socklen_t sl = sizeof(ss);
    const struct sockaddr *sa = dst;
    if (!sa) {
        if (getpeername(fd, (struct sockaddr *)&ss, &sl) != 0) return e;
        sa = (const struct sockaddr *)&ss;
    }
    char ip[48] = {0};
    u32 pt = 0;
    if (!tkfmt(sa, ip, &pt)) return e;
    if (e && e->port == pt && !strcmp(e->ip, ip)) return e;
    pthread_mutex_lock(&tkL);
    int u = atomic_load(&tkU);
    if (u >= TK_N) { pthread_mutex_unlock(&tkL); return e; }
    tkf *n = &tkT[u];
    memset(n, 0, sizeof(*n));
    n->fd = fd; n->port = pt; n->t0 = trn();
    strncpy(n->ip, ip, 47);
    atomic_store(&tkU, u + 1);
    tkM[fd] = u + 1;
    pthread_mutex_unlock(&tkL);
    return n;
}
static void tkr(int fd, const void *p, long n, int dir, const struct sockaddr *dst) {
    if (!tkOn || n <= 0 || !p) return;
    tkf *e = tkg(fd, dst);
    if (!e) return;
    e->t1 = trn();
    if (dir) { atomic_fetch_add(&e->rp, 1); atomic_fetch_add(&e->rb, (u64)n); }
    else { atomic_fetch_add(&e->sp, 1); atomic_fetch_add(&e->sb, (u64)n); }
    u32 q = atomic_fetch_add(&e->ns, 1);
    u32 j = q < 8 ? q : 8 + (q - 8) % 8;
    tks *s = &e->s[j];
    s->t = e->t1; s->len = (u32)n; s->dir = (u8)dir;
    u32 c = n < 40 ? (u32)n : 40;
    memcpy(s->b, p, c);
    s->n = (u8)c;
}
static ssize_t hSn(int fd, const void *p, size_t n, int f) {
    ssize_t r = tkSn(fd, p, n, f);
    if (r > 0) tkr(fd, p, r, 0, NULL);
    return r;
}
static ssize_t hSt(int fd, const void *p, size_t n, int f, const struct sockaddr *a, socklen_t l) {
    ssize_t r = tkSt(fd, p, n, f, a, l);
    if (r > 0) tkr(fd, p, r, 0, a && l >= 2 ? a : NULL);
    return r;
}
static ssize_t hSm(int fd, const struct msghdr *m, int f) {
    ssize_t r = tkSm(fd, m, f);
    if (r > 0 && m && m->msg_iov && m->msg_iovlen > 0) tkr(fd, m->msg_iov[0].iov_base, r, 0, m->msg_name && m->msg_namelen >= 2 ? (const struct sockaddr *)m->msg_name : NULL);
    return r;
}
static ssize_t hRc(int fd, void *p, size_t n, int f) {
    ssize_t r = tkRc(fd, p, n, f);
    if (r > 0) tkr(fd, p, r, 1, NULL);
    return r;
}
static ssize_t hRf(int fd, void *p, size_t n, int f, struct sockaddr *a, socklen_t *l) {
    ssize_t r = tkRf(fd, p, n, f, a, l);
    if (r > 0) tkr(fd, p, r, 1, NULL);
    return r;
}
int trk_ini(void) {
    static int dn;
    if (dn) return dn;
    mshk ms = (mshk)dlsym(RTLD_DEFAULT, "MSHookFunction");
    if (!ms) return 0;
    void *o;
    int k = 0;
    o = NULL; ms(dlsym(RTLD_DEFAULT, "send"), (void *)hSn, &o); if (o) { tkSn = o; k++; }
    o = NULL; ms(dlsym(RTLD_DEFAULT, "sendto"), (void *)hSt, &o); if (o) { tkSt = o; k++; }
    o = NULL; ms(dlsym(RTLD_DEFAULT, "sendmsg"), (void *)hSm, &o); if (o) { tkSm = o; k++; }
    o = NULL; ms(dlsym(RTLD_DEFAULT, "recv"), (void *)hRc, &o); if (o) { tkRc = o; k++; }
    o = NULL; ms(dlsym(RTLD_DEFAULT, "recvfrom"), (void *)hRf, &o); if (o) { tkRf = o; k++; }
    dn = k;
    tkOn = 1;
    return k;
}
void trk_on(int on) { tkOn = on; }
void trk_clr(void) {
    pthread_mutex_lock(&tkL);
    atomic_store(&tkU, 0);
    memset((void *)tkM, 0, sizeof(tkM));
    pthread_mutex_unlock(&tkL);
}
int trk_cnt(void) { return atomic_load(&tkU); }
int trk_get(int i, int *fd, char *ip, uint32_t *port, uint64_t *v, uint32_t *ns) {
    if (i < 0 || i >= atomic_load(&tkU)) return 0;
    tkf *e = &tkT[i];
    *fd = e->fd; *port = e->port;
    memcpy(ip, e->ip, 48);
    v[0] = atomic_load(&e->sp); v[1] = atomic_load(&e->sb); v[2] = atomic_load(&e->rp); v[3] = atomic_load(&e->rb);
    v[4] = e->t0; v[5] = e->t1;
    *ns = atomic_load(&e->ns);
    return 1;
}
int trk_smp(int i, uint32_t j, uint64_t *t, uint32_t *len, uint32_t *dir, uint8_t *out, uint32_t *n) {
    if (i < 0 || i >= atomic_load(&tkU) || j >= TK_S) return 0;
    tks *s = &tkT[i].s[j];
    if (!s->t) return 0;
    *t = s->t; *len = s->len; *dir = s->dir; *n = s->n;
    memcpy(out, s->b, 40);
    return 1;
}
