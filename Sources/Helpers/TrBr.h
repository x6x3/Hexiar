#ifndef TRB_H
#define TRB_H
#include <stdint.h>
#include <stddef.h>
#define TR_NH 192
#define TR_NB 600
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
int trh_add(uint64_t tgt, int ty);
void trh_on(int s, int on);
void trh_flt(int s, int lf, uint32_t cap);
void trh_loc(const uint64_t *a, uint32_t n);
uint64_t trh_cnt(int s);
uint32_t trh_bk(int s, uint32_t *out, int max);
uint64_t trh_drp(void);
void trh_rst(void);
uint64_t trh_hd(void);
int trh_evs(uint64_t aft, trev *out, int max);
int trb_info(uint32_t idx, uint64_t *base, uint64_t *tlo, uint64_t *thi, uint64_t *end);
uint32_t trb_fns(uint32_t idx, uint64_t *out, uint32_t max);
void trs_fn(const uint64_t *a, uint32_t n, uint64_t lo, uint64_t hi);
int trs_go(uint32_t hz);
void trs_stop(void);
int trs_run(void);
void trs_lab(uint32_t l);
uint32_t trs_cur(void);
uint32_t trs_fq(trfq *out, uint32_t max);
void trs_tot(uint64_t *out8, uint64_t *all);
void trs_clr(void);
int trs_smp(uint64_t since, trsm *out, int max);
uint64_t trs_cnt(void);
uint64_t trm_first(int ty, int mode, double a, double b, uint64_t cap);
uint64_t trm_next(int mode, double a, double b);
uint64_t trm_cnt(void);
int trm_trunc(void);
int trm_item(uint64_t i, uint64_t *addr, double *old, double *cur);
int trm_rd(uint64_t addr, int ty, uint64_t *raw);
double trm_dec(int ty, uint64_t raw);
void trm_clr(void);
int trm_busy(void);
typedef struct {
    uint64_t a, vt;
    uint32_t sz, fl;
} trwn;
typedef struct {
    uint32_t raw, nch, up, dn, drp, sinc, ssum, sper, sgap, big, cdn, cdp, cdk, jup, cun, rlen, rdir, lt, lti, rt0, gk, chi, chm, cha;
    float mn, mx, sad, crate, jmv, run0, runl;
} trfd;
typedef struct {
    uint64_t addr;
    uint32_t obj, off;
    trfd d;
} trfs;
uint64_t trs_fnof(uint64_t pc);
int trh_safe(uint64_t tgt);
void trs_rate(uint32_t hz);
uint32_t trw_reg(const uint64_t *roots, uint32_t nr, uint32_t dp, uint64_t ilo, uint64_t ihi, trwn *out, uint32_t max);
uint32_t trw_heap(uint64_t ilo, uint64_t ihi, uint32_t mn, uint32_t mx, trwn *out, uint32_t max);
uint32_t trw_refs(const uint64_t *tg, uint32_t nt, trwn *out, uint32_t max);
uint32_t trw_kids(uint64_t base, trwn *out, uint32_t max);
int trw_rd(uint64_t a, void *o, uint32_t n);
uint32_t trf_add(const uint64_t *a, uint32_t n);
uint32_t trf_tick(void);
uint32_t trf_sum(trfs *out, uint32_t max, uint32_t minch);
int trf_slot(uint32_t obj, uint32_t off, trfd *out);
int trf_obj(uint32_t i, uint64_t *a, uint32_t *sz);
uint32_t trf_nobj(void);
void trf_stat(uint32_t *alive, uint64_t *ticks, uint64_t *chg);
void trf_clr(void);
int trk_ini(void);
void trk_on(int on);
void trk_clr(void);
int trk_cnt(void);
int trk_get(int i, int *fd, char *ip, uint32_t *port, uint64_t *v, uint32_t *ns);
int trk_smp(int i, uint32_t j, uint64_t *t, uint32_t *len, uint32_t *dir, uint8_t *out, uint32_t *n);
size_t sgd_rem(void);
void sgd_on(void);
void sgd_off(void);
uint64_t sgd_flt(void);
int sgd_blk(void (^ _Nonnull __attribute__((noescape)) b)(void));
void * _Nullable sgd_inv(void * _Nullable (* _Nonnull f)(const void * _Nullable, void * _Nullable, void * _Nullable * _Nullable, void * _Nullable * _Nullable), const void * _Nullable m, void * _Nullable o, void * _Nullable * _Nullable a, void * _Nullable * _Nullable x, int * _Nonnull fl);
#endif
