$(B)/test_web_overlap: ../integration/tests/test_web_overlap.m tests/test_web_tile.m devices/pvg_metal.m devices/*.h $(ENGINE) $(filter-out $(B)/pvg_metal.o,$(DEV))
	$(CC) $(CFLAGS) -Itests -fobjc-arc $< $(filter %.o,$^) $(METAL_LIBS) -o $@
