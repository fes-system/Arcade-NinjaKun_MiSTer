// SPDX-License-Identifier: GPL-3.0-only
// SPDX-License-Identifier: GPL-3.0-only
`timescale 1ns/1ps
module shared_ram_tb;
reg mclk=0; always #5 mclk=~mclk;
reg divider=0; always @(posedge mclk) divider<=~divider;
reg [10:0] a0=0,a1=0; reg we0=0,we1=0; reg [7:0] wd0=0,wd1=0;
wire [7:0] o0,o1,n0,n1;
DPRAM800 reference(divider,a0,we0,wd0,o0,divider,a1,we1,wd1,o1);
DPRAM800_PHASED candidate(mclk,divider,a0,we0,wd0,n0,a1,we1,wd1,n1);
integer i,reads=0,cross0=0,cross1=0, dual=0;
reg checking = 0;
reg [7:0] sampled_old0, sampled_old1, sampled_new0, sampled_new1;
always @(posedge divider) begin
 sampled_old0 <= o0; sampled_old1 <= o1;
 sampled_new0 <= n0; sampled_new1 <= n1;
 #1;
 if(checking && (sampled_old0 !== sampled_new0 || sampled_old1 !== sampled_new1))
  $fatal(1, "same-edge consumer mismatch old=%h/%h new=%h/%h", sampled_old0, sampled_old1, sampled_new0, sampled_new1);
end reg [31:0] seed=32'h27102026;
initial begin
 // Initialize the common image through both independently addressed ports.
 for(i=0;i<2048;i=i+2) begin
  @(negedge divider); #1;
  a0=i; a1=i+1; we0=1;we1=1;wd0=i;wd1=i+1;
  @(posedge mclk); #1;
 end
 checking=1;
 for(i=0;i<20000;i=i+1) begin
  @(negedge divider); #1;
  a0=$random(seed);a1=$random(seed);we0=$random(seed);we1=$random(seed);wd0=$random(seed);wd1=$random(seed);
  if(i%4==0) a1=a0;
  if(a0==a1 && we0 && we1) dual=dual+1;
  if(a0==a1 && we0 && !we1) cross0=cross0+1;
  if(a0==a1 && !we0 && we1) cross1=cross1+1;
  @(posedge mclk); #1;
  if(o0!==n0 || o1!==n1) begin $display("FAIL i=%0d old=%h/%h new=%h/%h we=%b%b",i,o0,o1,n0,n1,we0,we1);$fatal;end
  reads=reads+1;
 end
 $display("PASS %0d comparisons cross-writes %0d/%0d dual-writes %0d",reads,cross0,cross1,dual); $finish;
end
endmodule
