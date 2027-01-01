# Ninja-Kun for FES

**This is the [FES](https://github.com/fes-system/fes) version, for the DE25-Nano.** It builds the arcade games Ninja-Kun, Nova 2001 and Raiders5 as `mister.ninjakun`, from [MiSTer-devel/Arcade-NinjaKun_MiSTer](https://github.com/MiSTer-devel/Arcade-NinjaKun_MiSTer). The work is on the `fes` branch.

What FES changed:

- The sprite line buffers, palette and shared CPU RAM are rebuilt from block RAM that the DE25 has.
- The divided clocks have a fixed starting phase and are timed.
- The sound chip's envelope loads on the register write.
- [Simulations](fes/README.md#clock-checks) compare the new RAMs and clocks with the originals.
- High scores are not saved. The game ROMs are not in this repository: you supply your own MAME set.

Every change, with its reason, is in [fes/README.md](fes/README.md). Games tested on FES are listed at [fes-system.org](https://fes-system.org/cores/).

Upstream's README, with its credits and the MiSTer instructions, is [README.txt](README.txt).
