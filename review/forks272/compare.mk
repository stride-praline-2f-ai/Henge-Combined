STUDY := ../integration/review/forks272
$(B)/compare_cpu: $(STUDY)/cpu.c tests/bench_programs.S tests/harness.S $(ENGINE) $(wildcard core/proc_scan.c)
	$(CC) $(CFLAGS) -Itests $^ -o $@
$(B)/compare_ram: $(STUDY)/ram.c $(ENGINE) $(wildcard core/proc_scan.c)
	$(CC) $(CFLAGS) $^ -o $@
