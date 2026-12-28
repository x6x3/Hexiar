#ifndef MSBH
#define MSBH
#include <stdint.h>
int mscn(const char *s, int ty, int nby);
int mref(const char *s, int nby);
int mscm(const char *s, uint32_t mk, int nby);
int mrfm(const char *s, uint32_t mk, int nby);
uint32_t mmsk(void);
typedef struct {
    uint64_t a;
    double o, n;
    uint32_t ty, ok, hit, mis;
} wev;
int mwbg(double base);
int mwtk(const double *ds, int nd, wev *ev, int max);
int mwls(wev *o, int max);
uint32_t mwct(void);
uint32_t mwh(void);
void mwfr(void);
uint64_t mcnt(void);
int mpag(uint64_t from, int n, uint64_t *adr, uint8_t *typ);
int mrd(uint64_t adr, void *out, int n);
int mwr(uint64_t adr, const void *src, int n);
int menc(int ty, const char *s, uint8_t *out, int max);
uint64_t mwal(const char *s);
int mbsy(void);
void mstp(void);
void mclr(void);
double mprg(uint32_t *ri, uint32_t *rn, uint64_t *fnd);
int mtrc(void);
int mlen(void);
int msty(void);
int msz(int ty);
const char *merr(void);
#endif
