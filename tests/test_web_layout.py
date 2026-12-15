"""Exercise the exact paired view and row-copy checks without an Apple SDK.

Run on a trusted reconstructed checkout. The mock IOSurface deliberately has
different pitches and a different alpha offset than its guest counterpart.
"""
import os
from pathlib import Path
import subprocess
import sys
import tempfile

source = (Path(sys.argv[1]) / 'devices/pvg_metal.m').read_text()

def function(name):
    i = source.index('static BOOL ' + name + '(')
    return source[i:source.index('\n}', i)+2].replace('t.', 't->')

header = r"""
#include <assert.h>
#include <stdio.h>
#include "pvg_surface.h"
typedef int BOOL;
typedef unsigned NSUInteger;
typedef unsigned MTLPixelFormat;
#define NO 0
#define YES 1
#define MIN(x,y) ((x)<(y)?(x):(y))
#define MTLTextureType2D 2
typedef struct {
    unsigned textureType, mipmapLevelCount, arrayLength, sampleCount, depth, width, height;
} MTLTextureDescriptor;
typedef struct {
    uint8_t *p;
    unsigned width;
    uint64_t capacity, pitch[2], off[2], bpe[2];
} *IOSurfaceRef;
#define IOSurfaceGetBaseAddress(s) ((s)->p)
#define IOSurfaceGetBaseAddressOfPlane(s,i) ((s)->p+(s)->off[i])
#define IOSurfaceGetAllocSize(s) ((s)->capacity)
#define IOSurfaceGetHeightOfPlane(s,i) 352u
#define IOSurfaceGetWidthOfPlane(s,i) ((s)->width)
#define IOSurfaceGetBytesPerRowOfPlane(s,i) ((s)->pitch[i])
#define IOSurfaceGetBytesPerElementOfPlane(s,i) ((s)->bpe[i])
typedef struct {
    unsigned fourcc, plane_count;
    uint64_t first, alloc, plane_from[2], plane_w[2], plane_h[2], plane_row[2];
    uint8_t *mapped;
    IOSurfaceRef iosurface;
    struct { BOOL has_alpha; } *planes;
} HvObject;
"""
checks = r"""
static void check(unsigned width, unsigned color_row, unsigned alpha_row,
                  unsigned alpha_off, unsigned host_color, unsigned host_alpha,
                  unsigned host_off) {
    enum { size = 2 * 1024 * 1024, height = 352 };
    static uint8_t gpu[size], guest[size];
    IOSurfaceRef host = calloc(1, sizeof *host);
    assert(host);
    host->p = gpu;
    host->width = width;
    host->capacity = size;
    host->pitch[0] = host_color; host->pitch[1] = host_alpha;
    host->off[0] = 128; host->off[1] = host_off;
    host->bpe[0] = 4; host->bpe[1] = 1;
    HvObject s = {.fourcc='b3a8', .plane_count=2, .first=64, .alloc=size-64,
        .plane_from={0,alpha_off}, .plane_w={width,width}, .plane_h={height,height},
        .plane_row={color_row,alpha_row}, .mapped=guest, .iosurface=host};
    s.planes = calloc(1,sizeof *s.planes);
    assert(s.planes);
    MTLTextureDescriptor d = {2,1,1,1,1,width,height};
    assert(paired_xr(550) && paired_xr(551) && !paired_xr(552) && !paired_xr(94));
    assert(valid_xr_view(&s,&d,0) && !valid_xr_view(&s,&d,1));
    d.height++; assert(!valid_xr_view(&s,&d,0)); d.height--;
    d.sampleCount++; assert(!valid_xr_view(&s,&d,0)); d.sampleCount--;
    host->bpe[1] = 2; assert(!valid_xr_view(&s,&d,0)); host->bpe[1] = 1;
    s.plane_from[1] = 1; assert(!valid_xr_view(&s,&d,0)); s.plane_from[1] = alpha_off;
    s.plane_row[0] = UINT64_MAX; assert(!valid_xr_view(&s,&d,0)); s.plane_row[0] = color_row;
    host->width--; assert(!valid_xr_view(&s,&d,0)); host->width++;
    s.plane_row[1] = width-1;
    assert(!valid_xr_view(&s,&d,0) && !copy_surface_plane(&s,1,NO));
    s.plane_row[1] = alpha_row;
    assert(valid_xr_view(&s,&d,0));
    s.plane_w[0] = UINT64_MAX; assert(!valid_xr_view(&s,&d,0)); s.plane_w[0] = width;
    host->capacity = host->off[1] + height * host->pitch[1] - 1;
    assert(!copy_surface_plane(&s,1,YES) && !copy_surface_plane(&s,1,NO));
    host->capacity = size;
    memset(guest,0x69,size);
    memset(gpu,0xff,size);
    memset(gpu,0x42,host->off[1]);
    assert(copy_surface_plane(&s,0,YES) && copy_surface_plane(&s,1,YES));
    for (unsigned k=0; k<size; ++k) {
        unsigned want = 0x69;
        for (unsigned i=0; i<2; ++i) {
            uint64_t x=k-s.first-s.plane_from[i];
            if (x/s.plane_row[i] < height && x%s.plane_row[i] < width*host->bpe[i]) want=i?255:0x42;
        }
        assert(guest[k] == want);
    }
    memset(gpu,0x51,size);
    assert(copy_surface_plane(&s,0,NO) && copy_surface_plane(&s,1,NO));
    for (unsigned k=0; k<size; ++k) {
        unsigned want=0x51;
        for (unsigned i=0; i<2; ++i) {
            uint64_t x=k-host->off[i];
            if (x/host->pitch[i] < height && x%host->pitch[i] < width*host->bpe[i]) want=i?255:0x42;
        }
        assert(gpu[k] == want);
    }
    assert(s.planes->has_alpha);
    // Padding stays nonzero. A transparent texture must still report empty.
    for (unsigned y=0; y<height; y++)
        memset(guest + s.first + s.plane_from[1] + y*s.plane_row[1],0,width);
    assert(copy_surface_plane(&s,1,NO) && !s.planes->has_alpha);
    gpu[host->off[1] + (height-1)*host->pitch[1] + width-1] = 1;
    assert(copy_surface_plane(&s,1,YES) && s.planes->has_alpha);
    free(s.planes);
    free(host);
    printf("PASS %ux%u paired XR layout, invalid views, bidirectional pitch and padding\n",width,height);
}

int main(void) {
    // Guest pitches from the two captured geometries. Offsets are synthetic.
    check(352, 1536, 512, 557056, 1664, 384, 655360);
    check(704, 2816, 768, 999424, 3072, 704, 1114112);
}
"""
with tempfile.TemporaryDirectory() as tmp:
    c = Path(tmp) / 'web.c'
    c.write_text(header + '\n'.join(function(name) for name in ('paired_xr', 'valid_xr_view', 'copy_surface_plane')) + checks)
    binary = Path(tmp) / 'test'
    subprocess.run([os.environ.get('CC', 'cc'), '-std=c11', '-Wall', '-Wextra', '-Werror',
                    '-Wno-multichar', '-I', str(Path(sys.argv[1]) / 'devices'),
                    '-fsanitize=address,undefined', '-fno-sanitize-recover=all',
                    str(c), '-o', str(binary)], check=True)
    subprocess.run([str(binary)], check=True)
