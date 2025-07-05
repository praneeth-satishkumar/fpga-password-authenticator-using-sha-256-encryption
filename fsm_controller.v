`timescale 1ns / 1ps

module fsm_controller(
    input clk, reset, rx_valid,
    input [7:0] rx_data,
    input sha_ready,
    input sha_busy,
    input [255:0] sha_hash, bram_hash,
    input locked,
    input tx_busy,
    output reg auth_success,
    output reg [7:0] tx_data,
    output reg tx_start, we_bram,
    output reg [255:0] bram_din,
    output reg [511:0] block_in,
    output reg start_sha = 0, led_green, led_red,
    output reg fail,
    output reg [2:0] bram_addr,
    output reg [3:0] state
    );

    parameter IDLE = 4'b0000, SETUP = 4'b0001, SET_CONFIRM = 4'b1010,
              INPUT = 4'b0010, HASHING = 4'b0011, COMPARE = 4'b0100,
              SUCCESS = 4'b0101, FAILURE = 4'b0110, LOCKED = 4'b0111,
              UART_FEEDBACK = 4'b1000;

    reg [511:0] input_buffer;
    reg [6:0] byte_count;
    reg [7:0] message [0:7];
    reg [3:0] msg_index;
    reg locked_notified;
    reg setup_done;
    integer i;
    reg one;

    always@ (posedge clk) begin

        if (reset) begin
            byte_count <= 0;
            locked_notified <= 0;
            input_buffer <= 0;
            start_sha <= 0;
            led_green <= 0;
            input_buffer <= 0;
            led_red <= 1;
            for (i = 0; i < 8; i = i + 1)
                message[i] <= 8'h00;
            state <= IDLE;
            setup_done <= 0;
        end else begin
            case(state)
                IDLE: begin
                    byte_count <= 0;
                    locked_notified <= 0;
                    start_sha <= 0;
                    tx_start <= 0;
                    state <= setup_done ? INPUT : SETUP;
                end

                SETUP: begin
                    if (rx_valid) begin
                        input_buffer <= {input_buffer[503:0], rx_data};
                        byte_count <= byte_count + 1;
                        if (byte_count == 7'd63) begin
                            block_in <= input_buffer;
                            start_sha <= 1;
                            state <= HASHING;
                        end
                    end
                end

                HASHING: begin
                    if (sha_busy == 1) begin
                        start_sha <= 0;
                    end else if (sha_ready) begin
                        bram_addr <= 3'b000;
                        we_bram <= 1;
                        bram_din <= sha_hash;
                        setup_done <= 1;
                        state <= IDLE;
                    end
                end

                INPUT: begin
                    we_bram <= 0;
                    if (rx_valid) begin
                        input_buffer <= {input_buffer[503:0], rx_data};
                        byte_count <= byte_count + 1;
                        if (byte_count == 7'd63) begin
                            block_in <= input_buffer;
                            start_sha <= 1;
                            state <= COMPARE;
                        end
                    end
                end

                COMPARE: begin
                    if (sha_busy == 1) begin
                        start_sha <= 0;
                        one <= 1;
                    end else if (sha_ready && one) begin
                        if (sha_hash == bram_hash) begin
                            start_sha <= 0;
                            one <= 0;
                            state <= SUCCESS;
                        end else begin
                            start_sha <= 0;
                            one <= 0;
                            fail <= 1;
                            state <= FAILURE;
                        end
                    end
                    
                end

                SUCCESS: begin
                    auth_success <= 1;
                    led_green <= 1;
                    led_red <= 0;
                    msg_index <= 0;
                    state <= UART_FEEDBACK;
                    message[0]  <= "A";
                    message[1]  <= "u";
                    message[2]  <= "t";
                    message[3]  <= "h";
                    message[4]  <= " ";
                    message[5]  <= "O";
                    message[6]  <= "K";
                    message[7]  <= 8'h00;
                end

                FAILURE: begin
                    led_red <= 1;
                    fail <= 1;
                    // If we're not locked yet, normal Wrong handling
                    if (locked == 0) begin
                        msg_index <= 0;
                        message[0]  <= "W";
                        message[1]  <= "r";
                        message[2]  <= "o";
                        message[3]  <= "n";
                        message[4]  <= "g";
                        message[5]  <= 8'h00;
                        state <= UART_FEEDBACK;
                    end
                    // If we're locked, we must wait for "Wrong" to fully send
                    else if (locked == 1) begin
                        if (!tx_busy) begin
                            // now safe to overwrite message[]
                            msg_index <= 0;
                            message[0] <= "L";
                            message[1] <= "o";
                            message[2] <= "c";
                            message[3] <= "k";
                            message[4] <= "e";
                            message[5] <= "d";
                            message[6] <= 8'h00;
                            if (!locked_notified) begin
                                tx_data <= message[msg_index];
                                tx_start <= 1;
                                locked_notified <= 1;
                                state <= UART_FEEDBACK;
                            end else begin
                                tx_start <= 0;
                            end
                        end
                    end
                end

                UART_FEEDBACK: begin
                    auth_success <= 0;
                    fail <= 0;
                    if (!tx_busy && !tx_start && message[msg_index] != 8'h00) begin
                        tx_data  <= message[msg_index];
                        tx_start <= 1;
                        msg_index <= msg_index + 1;
                    end else begin
                        tx_start <= 0;
                        if (message[msg_index] == 8'h00 && !tx_busy) begin
                            msg_index <= 0;
                            state <= IDLE;
                        end
                    end
                end

                default: begin
                    we_bram <= 0;
                end
            endcase
        end

    end

endmodule