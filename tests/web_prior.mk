$(B)/test_web_prior: ../integration/tests/test_web_prior.m devices/pvg_metal.m devices/*.h $(ENGINE) $(filter-out $(B)/pvg_metal.o,$(DEV))
	$(CC) $(CFLAGS) -Idevices -fobjc-arc $< $(filter %.o,$^) $(METAL_LIBS) -o $@
