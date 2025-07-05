`timescale 1ns / 1ps

module reset_button(
    input clk,
    input b,
    output reg reset
    );
    
    reg Q1, Q2;
    
    always @(posedge clk) begin
        
        Q1 <= b;
        Q2 <= Q1;
        
        if (Q1 && ~Q2)
            reset = 1;
        else
            reset = 0;
        
    end
endmodule
