$(B)/test_web_handoff: ../integration/tests/test_web_handoff.m tests/test_web_tile.m devices/pvg_metal.m devices/*.h $(ENGINE) $(filter-out $(B)/pvg_metal.o,$(DEV))
	$(CC) $(CFLAGS) -Itests -fobjc-arc $< $(filter %.o,$^) $(METAL_LIBS) -o $@
