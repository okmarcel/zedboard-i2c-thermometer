`timescale 1ns / 1ps


module i2c_master #(
    parameter int CLK_FREQ = 100_000_000,
    parameter int I2C_FREQ = 100_000
)(
    input logic clk,
    input logic rst,
    // command interface
    input logic start,
    input logic rw,
    input logic [6:0] dev_addr,
    input logic [7:0] reg_addr,
    input logic [3:0] nbytes,
    input logic [7:0] wdata,
    output logic wdata_req,
    output logic [7:0] rdata,
    output logic rdata_valid,
    output logic busy,
    output logic done,
    output logic ack_error,
    // I2C lines
    input logic scl_i,
    input logic sda_i,
    output logic scl_o,
    output logic sda_o
);

    typedef enum logic [3:0] {
        IDLE,
        START,
        RESTART,
        SLAVE_ADDR,
        SUB_ADDR,
        READ,
        WRITE,
        GRAB_DATA,
        ACK_NACK_RX,
        ACK_NACK_TX,
        STOP,
        RELEASE_BUS
    } state_t;
    
    state_t state, last_tx;
    logic [1:0] q;
    logic [2:0] bit_cnt;
    logic [7:0] tx_sr, rx_sr;
    logic [3:0] bytes_left;
    logic rw_r, rd_phase, ack_bit;
    logic [6:0] dev_r;
    logic [7:0] reg_r;
    
    // synchronize I2C lines
    logic scl_s, sda_s;
    sync_2ff u_sync_scl (
        .clk,
        .rst,
        .d(scl_i),
        .q(scl_s)
    );
    sync_2ff u_sync_sda (
        .clk,
        .rst,
        .d(sda_i),
        .q(sda_s)
    );
    
    logic tick, stretch;
    assign stretch = scl_o && !scl_s;
    i2c_timing #(.CLK_FREQ(CLK_FREQ), .I2C_FREQ(I2C_FREQ)) u_timing (
        .clk,
        .rst,
        .enable((state != IDLE) && !stretch),
        .tick
    );
    
    assign busy = (state != IDLE);
    
    always_ff @(posedge clk) begin
        if (rst) begin
            state <= IDLE;
            last_tx <= IDLE;
            scl_o <= 1'b1;
            sda_o <= 1'b1;
            q <= '0;
            bit_cnt <= '0;
            tx_sr <= '0;
            rx_sr <= '0;
            bytes_left <= '0;
            rw_r <= 1'b0;
            rd_phase <= 1'b0;
            ack_bit <= 1'b1;
            dev_r <= '0;
            reg_r <= '0;
            rdata <= '0;
            rdata_valid <= 1'b0;
            wdata_req <= 1'b0;
            done <= 1'b0;
            ack_error <= 1'b0;
        end else begin
            rdata_valid <= 1'b0;
            wdata_req <= 1'b0;
            done <= 1'b0;
        end
        
        else case (state)
            
            IDLE: begin
                scl_o <= 1'b1;
                sda_o <= 1'b1;
                q <= '0;
                if (start) begin
                    rw_r <= rw;
                    dev_r <= dev_addr;
                    reg_r <= reg_addr;
                    bytes_left <= nbytes;
                    rd_phase <= 1'b0;
                    ack_error <= 1'b0;
                    state <= START;
                end
            end
            
            GRAB_DATA: begin
                rdata <= rx_sr;
                rdata_valid <= 1'b1;
                bytes_left <= bytes_left - 1'b1;
                state <= ACK_NACK_TX;
            end
            
            default: if (tick) begin
                q <= q + 1'b1;
                
                case (state)
                    START: begin
                        if (q == 2'd0) sda_o <= 1'b0;
                        if (q == 2'd3) begin
                            scl_o <= 1'b0;
                            tx_sr <= {dev_r, rd_phase};
                            bit_cnt <= '0;
                            state <= SLAVE_ADDR;
                        end
                    end
                    
                    RESTART: begin
                        if (q == 2'd0) sda_o <= tx_sr[7];
                        if (q == 2'd1) scl_o <= 1'b1;
                        if (q == 2'd3) begin
                            rd_phase <= 1'b1;
                            state <= START;
                        end
                    end
                    
                    SLAVE_ADDR, SUB_ADDR, WRITE: begin
                        if (q == 2'd0) sda_o <= tx_sr[7];
                        if (q == 2'd1) scl_o <= 1'b1;
                        if (q == 2'd3) begin
                            scl_o <= {tx_sr[6:0], 1'b0};
                            bit_cnt <= bit_cnt + 1'b1;
                            if (bit_cnt == 3'd7) begin
                                last_tx <= state;
                                state <= ACK_NACK_RX;
                            end
                        end
                    end
                    
                    READ: begin
                        state <= GRAB_DATA;
                    end
                    
                    ACK_NACK_RX: begin
                        if (q == 2'd0) sda_o <= 1'b1;
                        if (q == 2'd1) scl_o <= 1'b1;
                        if (q == 2'd2) ack_bit <= sda_s;
                        if (q == 2'd3) begin
                            scl_o <= 1'b0;
                            bit_cnt <= '0;
                            if (ack_bit) begin
                                ack_error <= 1'b1;
                                state <= STOP;
                            end else begin
                                case (last_tx)
                                    SLAVE_ADDR: begin
                                        if (rd_phase) state <= READ;
                                        else begin
                                            tx_sr <= reg_r;
                                            state <= SUB_ADDR;
                                        end
                                    end
                                    
                                    SUB_ADDR: begin
                                        if (rw_r) state <= RESTART;
                                        else begin
                                            tx_sr <= wdata;
                                            wdata_req <= 1'b1;
                                            state <= WRITE;
                                        end
                                    end
                                    
                                    default: begin
                                        bytes_left <= bytes_left - 1'b1;
                                        if (bytes_left == 4'd1) state <= STOP;
                                        else begin
                                            tx_sr <= wdata;
                                            wdata_req <= 1'b1;
                                            state <= WRITE;
                                        end
                                    end
                                endcase
                            end
                        end
                    end
                    
                    READ: begin
                        if (q == 2'd0) sda_o <= 1'b1;
                        if (q == 2'd1) scl_o <= 1'b1;
                        if (q == 2'd2) rx_sr <= {rx_sr[6:0], sda_s};
                        if (q == 2'd3) begin
                            scl_o <= 1'b0;
                            bit_cnt <= bit_cnt + 1'b1;
                            if (bit_cnt == 3'd7) state <= GRAB_DATA;
                        end
                    end
                    
                    ACK_NACK_TX: begin
                        if (q == 2'd0) sda_o <= 1'b1;
                        if (q == 2'd1) scl_o <= 1'b1;
                        if (q == 2'd3) begin
                            scl_o <= 1'b0;
                            bit_cnt <= '0;
                            state <= (bytes_left == 4'd0) ? STOP : READ;
                        end
                    end
                    
                    STOP: begin
                        if (q == 2'd0) sda_o <= 1'b0;
                        if (q == 2'd1) scl_o <= 1'b1;
                        if (q == 2'd3) begin
                            sda_o <= 1'b1;
                            state <= RELEASE_BUS;
                        end
                    end
                    
                    RELEASE_BUS: begin
                        if (q == 2'd3) begin
                            done <= 1'b1;
                            state <= IDLE;
                        end
                    end
                    
                    default: state <= IDLE;
                endcase
            end
        endcase
    end

endmodule
