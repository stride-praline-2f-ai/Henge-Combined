build/compare27: ../overlay/compare27.c $(ENGINE) | build
	$(CC) $(CFLAGS) ../overlay/compare27.c $(ENGINE) -o $@
