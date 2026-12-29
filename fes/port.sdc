# FES: The divider and CPU phase registers start at zero. Preserve the
# relative phases and both edges of the original generated clocks.
foreach {index name first half} {
    0 ninja_clk24 1 2
    2 ninja_clk6  7 8
    3 ninja_clk3 15 16
} {
    set divider_reg [get_registers "${base}|emu|GameCore|clkgen|CLKDIV\[$index\]"]
    set divider_source [get_pins -compatibility_mode -nocase "${base}|emu|GameCore|clkgen|CLKDIV\[$index\]|clk"]
    if {[get_collection_size $divider_reg] != 1 || [get_collection_size $divider_source] != 1} {
        error "Ninja-Kun divider $index register or source clock changed"
    }
    create_generated_clock -name $name -source $divider_source -edges [list $first [expr {$first + $half}] [expr {$first + 2 * $half}]] $divider_reg
}
# PHASE advances on falling edges of CLKDIV[0]. CP0 rises on phase 0 and
# falls on phase 2; CP1 rises on phase 4 and falls on phase 6. Each repeats
# every eight 24 MHz periods. Edge numbers refer to the 24 MHz source clock.
foreach {signal name edges} {
    CP0CL ninja_cpu0 {2 6 18}
    CP1CL ninja_cpu1 {10 14 26}
} {
    set clock_reg [get_registers "${base}|emu|GameCore|main|ioshare|${signal}"]
    set clock_source [get_pins -compatibility_mode -nocase "${base}|emu|GameCore|main|ioshare|${signal}|clk"]
    if {[get_collection_size $clock_reg] != 1 || [get_collection_size $clock_source] != 1} {
        error "Ninja-Kun $signal register or source clock changed"
    }
    create_generated_clock -name $name -source $clock_source -edges $edges $clock_reg
}
