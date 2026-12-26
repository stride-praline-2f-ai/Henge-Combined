#include "transform.h"
#include <cassert>
#include <cstdio>
static void closeTo(float v,double ref){ assert(std::fabs(v-ref)<0.000002); }
static double encode(double v) { return v <= 0.0031308 ? 12.92*v : 1.055*pow(v,1/2.4)-0.055; }
int main(){
    for(int i=0;i<=255;i++){
        float v=i/255.f;
        RGB p=linearP3(RGB(v,v,v),false,false);
        closeTo(encode(p.x),v);closeTo(encode(p.y),v);closeTo(encode(p.z),v);
        closeTo(decodeExtended(-v),-p.x);
    }
    RGB red=linearP3(RGB(1,0,0),false,false);
    closeTo(red.x,0.82246197); closeTo(red.y,0.0331942); closeTo(red.z,0.01708263);
    RGB wide=linearP3(RGB(1.09306636f,-0.22674197f,-0.15013458f),false,false);
    closeTo(wide.x,1);closeTo(wide.y,0);closeTo(wide.z,0);
    RGB gray=linearP3(RGB(128/255.f,0,0),true,false);
    closeTo(gray.x,0.2158605);closeTo(gray.y,0);closeTo(gray.z,0);
    RGB direct=linearP3(RGB(.5f,1.5f,-.1f),true,true);
    closeTo(direct.x,.5);closeTo(direct.y,1.5);closeTo(direct.z,-.1);
    printf("PASS 256 neutrals, signed transfer, sRGB red, extended red, P3 gray and linear bypass\n");
}
