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
