// SPDX-License-Identifier: GPL-3.0-only
// Synthetic CPU drivers exercise the real clocks, decoders, and high-score mux.
`timescale 1ns/1ps
module Z80IP(input reset_in,clk, output reg [15:0] adr=16'he000, input [7:0] data_in,
 output reg [7:0] data_out=0, output reg rd=0,wr=0,input intreq,output intack,input pause);
reg [15:0] count=0;
assign intack=0;
always @(posedge clk) begin
 if(reset_in) begin count<=0;adr<=16'he000;data_out<=0;rd<=0;wr<=0;end
 else if(!pause) begin count<=count+1; adr<={5'b11100,count[10:0]}; data_out<=count[7:0]^data_in;rd<=count[2];wr<=~count[2];end
end
endmodule
module NJC0ROM(input clk,input [15:0] adr,output [7:0] dout,input wrclk,input [16:0] wraddr,input [7:0] wrdata,input wren);assign dout=8'h00;endmodule
module NJC1ROM(input clk,input [15:0] adr,output [7:0] dout,input wrclk,input [16:0] wraddr,input [7:0] wrdata,input wren);assign dout=8'h00;endmodule
module main_phase_tb;
reg mclk=0; always #5 mclk=~mclk;
wire x4,vclk,vram,pclk,clk24,c12,c6,c3,pal;
NINJAKUN_CLKGEN gen(mclk,x4,vclk,vram,pclk,clk24,c12,c6,c3,pal);
reg reset=1; reg [1:0] hwtype=0; reg [15:0] hs_addr=0; reg [7:0] hs_in=0;reg hs_we=0,hs_access=0;
wire [15:0] ar,an;wire [7:0] dr,dn,hor,hon;wire rr,rn,wr,wn,sr,sn;
REFERENCE_MAIN reference(reset,clk24,c3,1'b0,8'hff,8'hff,8'hff,hwtype,sr,ar,dr,8'h55,rr,wr,mclk,17'b0,8'b0,1'b0,1'b0,hs_addr,hs_in,hor,hs_we,hs_access);
NINJAKUN_MAIN candidate(reset,clk24,c3,1'b0,8'hff,8'hff,8'hff,hwtype,sn,an,dn,8'h55,rn,wn,mclk,17'b0,8'b0,1'b0,1'b0,hs_addr,hs_in,hon,hs_we,hs_access,mclk);
integer tick=0;
always @(posedge clk24) begin
 tick<=tick+1;
 if(tick>16) reset<=0;
 if(tick%107==0) hwtype<=hwtype+1;
 hs_access<=tick[4] && tick[6];hs_we<=tick[3];hs_addr<={5'b11100,tick[10:0]};hs_in<=tick[7:0];
 if(tick>32 && {ar,dr,rr,wr,sr,hor,reference.CP0DT,reference.CP1DT} !== {an,dn,rn,wn,sn,hon,candidate.CP0DT,candidate.CP1DT})
  $fatal(1,"consumer mismatch tick=%0d ref=%h/%h/%h candidate=%h/%h/%h",tick,hor,reference.CP0DT,reference.CP1DT,hon,candidate.CP0DT,candidate.CP1DT);
end
initial begin repeat(400000) @(posedge mclk);$display("PASS %0d core cycles, phase clocks and high-score mux with synthetic CPU drivers",tick);$finish;end
endmodule
