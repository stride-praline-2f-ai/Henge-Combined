// SDR reference fragment math. Include after <metal_stdlib> and using namespace metal.
// Also compiles as C++ to test identical scalar paths without an Apple GPU.
// Input must have known primaries and transfer. Output goes to a linear P3 float layer.
#ifdef __METAL_VERSION__
typedef float3 RGB;
#else
#include <cmath>
using std::fabs;
using std::copysign;
using std::pow;
struct RGB { float x,y,z; RGB(float r,float g,float b):x(r),y(g),z(b) {} };
#endif

inline float decodeExtended(float c) {
    float a = fabs(c);
    return a <= 0.04045f ? c/12.92f : copysign(pow((a+0.055f)/1.055f, 2.4f),c);
}
inline RGB linearP3(RGB c, bool sourceP3, bool alreadyLinear) {
    RGB v = alreadyLinear ? c : RGB(decodeExtended(c.x),decodeExtended(c.y),decodeExtended(c.z));
    if (sourceP3) return v;
    // D65 sRGB -> XYZ -> Display P3, using the CSS Color 4 rational matrices.
    return RGB(0.822461969f*v.x + 0.177538031f*v.y,
               0.033194199f*v.x + 0.966805801f*v.y,
               0.017082631f*v.x + 0.072397441f*v.y + 0.910519929f*v.z);
}
