$(B)/bench_ram_dispatch: ../integration/tests/bench_ram_dispatch.c $(ENGINE)
	$(CC) $(CFLAGS) $^ -o $@
