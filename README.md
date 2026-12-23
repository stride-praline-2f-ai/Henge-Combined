# Direct FastMem for iDream

This branch contains an independent patch against JacobSalih/iDream at `ce54699322b49cb532c6ab3801e3179d02cc35b4`. GitHub Actions checks out that exact tree without applying any Henge-Combined changes. Apply with `git apply /path/to/direct.patch` in a clean checkout. Experimental. Off by default.

Set `HV_DIRECT=1` in Documents/henge-env.txt before starting the VM. To disable set it to 0 and restart. Use `HV_DIRECT_STATS=1` only for diagnostics.
