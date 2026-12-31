// Copyright (c) 2011 MiSTer-X

module VDPRAM400x2
(
	input			CL0,
	input   [10:0]	AD0,
	input			WR0,
	input	 [7:0]	WD0,
	output   [7:0]	RD0,

	input			CL1,
	input	 [9:0]	AD1,
	output  [15:0]	RD1
);

reg A10;
always @( posedge CL0 ) A10 <= AD0[10];

wire [7:0] RD00, RD01;
DPRAM400 LS( CL0, AD0[9:0], WR0 & (~AD0[10]), WD0, RD00, CL1, AD1, 1'b0, 8'h0, RD1[ 7:0] );
DPRAM400 HS( CL0, AD0[9:0], WR0 & ( AD0[10]), WD0, RD01, CL1, AD1, 1'b0, 8'h0, RD1[15:8] );

assign RD0 = A10 ? RD01 : RD00;

endmodule


module DPRAM800
(
	input				CL0,
	input     [10:0]	AD0,
	input				WE0,
	input      [7:0]	WD0,
	output reg [7:0]	RD0,
	
	input				CL1,
	input	  [10:0]	AD1,
	input				WE1,
	input      [7:0]	WD1,
	output reg [7:0]	RD1
);

reg [7:0] core[0:2047];

always @( posedge CL0 ) begin
	if (WE0) begin 
		core[AD0] <= WD0;
	end else 
		RD0 <= core[AD0];

end

always @( posedge CL1 ) begin
	if (WE1) begin 
		core[AD1] <= WD1;
	end else 	
		RD1 <= core[AD1];

end

endmodule


// FES: the shared RAM has two ports clocked by the same 24 MHz divider.
// Pre-read on the intervening falling MCLK edge, capture at the next SHCLK
// edge, then commit both writes on the following falling MCLK edge. The RAM
// only reads in the low phase and writes in the high phase; no read overlaps
// any write. no_rw_check is safe only while this phase invariant holds.
// The two-process reference has an unspecified simultaneous same-address
// write race. Port 1 wins that case, as in the reference simulation.
module DPRAM800_PHASED(
    input MCLK, input SHCLK,
    input [10:0] AD0, input WE0, input [7:0] WD0, output reg [7:0] RD0,
    input [10:0] AD1, input WE1, input [7:0] WD1, output reg [7:0] RD1
);
(* ramstyle = "M20K, no_rw_check" *) reg [7:0] core [0:2047];
reg [10:0] addr0_hold, addr1_hold;
reg we0_hold, we1_hold;
reg [7:0] data0_hold, data1_hold, read0, read1;
wire [10:0] addr0 = SHCLK ? addr0_hold : AD0;
wire [10:0] addr1 = SHCLK ? addr1_hold : AD1;
always @(posedge SHCLK) begin
    addr0_hold <= AD0; addr1_hold <= AD1;
    we0_hold <= WE0; we1_hold <= WE1;
    data0_hold <= WD0; data1_hold <= WD1;
    if (!WE0) RD0 <= read0;
    if (!WE1) RD1 <= read1;
end
always @(negedge MCLK) begin
    if (SHCLK && we0_hold && !(we1_hold && addr0_hold == addr1_hold))
        core[addr0] <= data0_hold;
    if (!SHCLK) read0 <= core[addr0];
end
always @(negedge MCLK) begin
    if (SHCLK && we1_hold) core[addr1] <= data1_hold;
    if (!SHCLK) read1 <= core[addr1];
end
endmodule

module DPRAM400
(
	input				CL0,
	input	   [9:0]	AD0,
	input				WE0,
	input      [7:0]	WD0,
	output reg [7:0]	RD0,
	
	input				CL1,
	input	   [9:0]	AD1,
	input				WE1,
	input      [7:0]	WD1,
	output reg [7:0]	RD1
);

reg [7:0] core[0:1023];

always @( posedge CL0 ) begin
	if (WE0) begin 
		core[AD0] <= WD0;
	end else 
		RD0 <= core[AD0];
end

always @( posedge CL1 ) begin
	if (WE1) begin 
		core[AD1] <= WD1;
	end else 
		RD1 <= core[AD1];
end

endmodule


// FES: the CPU and pixel enables are mutually exclusive. Share a single
// synchronous RAM port instead of inferring two independently writable ports.
module DPRAM200
(
	input				CLK, CE0,
	input	   [8:0]	AD0,
	input				WE0,
	input      [7:0]	WD0,
	output wire [7:0]	RD0,
	
	input				CE1,
	input	   [8:0]	AD1,
	input				WE1,
	input      [7:0]	WD1,
	output wire [7:0]	RD1
);

reg [7:0] core[0:511];
wire [8:0] addr = CE1 ? AD1 : AD0;
wire write = (CE0 && WE0) || (CE1 && WE1);
reg [7:0] data;
always @(posedge CLK) begin
    if (write) core[addr] <= CE1 ? WD1 : WD0;
    else data <= core[addr];
end

// Forward the synchronous result on its original cycle. Save it before the
// next access so writes, idle cycles and the other reader leave it intact.
reg read0, read1;
reg [7:0] held0, held1;
always @(posedge CLK) begin
    read0 <= CE0 && !WE0;
    read1 <= CE1 && !WE1;
    if (read0) held0 <= data;
    if (read1) held1 <= data;
end
assign RD0 = read0 ? data : held0;
assign RD1 = read1 ? data : held1;

endmodule
