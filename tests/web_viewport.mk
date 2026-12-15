$(B)/test_web_viewport: ../integration/tests/test_web_viewport.m tests/test_web_tile.m devices/pvg_metal.m devices/*.h $(ENGINE) $(filter-out $(B)/pvg_metal.o,$(DEV))
	$(CC) $(CFLAGS) $(DIMS) -Itests -fobjc-arc $< $(filter %.o,$^) $(METAL_LIBS) -o $@
