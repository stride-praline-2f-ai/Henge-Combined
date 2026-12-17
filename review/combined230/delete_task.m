/* Insert before main in tests/test_web_tile.m, which redirects completion
   to the fixture and includes the real Metal worker. Leviidev/Henge #133.
   Use the unshifted DeleteTask wire convention in 41d980cb. */
static int check_delete_task(void) {
    HvReplay *r = [HvReplay new];
    r->worker = dispatch_queue_create("test.task.delete", DISPATCH_QUEUE_SERIAL);
    const uint32_t ids[] = {3, 6, 511, 512, 1025};
    int bad = 0;
    for (unsigned i = 0; i < sizeof ids / sizeof *ids; ++i) {
        uint32_t task = ids[i], neighbour = task >> 1;
        HvTaskObjectTable *victim = [r taskTable:task];
        HvTaskObjectTable *live = [r taskTable:neighbour];
        unsigned before = completed;
        uint32_t *cmd = calloc(4, sizeof *cmd);
        assert(cmd && victim && live && live != victim);
        cmd[0] = 0x20;
        cmd[1] = 16;
        cmd[2] = 34;
        cmd[3] = task;
        hv_pvg_metal_submit((__bridge HvPvgMetal *)r, NULL, 12, cmd, 16);
        dispatch_sync(r->worker, ^{});
        assert(completed == before + 1);
        BOOL removed = [r existingTaskTable:task] == nil;
        BOOL retained = [r existingTaskTable:neighbour] == live;
        printf("delete %u removed %d retained neighbour %d\n", task, (int)removed, (int)retained);
        bad += !removed || !retained;
        if (removed) assert([r taskTable:task] != victim);
    }
    return bad;
}
