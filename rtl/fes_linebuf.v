// SPDX-License-Identifier: GPL-3.0-or-later
// FES: infer the sprite line buffer on the shared VCLKx4 clock.
module fes_linebuf (
    input wire clk,
    input wire render,
    input wire [9:0] dst,
    input wire [7:0] pixel,
    input wire clear,
    input wire [9:0] src,
    output reg [7:0] data
);
    reg [7:0] pixels [0:1023];

    // The renderer fills the next line while the scan port consumes this one.
    always @(posedge clk)
        if (render) pixels[dst] <= pixel;

    // Return the previous pixel even on the edge that erases it.
    always @(posedge clk) begin
        data <= pixels[src];
        if (clear) pixels[src] <= 8'd0;
    end
endmodule
