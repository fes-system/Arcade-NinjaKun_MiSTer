// Copyright (c) 2011 MiSTer-X

module NINJAKUN_CLKGEN
(
	input		MCLK,		// 48MHz

	output	VCLKx4,
	output	VCLK,

	output	VRAMCL,
	output	PCLK,

	output	CLK24M,
	output 	CLK12M,
	output	CLK6M,
	output	CLK3M,
	output  PAL_CE
);

// FES: fix the FPGA startup phase so generated clocks have known edges.
reg [3:0] CLKDIV = 4'd0;
always @( posedge MCLK ) CLKDIV <= CLKDIV+1;

// FES: use the pre-increment phase for the palette's VCLK rising edge.
// CLK24M rises on even phases, so these accesses never coincide.
assign PAL_CE = CLKDIV[2:0] == 3'd3;

assign VCLKx4 = CLKDIV[0];	// 24MHz
assign VCLK   = CLKDIV[2];	//  6MHz

assign CLK24M = CLKDIV[0];
assign CLK12M = CLKDIV[1];
assign CLK6M  = CLKDIV[2];
assign CLK3M  = CLKDIV[3];

assign VRAMCL = ~VCLKx4;
assign PCLK   = ~VCLK;

endmodule


