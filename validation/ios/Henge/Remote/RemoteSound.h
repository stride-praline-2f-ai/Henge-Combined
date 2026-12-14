#pragma once
#include <stdint.h>
#include <stdbool.h>
#include <stdatomic.h>
#include <string.h>
// A single CoreAudio producer and one host reader. No allocation, locking,
// networking or waiting on the realtime output thread. Drop on overflow.
#define HR_SLOTS 32
#define HR_PCM 8192
typedef struct { uint64_t epoch; unsigned length; uint8_t bytes[HR_PCM+5]; } HRAudioSlot;
typedef struct { _Atomic unsigned head, tail; _Atomic uint64_t epoch; HRAudioSlot entries[HR_SLOTS]; } HRAudioRing;
extern HRAudioRing hr_ring;
static inline void hr_sound_enable(bool on) {
    uint64_t epoch = atomic_load(&hr_ring.epoch);
    atomic_store(&hr_ring.epoch, ((epoch & ~1ull)+2) | (uint64_t)on);
}
static inline void hr_sound_copy(const void *buffer, unsigned size, unsigned channels, unsigned format, unsigned rate) {
    uint64_t epoch = atomic_load(&hr_ring.epoch);
    if (!(epoch & 1) || !buffer || !size || !channels || channels>2 || rate<8000 || rate>96000) return;
    if (format!=5 && format!=17 && format!=19) return;
    unsigned bytes = format==5 ? 2 : 4;
    if (size % (bytes*channels)) return;
    const uint8_t *src = buffer;
    while (size) {
        unsigned tail = atomic_load_explicit(&hr_ring.tail, memory_order_relaxed);
        if (tail-atomic_load_explicit(&hr_ring.head, memory_order_acquire) >= HR_SLOTS) return;
        HRAudioSlot *s = &hr_ring.entries[tail % HR_SLOTS];
        unsigned count = size/bytes;
        if (count > HR_PCM/2) count=HR_PCM/2;
        s->epoch=epoch; s->length=count*2+5;
        s->bytes[0]=channels;
        for (int i=0;i<4;i++) s->bytes[1+i]=(uint8_t)(rate>>(8*i));
        if (format==5) memcpy(s->bytes+5,src,count*2);
        else for (unsigned i=0;i<count;i++) {
            int16_t v;
            if (format==17) memcpy(&v,src+4*i+2,2);
            else {
                float f; memcpy(&f,src+4*i,4);
                v = f>=1 ? 32767 : f<=-1 ? -32768 : f==f ? (int16_t)(f*32767) : 0;
            }
            memcpy(s->bytes+5+2*i,&v,2);
        }
        atomic_store_explicit(&hr_ring.tail,tail+1,memory_order_release);
        src+=count*bytes; size-=count*bytes;
    }
}
static inline unsigned hr_sound_read(uint8_t *out) {
    unsigned head = atomic_load_explicit(&hr_ring.head,memory_order_relaxed);
    while (head!=atomic_load_explicit(&hr_ring.tail,memory_order_acquire)) {
        HRAudioSlot *s=&hr_ring.entries[head%HR_SLOTS];
        unsigned length = s->epoch==atomic_load(&hr_ring.epoch) ? s->length : 0;
        if (length) memcpy(out,s->bytes,length);
        atomic_store_explicit(&hr_ring.head,++head,memory_order_release);
        if (length) return length;
    }
    return 0;
}
