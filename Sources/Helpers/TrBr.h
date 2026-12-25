#ifndef TRB_H
#define TRB_H
#include <stdint.h>
#define TR_NH 64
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
#endif
