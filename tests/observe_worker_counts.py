from pathlib import Path
p=Path('tests/test_vm_lifecycle.c')
s=p.read_text()
needle='    for (unsigned i = 0; i < n; i++) mach_port_deallocate(mach_task_self(), list[i]);'
assert s.count(needle)==1
s=s.replace(needle,r'''    static int snapshots;
    if (snapshots < 4) {
        fprintf(stderr, "Snapshot %d threads=%u", snapshots++, n);
        for (unsigned i=0; i<n; ++i) {
            thread_extended_info_data_t info = {0};
            mach_msg_type_number_t count = THREAD_EXTENDED_INFO_COUNT;
            int result = thread_info(list[i], THREAD_EXTENDED_INFO, (thread_info_t)&info, &count);
            fprintf(stderr, " [%u %d:%.60s]", list[i], result == KERN_SUCCESS ? info.pth_run_state : -1, info.pth_name);
        }
        fprintf(stderr, "\n");
    }
''' +needle)
p.write_text(s)
