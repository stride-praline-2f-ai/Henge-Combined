$(B)/shadow_host: $(B)/shadow_host.m $(ENGINE) $(filter-out $(B)/pvg_metal.o,$(DEV))
	$(CC) $(CFLAGS) -fobjc-arc $^ $(METAL_LIBS) -o $@
$(B)/linear_host: ../integration/tests/linear_host.m $(ENGINE) $(filter-out $(B)/pvg_metal.o,$(DEV))
	$(CC) $(CFLAGS) -fobjc-arc $^ $(METAL_LIBS) -o $@
