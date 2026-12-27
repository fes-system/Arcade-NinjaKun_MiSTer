# Ninja-Kun on the FES DE25

This experimental MiSTer port uses the FES DE25 shell.
The `master` branch mirrors [upstream](https://github.com/MiSTer-devel/Arcade-NinjaKun_MiSTer).
Port changes live on `fes`.

Launch with the game's MRA and your own matching MAME set.
High scores are not saved.

## Changes from upstream

- The top uses `sys/emu_ports.vh` from the shell, declares nets before
  use in Quartus Pro and accepts downloads without wait states.
- The project uses VHDL-2008 for component binding and port maps.
- The two sprite line buffer ports use one clock and opposite banks
  of an inferred 1024 × 8 RAM. A scan reads the old pixel before clear.
- The hardware IDs in `rtl/defs.v` are included in the licence scan.
  The MRA selects Ninja-Kun, Nova 2001 or Raiders5.
- The control multiplexer drives variables and the RAM, video and
  high-score nets are declared before use.
- Both writable palette RAM ports use the 48 MHz master clock. Enables
  select the original 24 MHz CPU and 6 MHz pixel rising edges. The pixel
  port runs on phase 3 and the CPU port on even phases of the divider.
