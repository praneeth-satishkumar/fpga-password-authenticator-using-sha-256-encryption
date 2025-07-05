`timescale 1ns / 1ps

module bram(
    input clk,
    input we,
    input [2:0] addr,
    input [255:0] din,
    input reset,
    output reg [255:0] dout
);

    // 8-word 256-bit BRAM
    reg [255:0] mem [0:7];

    integer i;

    always @(posedge clk) begin
        if (reset) begin
            for (i = 0; i < 8; i = i + 1) begin
                mem[i] <= 256'b0;
            end
            dout <= 256'b0;
        end else begin
            if (we) begin
                mem[addr] <= din;
            end
            dout <= mem[addr];
        end
    end

endmodule
