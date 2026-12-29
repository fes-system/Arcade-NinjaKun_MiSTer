# SPDX-License-Identifier: GPL-3.0-only
set base board
set clocks [dict create]
proc get_registers {p} {return $p}
proc get_pins {args} {return [lindex $args end]}
proc get_collection_size {x} {return 1}
proc create_generated_clock {args} {
  global clocks
  set name [lindex $args 1]
  set i [lsearch -exact $args -edges]
  dict set clocks $name [lindex $args [expr {$i+1}]]
}
source fes/port.sdc
foreach {name expected} {
  ninja_clk24 {1 3 5}
  ninja_clk6 {7 15 23}
  ninja_clk3 {15 31 47}
  ninja_cpu0 {2 6 18}
  ninja_cpu1 {10 14 26}
} {
  if {[dict get $clocks $name] ne $expected} {error "$name: unexpected edges"}
}
if {[dict size $clocks] != 5} {error "unexpected number of clocks"}
puts "PASS five generated-clock edge mappings match divider and CPU phase simulation"
