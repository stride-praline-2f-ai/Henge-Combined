#undef pthread_create
#include <pthread.h>
#include <stdlib.h>
#include <stdio.h>
#include <stdatomic.h>
#include <string.h>
typedef struct { void *(*call)(void *); void *arg; const char *name; } Entry37;
static atomic_int created37, finished37;
static void finish37(void *ctx) {
    (void)ctx;
    atomic_fetch_add(&finished37,1);
}
static void *track37(void *ctx) {
    Entry37 e=*(Entry37 *)ctx;
    free(ctx);
    char name[60];
    snprintf(name,sizeof name,"VM37 %.48s",e.name);
    pthread_setname_np(name);
    void *r;
    pthread_cleanup_push(finish37,NULL);
    r=e.call(e.arg);
    pthread_cleanup_pop(1);
    return r;
}
int tracked_create37(pthread_t *thread, const pthread_attr_t *attr, void *(*fn)(void *), void *arg,const char *name) {
    Entry37 *ctx=malloc(sizeof *ctx);
    if (!ctx) abort();
    *ctx=(Entry37){fn,arg,name};
    atomic_fetch_add(&created37,1);
    int rc=pthread_create(thread,attr,track37,ctx);
    if (rc) { free(ctx); atomic_fetch_sub(&created37,1); }
    return rc;
}
static int active37(void) { return atomic_load(&created37)-atomic_load(&finished37); }
static void report37(void) {
    thread_act_array_t list;
    mach_msg_type_number_t n;
    if (task_threads(mach_task_self(), &list, &n)!=KERN_SUCCESS) abort();
    fprintf(stderr,"THREAD37 process=%u created=%d finished=%d remaining=%d",n,atomic_load(&created37),atomic_load(&finished37),active37());
    for (unsigned i=0;i<n;i++) {
        char name[80]={0};
        pthread_t t=pthread_from_mach_thread_np(list[i]);
        if (t && !pthread_getname_np(t,name,sizeof name)) fprintf(stderr," [%s]",name);
        mach_port_deallocate(mach_task_self(),list[i]);
    }
    vm_deallocate(mach_task_self(),(vm_address_t)list,n*sizeof *list);
    fprintf(stderr,"\n");
}
#define pthread_create(t,a,f,b) tracked_create37(t,a,f,b,#f)
