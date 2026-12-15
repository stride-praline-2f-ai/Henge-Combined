$(B)/test_web_twotask: ../integration/tests/test_web_twotask.m tests/test_web_tile.m devices/pvg_metal.m devices/*.h $(ENGINE) $(filter-out $(B)/pvg_metal.o,$(DEV))
	$(CC) $(CFLAGS) -Idevices -fobjc-arc $< $(filter %.o,$^) $(METAL_LIBS) -o $@

$(B)/test_web_wide: ../integration/tests/test_web_twotask.m tests/test_web_tile.m devices/pvg_metal.m devices/*.h $(ENGINE) $(filter-out $(B)/pvg_metal.o,$(DEV))
	$(CC) $(CFLAGS) -DWIDE_TILE -Idevices -fobjc-arc $< $(filter %.o,$^) $(METAL_LIBS) -o $@
