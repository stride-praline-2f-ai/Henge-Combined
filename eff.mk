build/eff_jit: ../overlay/eff_jit.c tests/test_mem.c core/translate.c $(filter-out build/translate.o,$(ENGINE))
	printf '%s\n' '#include "translate.c"' 'unsigned measured_words(void) {return E.nhot + E.ncold;}' > build/measured.c
	$(CC) $(CFLAGS) $(EFF_FLAGS) -Itests ../overlay/eff_jit.c tests/mem_programs.S tests/harness.S build/measured.c $(filter-out build/translate.o,$(ENGINE)) -o $@
