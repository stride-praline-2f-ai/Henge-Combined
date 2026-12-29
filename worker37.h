#ifndef __ASSEMBLER__
#include <pthread.h>
int tracked_create37(pthread_t *, const pthread_attr_t *, void *(*)(void *), void *, const char *);
#define pthread_create(t,a,f,b) tracked_create37(t,a,f,b,#f)
#endif
