$(B)/test_web_shared: ../integration/tests/test_web_shared.m devices/pvg_metal.m devices/*.h $(ENGINE) $(filter-out $(B)/pvg_metal.o,$(DEV))
	$(CC) $(CFLAGS) $(DEFS) -Idevices -fobjc-arc $< $(filter %.o,$^) $(METAL_LIBS) -o $@
