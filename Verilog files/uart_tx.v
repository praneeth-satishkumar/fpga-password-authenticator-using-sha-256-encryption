`timescale 1ns / 1ps

module uart_tx(
    input clk,
    input reset,
    input tx_start,
    input [7:0] tx_data,
    input baud_tick,
    output reg baud_reset,
    output reg Tx,
    output reg tx_busy = 0
    );
    
    parameter IDLE = 3'b00, START = 3'b001, DATA = 3'b010, STOP = 3'b011, BAUD_RESET = 3'b100;
    reg [2:0] bit_count = 0;
    reg [3:0] state;
    
    always@ (posedge clk) begin
        
        if (reset) begin
            tx_busy <= 0;
            bit_count <= 0;
            Tx <= 1;
            state <= IDLE;
        end else begin
            case(state)
                IDLE: begin
                            tx_busy <= 0;
                            baud_reset <= 1;
                            bit_count <= 0;
                            Tx <= 1;
                            if (tx_start == 1) begin
                                tx_busy <= 1;
                                state <= BAUD_RESET;
                            end
                      end
                
                BAUD_RESET: begin
                                baud_reset <= 0;
                                state <= START;
                            end
                      
                START: begin
                            if (baud_tick) begin
                                bit_count <= 0;
                                Tx <= 0;
                                state <= DATA;
                            end
                       end
                     
                DATA: begin
                           if (baud_tick) begin
                                Tx <= tx_data[bit_count];
                                bit_count <= bit_count + 1;
                                if (bit_count == 7)
                                    state <= STOP;    
                           end
                         end
                         
                STOP: begin
                            if (baud_tick) begin
                                Tx <= 1;
                                state <= IDLE;
                            end
                       end
            endcase
        end
        
    end
    
endmodule
