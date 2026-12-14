#include "../ios/Henge/Remote/RemoteSound.h"
#include <assert.h>
#include <stdio.h>
HRAudioRing hr_ring;
int main(void) {
    uint8_t buffer[HR_PCM+5];
    int16_t s[2]={-922,32767};
    hr_sound_copy(s,sizeof s,2,5,48000);
    assert(hr_sound_read(buffer)==0);
    hr_sound_enable(1);
    for(int i=0;i<HR_SLOTS+3;i++) hr_sound_copy(s,sizeof s,2,5,48000);
    for(int i=0;i<HR_SLOTS;i++) {
        assert(hr_sound_read(buffer)==9 && buffer[0]==2 && buffer[1]==128 && buffer[2]==187);
        assert(!memcmp(buffer+5,s,4));
    }
    assert(!hr_sound_read(buffer));
    hr_sound_copy(s,sizeof s,2,5,48000);
    hr_sound_enable(0); hr_sound_enable(1);
    assert(!hr_sound_read(buffer));
    float samples[2]={-2,2};
    hr_sound_copy(samples,sizeof samples,2,19,44100);
    int16_t check[2]={-32768,32767};
    assert(hr_sound_read(buffer)==9 && !memcmp(buffer+5,check,4));
    hr_sound_copy(samples,sizeof samples,3,19,44100);
    assert(!hr_sound_read(buffer));
    puts("Remote sound: PCM conversion, ring limit and session isolation passed");
}
