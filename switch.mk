build/bench_switch: ../overlay/switch.c tests/test_direct.c $(ENGINE)
	$(CC) $(CFLAGS) -Itests ../overlay/switch.c $(ENGINE) -o $@
