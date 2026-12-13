/* Linux fixture for test_usb_touchscreen.c. Only the device is under test.
   The hardware suite on macOS links Henge's machine, interrupt and PCI code. */
#include "machine.h"
#include "pcie.h"
#include <string.h>

static unsigned char *memory;
static uint64_t base, size;

int hv_machine_init(HvMachine *m, size_t jit_bytes) { return 0; }
void hv_machine_wake(HvMachine *m) {}
void hv_machine_free(HvMachine *m) { memory = NULL; }

int hv_machine_add_ram(HvMachine *m, uint64_t start, uint64_t length, void *host, int readonly) {
    if (memory || readonly || !host || length > UINT64_MAX - start) return -1;
    base = start;
    size = length;
    memory = host;
    return 0;
}

void *hv_phys_ptr(HvMachine *m, uint64_t addr, uint64_t n) {
    if (!memory || addr < base || n > size || addr - base > size - n) return NULL;
    return memory + (addr - base);
}

int hv_phys_read(HvMachine *m, uint64_t addr, void *data, unsigned n) {
    void *p = hv_phys_ptr(m, addr, n);
    if (!p) return -1;
    memcpy(data, p, n);
    return 0;
}

int hv_phys_write(HvMachine *m, uint64_t addr, const void *data, unsigned n) {
    void *p = hv_phys_ptr(m, addr, n);
    if (!p) return -1;
    memcpy(p, data, n);
    return 0;
}

void hv_pci_init(HvPciDev *d, uint16_t vendor, uint16_t device, uint32_t class_rev,
                 uint16_t sub_vendor, uint16_t sub_id) {}
void hv_pci_add_bar(HvPciDev *d, int bar, uint64_t length, int is64) {}
int hv_pcie_attach(HvPcie *bus, HvPciDev *d) { return 0; }
void hv_pci_set_intx(HvPciDev *d, int level) {}
