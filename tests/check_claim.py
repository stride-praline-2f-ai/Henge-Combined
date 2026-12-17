"""Augment the existing native VM lifecycle without replacing its assertions."""
from pathlib import Path
p = Path('tests/test_vm_lifecycle.c')
s = p.read_text()
def add(mark,code):
    global s
    assert s.count(mark)==1
    s=s.replace(mark,code+'\n'+mark)
add('int main(void) {','''
static _Atomic int wins, start_claim;
static void *try_claim(void *unused) {
    (void)unused;
    while (!atomic_load(&start_claim)) usleep(100);
    if (henge_vm_claim_app()) atomic_fetch_add(&wins, 1);
    return NULL;
}''')
add('            henge_vm_mouse_button(0, 1);','''
            check("cannot claim running Mac mapping", !henge_vm_claim_app());''')
add('    hv_jit_region_close(&jit);','''
    pthread_t group[16];
    for (int n=0;n<16;n++) if (pthread_create(&group[n], NULL, try_claim, NULL)) return 1;
    atomic_store(&start_claim, 1);
    for (int n=0;n<16;n++) if (pthread_join(group[n], NULL)) return 1;
    check("one JIT owner", wins == 1);
    check("VM fails after claim", henge_vm_boot(rom,disk,aux,1,0,64,4,error,sizeof error) != 0 &&
          strstr(error, "A Mac app ran"));
    if (!failures) puts("JIT ownership: live VM, 16 claimants and blocked reuse passed");''')
p.write_text(s)
