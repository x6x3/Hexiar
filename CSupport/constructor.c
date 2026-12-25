extern void hxi(void);
__attribute__((constructor))
static void hxc(void) {
    hxi();
}
