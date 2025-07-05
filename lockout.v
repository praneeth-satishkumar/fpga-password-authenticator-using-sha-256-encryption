`timescale 1ns / 1ps

module lockout(
    input clk,
    input reset,
    input fail,
    input auth_success,
    output reg locked,
    output reg [1:0] attempts_left
    );
    
    always@ (posedge clk) begin
    
        if(reset) begin
            attempts_left <= 3;
            locked <= 0;
        end else begin
            if (fail) begin
                attempts_left <= attempts_left - 1;
                if (attempts_left == 0) begin
                    locked <= 1;
                end
            end else if (auth_success)
                attempts_left <= 1;
        end
        
    end
    
endmodule
