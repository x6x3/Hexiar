#include <signal.h>
#include <setjmp.h>
#include <stdlib.h>
#include <string.h>
#include <pthread.h>
#include <stdint.h>
#include <stdatomic.h>

#define SG_D 8
#define SG_P 128
#define SG_S 262144

static _Thread_local sigjmp_buf sgJ[SG_D];
static _Thread_local volatile int sgN;
static _Thread_local void *sgA;
static struct sigaction sgO[3];
static pthread_mutex_t sgM = PTHREAD_MUTEX_INITIALIZER;
static int sgC;
static volatile uint64_t sgF;
static uint64_t sgZ[SG_P];
static uint8_t sgW[SG_P];
static volatile int sgY;

static void sgH(int s, siginfo_t *i, void *c) {
    if (sgN > 0) {
        atomic_fetch_add((_Atomic uint64_t *)&sgF, 1);
        siglongjmp(sgJ[sgN - 1], 1);
    }
    struct sigaction *o = s == SIGSEGV ? &sgO[0] : (s == SIGBUS ? &sgO[1] : &sgO[2]);
    if ((o->sa_flags & SA_SIGINFO) && o->sa_sigaction) {
        o->sa_sigaction(s, i, c);
        return;
    }
    if (o->sa_handler != SIG_DFL && o->sa_handler != SIG_IGN && o->sa_handler) {
        o->sa_handler(s);
        return;
    }
    signal(s, SIG_DFL);
}

static void sgOn(void) {
    pthread_mutex_lock(&sgM);
    if (sgC++ == 0) {
        struct sigaction a;
        memset(&a, 0, sizeof(a));
        a.sa_sigaction = sgH;
        a.sa_flags = SA_SIGINFO | SA_ONSTACK | SA_NODEFER;
        sigemptyset(&a.sa_mask);
        sigaction(SIGSEGV, &a, &sgO[0]);
        sigaction(SIGBUS, &a, &sgO[1]);
        sigaction(SIGILL, &a, &sgO[2]);
    }
    pthread_mutex_unlock(&sgM);
}

static void sgOff(void) {
    pthread_mutex_lock(&sgM);
    if (sgC > 0 && --sgC == 0) {
        sigaction(SIGSEGV, &sgO[0], NULL);
        sigaction(SIGBUS, &sgO[1], NULL);
        sigaction(SIGILL, &sgO[2], NULL);
    }
    pthread_mutex_unlock(&sgM);
}

static void sgAlt(void) {
    if (sgA) return;
    stack_t o;
    if (sigaltstack(NULL, &o) == 0 && !(o.ss_flags & SS_DISABLE)) { sgA = (void *)1; return; }
    void *p = malloc(SG_S);
    if (!p) return;
    stack_t s;
    s.ss_sp = p;
    s.ss_size = SG_S;
    s.ss_flags = 0;
    if (sigaltstack(&s, NULL) == 0) sgA = p; else free(p);
}

size_t sgd_rem(void) {
    pthread_t t = pthread_self();
    char *lo = (char *)pthread_get_stackaddr_np(t) - pthread_get_stacksize_np(t);
    char x;
    char *p = &x;
    return p > lo ? (size_t)(p - lo) : 0;
}

static int sgBad(const void *m) {
    if (!sgY) return 0;
    for (int i = 0; i < SG_P && sgZ[i]; i++) if (sgZ[i] == (uint64_t)(uintptr_t)m) return sgW[i] >= 4;
    return 0;
}

static void sgBan(const void *m) {
    pthread_mutex_lock(&sgM);
    for (int i = 0; i < SG_P; i++) {
        if (sgZ[i] == (uint64_t)(uintptr_t)m) { if (sgW[i] < 255) sgW[i]++; break; }
        if (!sgZ[i]) { sgZ[i] = (uint64_t)(uintptr_t)m; sgW[i] = 1; sgY = 1; break; }
    }
    pthread_mutex_unlock(&sgM);
}

void sgd_on(void) { sgAlt(); sgOn(); }
void sgd_off(void) { sgOff(); }
uint64_t sgd_flt(void) { return sgF; }

int sgd_blk(void (^b)(void)) {
    if (sgN >= SG_D || sgd_rem() < 196608) return 2;
    sgAlt();
    sgOn();
    int n = sgN;
    volatile int r = 0;
    if (sigsetjmp(sgJ[n], 1) == 0) {
        sgN = n + 1;
        b();
        sgN = n;
    } else {
        sgN = n;
        r = 1;
    }
    sgOff();
    return r;
}

void *sgd_inv(void *(*f)(const void *, void *, void **, void **), const void *m, void *o, void **a, void **x, int *fl) {
    *fl = 0;
    if (!f || !m) { *fl = 4; return NULL; }
    if (sgBad(m)) { *fl = 3; return NULL; }
    if (sgN >= SG_D || sgd_rem() < 262144) { *fl = 2; return NULL; }
    sgAlt();
    sgOn();
    int n = sgN;
    void *volatile r = NULL;
    if (sigsetjmp(sgJ[n], 1) == 0) {
        sgN = n + 1;
        r = f(m, o, a, x);
        sgN = n;
    } else {
        sgN = n;
        r = NULL;
        *fl = 1;
        sgBan(m);
    }
    sgOff();
    return r;
}
