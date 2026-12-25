#ifndef MSB_H
#define MSB_H
#include <stdint.h>
int mse_scn(const char *s, int ty, int nby);
int mse_ref(const char *s, int nby);
uint64_t mse_cnt(void);
int mse_pag(uint64_t from, int n, uint64_t *adr, uint8_t *typ);
int mse_rd(uint64_t adr, void *out, int n);
int mse_wr(uint64_t adr, const void *src, int n);
int mse_enc(int ty, const char *s, uint8_t *out, int max);
uint64_t mse_wal(const char *s);
int mse_bsy(void);
void mse_stp(void);
void mse_clr(void);
double mse_prg(uint32_t *ri, uint32_t *rn, uint64_t *found);
int mse_trc(void);
int mse_len(void);
int mse_sty(void);
int mse_sz(int ty);
const char *mse_err(void);
#endif
