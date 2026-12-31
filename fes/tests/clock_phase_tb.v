// SPDX-License-Identifier: GPL-3.0-only
// FES: check the phase assumptions behind fes/port.sdc.
`timescale 1ns/1ps
module clock_phase_tb;
    reg mclk = 0;
    always #5 mclk = ~mclk;
    wire [8:0] clocks;
    wire [15:0] addr;
    wire [7:0] data, in0, in1;
    wire rd, wr, select_cpu, cpu0, cpu1;
    integer tick = 0, rise0 = 0, fall0 = 0, rise1 = 0, fall1 = 0;
    NINJAKUN_CLKGEN gen(mclk, clocks[0], clocks[1], clocks[2], clocks[3], clocks[4], clocks[5], clocks[6], clocks[7], clocks[8]);
    NINJAKUN_CPUMUX mux(clocks[4], addr, data, 8'h55, rd, wr, select_cpu,
                        cpu0, 16'h0000, 8'h00, in0, 1'b0, 1'b0,
                        cpu1, 16'hffff, 8'hff, in1, 1'b0, 1'b0);
    always @(posedge cpu0) if (tick > 0) begin
        if (tick < 2 || (tick - 2) % 16 != 0) $fatal(1, "CPU0 rise tick %0d", tick);
        rise0 = rise0 + 1;
    end
    always @(negedge cpu0) if (tick > 0) begin
        if (tick < 6 || (tick - 6) % 16 != 0) $fatal(1, "CPU0 fall tick %0d", tick);
        fall0 = fall0 + 1;
    end
    always @(posedge cpu1) if (tick > 0) begin
        if (tick < 10 || (tick - 10) % 16 != 0) $fatal(1, "CPU1 rise tick %0d", tick);
        rise1 = rise1 + 1;
    end
    always @(negedge cpu1) if (tick > 0) begin
        if (tick < 14 || (tick - 14) % 16 != 0) $fatal(1, "CPU1 fall tick %0d", tick);
        fall1 = fall1 + 1;
    end
    initial begin
        for (integer k = 1; k <= 100000; k = k + 1) begin
            @(posedge mclk); tick = k;
            @(negedge mclk);
        end
        if (rise0 != 6250 || fall0 != 6250 || rise1 != 6250 || fall1 != 6250)
            $fatal(1, "missing CPU clock edges");
        $display("PASS: 100000 master edges; both CPU clock phases match");
        $finish;
    end
endmodule
