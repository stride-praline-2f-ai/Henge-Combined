$(B)/test_web_sync: ../integration/tests/test_web_sync.m devices/pvg_metal.m devices/*.h $(ENGINE) $(filter-out $(B)/pvg_metal.o,$(DEV))
	$(CC) $(CFLAGS) $(SYNC_FLAGS) -fobjc-arc $< $(filter %.o,$^) $(METAL_LIBS) -o $@
