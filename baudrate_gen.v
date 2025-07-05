`timescale 1ns / 1ps

module baudrate_gen(
    input clk,
    input reset,
    input baud_reset_rx,
    input baud_reset_tx,
    output reg tick
    );
    
    localparam integer BAUD_DIV = 10417;
    reg [13:0] counter = 0;
    
    always@ (posedge clk) begin
    
        if (reset) begin
            counter <= 0;
            tick <= 0;
        end else begin
            if (!baud_reset_rx | !baud_reset_tx) begin
                if (counter == BAUD_DIV - 1) begin
                    counter <= 0;
                    tick <= 1;
                end else begin
                    counter <= counter + 1;
                    tick <= 0;
                end
            end else
                counter <= 0;
        end
    
    end
    
endmodule
