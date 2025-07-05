`timescale 1ns / 1ps

module sha256_core(
    input clk,
    input reset,
    input start,
    input [511:0] block_in,
    output reg [255:0] hash_out,
    output reg ready,
    output reg busy
    );
    
    reg  [31:0] W[63:0];
    reg  [31:0] K[63:0];
    initial begin
        K[0]  = 32'h428a2f98; K[1]  = 32'h71374491; K[2]  = 32'hb5c0fbcf; K[3]  = 32'he9b5dba5;
        K[4]  = 32'h3956c25b; K[5]  = 32'h59f111f1; K[6]  = 32'h923f82a4; K[7]  = 32'hab1c5ed5;
        K[8]  = 32'hd807aa98; K[9]  = 32'h12835b01; K[10] = 32'h243185be; K[11] = 32'h550c7dc3;
        K[12] = 32'h72be5d74; K[13] = 32'h80deb1fe; K[14] = 32'h9bdc06a7; K[15] = 32'hc19bf174;
        K[16] = 32'he49b69c1; K[17] = 32'hefbe4786; K[18] = 32'h0fc19dc6; K[19] = 32'h240ca1cc;
        K[20] = 32'h2de92c6f; K[21] = 32'h4a7484aa; K[22] = 32'h5cb0a9dc; K[23] = 32'h76f988da;
        K[24] = 32'h983e5152; K[25] = 32'ha831c66d; K[26] = 32'hb00327c8; K[27] = 32'hbf597fc7;
        K[28] = 32'hc6e00bf3; K[29] = 32'hd5a79147; K[30] = 32'h06ca6351; K[31] = 32'h14292967;
        K[32] = 32'h27b70a85; K[33] = 32'h2e1b2138; K[34] = 32'h4d2c6dfc; K[35] = 32'h53380d13;
        K[36] = 32'h650a7354; K[37] = 32'h766a0abb; K[38] = 32'h81c2c92e; K[39] = 32'h92722c85;
        K[40] = 32'ha2bfe8a1; K[41] = 32'ha81a664b; K[42] = 32'hc24b8b70; K[43] = 32'hc76c51a3;
        K[44] = 32'hd192e819; K[45] = 32'hd6990624; K[46] = 32'hf40e3585; K[47] = 32'h106aa070;
        K[48] = 32'h19a4c116; K[49] = 32'h1e376c08; K[50] = 32'h2748774c; K[51] = 32'h34b0bcb5;
        K[52] = 32'h391c0cb3; K[53] = 32'h4ed8aa4a; K[54] = 32'h5b9cca4f; K[55] = 32'h682e6ff3;
        K[56] = 32'h748f82ee; K[57] = 32'h78a5636f; K[58] = 32'h84c87814; K[59] = 32'h8cc70208;
        K[60] = 32'h90befffa; K[61] = 32'ha4506ceb; K[62] = 32'hbef9a3f7; K[63] = 32'hc67178f2;
    end
    reg [31:0] a, b, c, d, e, f, g, h;
    reg [31:0] H[0:7];
    initial begin
        H[0] = 32'h6a09e667;
        H[1] = 32'hbb67ae85;
        H[2] = 32'h3c6ef372;
        H[3] = 32'ha54ff53a;
        H[4] = 32'h510e527f;
        H[5] = 32'h9b05688c;
        H[6] = 32'h1f83d9ab;
        H[7] = 32'h5be0cd19;
    end
    reg [6:0] round;
    reg [6:0] state = 7'b0000001;
    reg [6:0] t;
    reg [31:0] T1 = 32'b0;
    reg [31:0] T2 = 32'b0;
    parameter IDLE = 7'b0000001, LOAD = 7'b0000010, SCHEDULE = 7'b0000100, ROUND = 7'b0001000, FINALIZE = 7'b0010000, DONE = 7'b0100000, READY = 7'b1000000;
    
    function [31:0] sigma1_sc;
        input [31:0] x;
        begin
            sigma1_sc = ((x >> 17) | (x << 15)) ^
                        ((x >> 19) | (x << 13)) ^
                        (x >> 10);
        end
    endfunction
    
    function [31:0] sigma0_sc;
        input [31:0] x;
        begin
            sigma0_sc = (x >> 7) | (x << (32 - 7));  // ROTR7
            sigma0_sc = sigma0_sc ^ ((x >> 18) | (x << (32 - 18))); // ROTR18
            sigma0_sc = sigma0_sc ^ (x >> 10);            // SHR3
        end
    endfunction
    
    function [31:0] Ch;
        input [31:0] x;
        input [31:0] y;
        input [31:0] z;
        begin
            Ch = (x & y) ^ (~x & z);
        end
    endfunction
    
    function [31:0] Maj;
        input [31:0] x;
        input [31:0] y;
        input [31:0] z;
        begin
            Maj = ((x & y) ^ (x & z)) ^ (y & z);
        end
    endfunction
    
    function [31:0] sigma0_r;
        input [31:0] x;
        begin
            sigma0_r = (x >> 2) | (x << (32 - 2));  // ROTR2
            sigma0_r = sigma0_r ^ ((x >> 13) | (x << (32 - 13))); // ROTR13
            sigma0_r = sigma0_r ^ ((x >> 22) | (x << (32 - 22))); // ROTR22
        end
    endfunction
    
    function [31:0] sigma1_r;
        input [31:0] x;
        begin
            sigma1_r = (x >> 6) | (x << (32 - 6));  // ROTR6
            sigma1_r = sigma1_r ^ ((x >> 11) | (x << (32 - 11))); // ROTR11
            sigma1_r = sigma1_r ^ ((x >> 25) | (x << (32 - 25))); // ROTR25
        end
    endfunction
   
    always@ (posedge clk) begin
    
        if (reset) begin
            round <= 0;
            t <= 0;
            ready <= 0;
            busy <= 0;
            state <= IDLE;
        end else begin
            case(state)
                IDLE: begin
                        busy <= 0;
                        round <= 0;
                        t <= 0;
                        T1 = 32'b0;
                        T2 = 32'b0;
                        H[0] = 32'h6a09e667;
                        H[1] = 32'hbb67ae85;
                        H[2] = 32'h3c6ef372;
                        H[3] = 32'ha54ff53a;
                        H[4] = 32'h510e527f;
                        H[5] = 32'h9b05688c;
                        H[6] = 32'h1f83d9ab;
                        H[7] = 32'h5be0cd19;
                        K[0]  = 32'h428a2f98; K[1]  = 32'h71374491; K[2]  = 32'hb5c0fbcf; K[3]  = 32'he9b5dba5;
                        K[4]  = 32'h3956c25b; K[5]  = 32'h59f111f1; K[6]  = 32'h923f82a4; K[7]  = 32'hab1c5ed5;
                        K[8]  = 32'hd807aa98; K[9]  = 32'h12835b01; K[10] = 32'h243185be; K[11] = 32'h550c7dc3;
                        K[12] = 32'h72be5d74; K[13] = 32'h80deb1fe; K[14] = 32'h9bdc06a7; K[15] = 32'hc19bf174;
                        K[16] = 32'he49b69c1; K[17] = 32'hefbe4786; K[18] = 32'h0fc19dc6; K[19] = 32'h240ca1cc;
                        K[20] = 32'h2de92c6f; K[21] = 32'h4a7484aa; K[22] = 32'h5cb0a9dc; K[23] = 32'h76f988da;
                        K[24] = 32'h983e5152; K[25] = 32'ha831c66d; K[26] = 32'hb00327c8; K[27] = 32'hbf597fc7;
                        K[28] = 32'hc6e00bf3; K[29] = 32'hd5a79147; K[30] = 32'h06ca6351; K[31] = 32'h14292967;
                        K[32] = 32'h27b70a85; K[33] = 32'h2e1b2138; K[34] = 32'h4d2c6dfc; K[35] = 32'h53380d13;
                        K[36] = 32'h650a7354; K[37] = 32'h766a0abb; K[38] = 32'h81c2c92e; K[39] = 32'h92722c85;
                        K[40] = 32'ha2bfe8a1; K[41] = 32'ha81a664b; K[42] = 32'hc24b8b70; K[43] = 32'hc76c51a3;
                        K[44] = 32'hd192e819; K[45] = 32'hd6990624; K[46] = 32'hf40e3585; K[47] = 32'h106aa070;
                        K[48] = 32'h19a4c116; K[49] = 32'h1e376c08; K[50] = 32'h2748774c; K[51] = 32'h34b0bcb5;
                        K[52] = 32'h391c0cb3; K[53] = 32'h4ed8aa4a; K[54] = 32'h5b9cca4f; K[55] = 32'h682e6ff3;
                        K[56] = 32'h748f82ee; K[57] = 32'h78a5636f; K[58] = 32'h84c87814; K[59] = 32'h8cc70208;
                        K[60] = 32'h90befffa; K[61] = 32'ha4506ceb; K[62] = 32'hbef9a3f7; K[63] = 32'hc67178f2;
                        if (start == 1) begin
                            ready <= 0;
                            busy <= 1;
                            state <= LOAD;
                        end
                      end
                LOAD: begin
                        if (t < 16) begin
                            W[t] <= block_in[511 - t*32 -: 32];
                            t <= t + 1;
                        end else begin
                            // After loading all 16 words, initialize t for the schedule phase starting from 16
                            t <= 16;
                            // Initialize H registers for SHA calculation when moving from LOAD to SCHEDULE
                            a <= H[0];
                            b <= H[1];
                            c <= H[2];
                            d <= H[3];
                            e <= H[4];
                            f <= H[5];
                            g <= H[6];
                            h <= H[7];
                            state <= SCHEDULE;
                        end
                      end
                SCHEDULE: begin
                            if (t < 64) begin // The loop goes from t=16 up to t=63, total 48 iterations
                                // Use non-blocking assignment for W to aid BRAM inference
                                W[t] <= sigma1_sc(W[t-2]) + W[t-7] + sigma0_sc(W[t-15]) + W[t-16];
                                t <= t + 1;
                            end else begin
                                // After scheduling all 64 words, reset t and proceed to ROUNDs
                                t <= 0; // Reset t, it will be used as 'round' counter now
                                state <= ROUND;
                            end
                          end
                ROUND: begin
                            if (round < 64) begin
                                T1 <= h + sigma1_r(e) + Ch(e, f, g) + K[round] + W[round];
                                T2 <= sigma0_r(a) + Maj(a, b, c);
                                h <= g;
                                g <= f;
                                f <= e;
                                e <= d + T1;
                                d <= c;
                                c <= b;
                                b <= a;
                                a <= T1 + T2;
                                round <= round + 1;
                            end
                            if (round == 64)
                                state <= FINALIZE;
                       end
                FINALIZE: begin
                            H[0] <= H[0] + a;
                            H[1] <= H[1] + b;
                            H[2] <= H[2] + c;
                            H[3] <= H[3] + d;
                            H[4] <= H[4] + e;
                            H[5] <= H[5] + f;
                            H[6] <= H[6] + g;
                            H[7] <= H[7] + h;
                            state <= DONE;
                          end
                DONE: begin
                        hash_out <= {H[0], H[1], H[2], H[3], H[4], H[5], H[6], H[7]};
                        ready <= 1;
                        state <= IDLE;
                      end
            endcase
        end        
    
    end
    
endmodule
