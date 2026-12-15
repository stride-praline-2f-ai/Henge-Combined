$(B)/test_web_census: ../integration/tests/test_web_census.m tests/test_web_tile.m devices/pvg_metal.m devices/*.h $(ENGINE) $(filter-out $(B)/pvg_metal.o,$(DEV))
	$(CC) $(CFLAGS) $(CENSUS_FLAGS) -Itests -fobjc-arc $< $(filter %.o,$^) $(METAL_LIBS) -o $@
