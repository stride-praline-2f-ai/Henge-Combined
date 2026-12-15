$(B)/test_web_desktop: ../integration/tests/test_web_desktop.m tests/test_web_tile.m devices/pvg_metal.m devices/*.h $(ENGINE) $(filter-out $(B)/pvg_metal.o,$(DEV))
	$(CC) $(CFLAGS) $(DIMS) -Idevices -fobjc-arc $< $(filter %.o,$^) $(METAL_LIBS) -o $@
