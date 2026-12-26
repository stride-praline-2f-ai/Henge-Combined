#include <assert.h>
#include <stdio.h>
#include "sustained.h"
#define S (24000000ull)
int main(void) {
    HvQuiet q={0};
    uint64_t t=200*S, v=900;
    for(unsigned k=0;k<24;k++) {
        t+=S/2;
        assert(!hv_quiet_update(&q,t,0,0,++v,2,6,2,0,0));
        assert(!q.streak);
    }
    for(unsigned k=0;k<8;k++) {
        t+=S/2;
        assert(hv_quiet_update(&q,t,0,0,++v,6,6,2,0,0)==(k==7));
    }
    t+=S/2;assert(hv_quiet_update(&q,t,0,0,++v,4,6,2,0,1));
    t+=S/2;assert(!hv_quiet_update(&q,t,0,t-1,++v,6,6,2,0,1));
    t+=S/2;assert(!hv_quiet_update(&q,t,0,0,v+=10,6,6,2,0,1));
    t+=S/2;assert(!hv_quiet_update(&q,t,0,0,v,6,6,1,0,0) && !q.streak);
    for(unsigned k=0;k<8;k++) {
        t+=S/2;
        assert(hv_quiet_update(&q,t,0,0,++v,5,6,1,1,0)==(k==7));
    }
    t+=S/2;assert(!hv_quiet_update(&q,t,0,0,v,6,6,0,3,1));
    t+=S/2;assert(!hv_quiet_update(&q,t,t-S,0,v,6,6,2,3,1));
    t+=S/2;assert(!hv_quiet_update(&q,t,0,0,0,6,6,2,3,1));
    t+=2*S;assert(!hv_quiet_update(&q,t,0,0,v,6,6,2,3,1));
    HvWaitSite s={0};
    for(int i=0;i<10;i++) {t+=1200;assert(hv_repeated_wait(&s,t,64,9,2,1)==(i>=7));}
    assert(!hv_repeated_wait(&s,++t,64,9,2,0));
    assert(!hv_repeated_wait(&s,++t,64,10,2,0)&&s.streak==1);
    assert(!hv_repeated_wait(&s,++t,64,10,3,0)&&s.streak==1);
    assert(!hv_repeated_wait(&s,++t,65,10,3,0)&&s.streak==1);
    t+=6001; assert(!hv_repeated_wait(&s,t,65,10,3,0)&&s.streak==1);
    HvQuiet resumed = {0};
    uint64_t resume=700*S;
    uint64_t origin=hv_quiet_origin(resume, 490*S);
    assert(resume-origin==490*S && hv_quiet_origin(resume,0)==resume);
    resumed.last=resume; resumed.frames=700;
    for (unsigned i=1;i<=17;++i) {
        int pace=hv_quiet_update(&resumed,resume+i*S/2,origin,resume,700+i/2,6,6,2,0,0);
        assert(pace==(i==17));
    }
    puts("PASS warm resume, fresh load and input grace");
    puts("PASS wait-site expiry, changed locks, quiet load, input, motion, boot, CPU, stale, thermal and opt-out gates");
}
