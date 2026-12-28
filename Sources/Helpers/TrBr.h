#ifndef TRBH
#define TRBH
#include <stdint.h>
#include <stddef.h>
#define TRNH 192
#define TRNB 600
typedef struct {
    uint64_t seq, ts, dur, tid, ret, lr;
    uint32_t hk, pad;
    uint64_t x[8];
    double d[4];
    double rd;
    uint64_t bt[5];
} trev;
typedef struct {
    uint64_t ts, tid;
    uint64_t f[5];
    uint32_t lab, pad;
} trsm;
typedef struct {
    uint64_t key;
    uint32_t slf, inc;
} trfq;
uint64_t trn(void);
int hadd(uint64_t tgt, int ty);
void hon(int s, int on);
void hflt(int s, int lf, uint32_t cap);
void hloc(const uint64_t *a, uint32_t n);
uint64_t hcnt(int s);
uint32_t hbkt(int s, uint32_t *out, int max);
uint64_t hdrp(void);
void hrst(void);
uint64_t hhd(void);
int hevs(uint64_t aft, trev *out, int max);
int binf(uint32_t idx, uint64_t *base, uint64_t *tlo, uint64_t *thi, uint64_t *end);
uint32_t bfn(uint32_t idx, uint64_t *out, uint32_t max);
void sfn(const uint64_t *a, uint32_t n, uint64_t lo, uint64_t hi);
int sbeg(uint32_t hz);
void sstp(void);
int srun(void);
void slab(uint32_t l);
uint32_t scur(void);
uint32_t sfrq(trfq *out, uint32_t max);
void stot(uint64_t *out8, uint64_t *all);
void sclr(void);
int ssmp(uint64_t snc, trsm *out, int max);
uint64_t scnt(void);
uint64_t vfst(int ty, int mode, double a, double b, uint64_t cap);
uint64_t vnxt(int mode, double a, double b);
uint64_t vcnt(void);
int vtrn(void);
int vitm(uint64_t i, uint64_t *addr, double *old, double *cur);
int vrd(uint64_t addr, int ty, uint64_t *raw);
double vdec(int ty, uint64_t raw);
void vclr(void);
int vbsy(void);
typedef struct {
    uint64_t a, vt;
    uint32_t sz, fl;
} trwn;
typedef struct {
    uint32_t raw, nch, up, dn, drp, sinc, ssum, sper, sgap, big, cdn, cdp, cdk, jup, cun, rlen, rdir, lt, lti, rt0, gk, chi, chm, cha;
    float mn, mx, sad, crt, jmv, run0, runl;
} trfd;
typedef struct {
    uint64_t addr;
    uint32_t obj, off;
    trfd d;
} trfs;
uint64_t sof(uint64_t pc);
int hsaf(uint64_t tgt);
void srat(uint32_t hz);
uint32_t wreg(const uint64_t *rts, uint32_t nr, uint32_t dp, uint64_t ilo, uint64_t ihi, trwn *out, uint32_t max);
uint32_t whp(uint64_t ilo, uint64_t ihi, uint32_t mn, uint32_t mx, trwn *out, uint32_t max);
uint32_t wref(const uint64_t *tg, uint32_t nt, trwn *out, uint32_t max);
uint32_t wkid(uint64_t base, trwn *out, uint32_t max);
int wrd(uint64_t a, void *o, uint32_t n);
uint32_t fadd(const uint64_t *a, uint32_t n);
uint32_t ftik(void);
uint32_t fsum(trfs *out, uint32_t max, uint32_t mnc);
int fslt(uint32_t obj, uint32_t off, trfd *out);
int fobj(uint32_t i, uint64_t *a, uint32_t *sz);
uint32_t fnum(void);
void fsta(uint32_t *alv, uint64_t *tks, uint64_t *chg);
void fclr(void);
int kini(void);
void kon(int on);
void kclr(void);
int kcnt(void);
int kget(int i, int *fd, char *ip, uint32_t *port, uint64_t *v, uint32_t *ns);
int ksmp(int i, uint32_t j, uint64_t *t, uint32_t *len, uint32_t *dir, uint8_t *out, uint32_t *n);
size_t grem(void);
void gon(void);
void goff(void);
uint64_t gflt(void);
int gblk(void (^ _Nonnull __attribute__((noescape)) b)(void));
void * _Nullable ginv(void * _Nullable (* _Nonnull f)(const void * _Nullable, void * _Nullable, void * _Nullable * _Nullable, void * _Nullable * _Nullable), const void * _Nullable m, void * _Nullable o, void * _Nullable * _Nullable a, void * _Nullable * _Nullable x, int * _Nonnull fl);
#endif
