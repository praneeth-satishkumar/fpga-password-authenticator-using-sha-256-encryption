`timescale 1ns / 1ps

module top(
    input clk,
    input pb,
    input Rx,
    output Tx,
    output wire [1:0] JB
    );

    wire baud_tick;
    wire [7:0] rx_data;
    wire data_ready;
    wire [255:0] sha_hash;
    wire reset;
    wire [3:0] fsm_state;
    wire baud_reset;
    wire tx_start;
    wire [7:0] tx_data;
    wire tx_busy;
    wire start_sha;
    wire [511:0] block_in;
    wire [255:0] bram_hash;
    wire sha_ready;
    wire we;
    wire [2:0] addr;
    wire [255:0] din;
    wire [255:0] dout;
    wire fail;
    wire auth_success;
    wire locked;
    wire [1:0] attempts_left;
    wire sha_busy;

    reset_button r(clk, pb, reset);
    uart_rx ur(clk, reset, Rx, baud_tick, rx_data, data_ready, baud_reset_rx);
    baudrate_gen b(clk, reset, baud_reset_rx, baud_reset_tx, baud_tick);
    uart_tx ut(clk, reset, tx_start, tx_data, baud_tick, baud_reset_tx, Tx, tx_busy);
    sha256_core sha(clk, reset, start_sha, block_in, sha_hash, sha_ready, sha_busy);

    bram br(
        .clk(clk),
        .we(we),
        .addr(addr),
        .din(din),
        .reset(reset),
        .dout(dout)
    );

    lockout l(
        .clk(clk),
        .reset(reset),
        .fail(fail),
        .auth_success(auth_success),
        .locked(locked),
        .attempts_left(attempts_left)
    );

    fsm_controller fsm(
        .clk(clk),
        .reset(reset),
        .rx_valid(data_ready),
        .rx_data(rx_data),
        .sha_ready(sha_ready),
        .sha_busy(sha_busy),
        .sha_hash(sha_hash),
        .bram_hash(dout),
        .locked(locked),
        .tx_busy(tx_busy),
        .auth_success(auth_success),
        .tx_data(tx_data),
        .tx_start(tx_start),
        .we_bram(we),
        .bram_din(din),
        .block_in(block_in),
        .start_sha(start_sha),
        .led_green(JB[1]),
        .led_red(JB[0]),
        .fail(fail),
        .bram_addr(addr),
        .state(fsm_state)
    );

endmodule
