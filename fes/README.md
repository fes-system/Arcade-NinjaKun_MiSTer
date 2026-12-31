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
- CPU and pixel accesses share one 48 MHz palette RAM port. Enables
  select the original 24 MHz CPU and 6 MHz pixel rising edges. The pixel
  port runs on phase 3 and the CPU port on even phases of the divider.

- The video divider and CPU phase counter start at their FPGA zero state.
  `fes/port.sdc` constrains the resulting phase-specific divider and CPU clocks.
- The PSG envelope loads synchronously on the register write; reset remains
  asynchronous. This avoids treating the generated envelope reset as a clock.

## Clock checks

From the repository root, `tclsh fes/tests/check_sdc.tcl` checks the clock
edge mappings. With Icarus Verilog installed, compile `fes/tests/clock_phase_tb.v`
with `rtl/ninjakun_clkgen.v` and `rtl/ninjakun_shareio.v` (include `rtl/`)
and run the resulting simulation to check both CPU clock phases.

The shared CPU RAM reads on a falling 48 MHz edge before each 24 MHz
consumer edge and commits writes on the following falling edge. A pair of
writes to the same address was an unspecified race in the original model;
the new RAM selects port 1 in that case. `fes/tests/shared_ram_tb.v` compares
the old and new RAM at their consumer edges and after reads, including
cross-port collisions and simultaneous writes. `fes/tests/main_phase_tb.v`
compares the real phase clocks, address decoder, and high-score mux against
`fes/tests/reference_main.v` with synthetic CPU drivers. These simulations do
not replace timing analysis or physical testing. Run Verilator through the FES
build queue on a listed host.
