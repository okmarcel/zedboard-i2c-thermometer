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
        STOP,
        RELEASE_BUS
    } state_t;
    
    state_t state;
    logic [1:0] q;
    logic tick;
    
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
    
    i2c_timing #(.CLK_FREQ(CLK_FREQ), .I2C_FREQ(I2C_FREQ)) u_timing (
        .clk,
        .rst,
        .enable(state != IDLE),
        .tick
    );
    
    assign busy = (state != IDLE);
    
    // output - temp placeholders / idle values
    assign wdata_req = 1'b0;
    assign rdata = '0;
    assign rdata_valid = 1'b0;
    assign ack_error = 1'b0;
    
    always_ff @(posedge clk) begin
        done <= 1'b0;
        
        if (rst) begin
            state <= IDLE;
            q <= '0;
            scl_o <= 1'b1;
            sda_o <= 1'b1;
        end
        else case (state)
            
            IDLE: begin
                scl_o <= 1'b1;
                sda_o <= 1'b1;
                q <= '0;
                if (start) state <= START;
            end
            
            default: if (tick) begin
                q <= q + 1'b1;
                
                case (state)
                    START: begin
                        if (q == 2'd0) sda_o <= 1'b0;
                        if (q == 2'd3) begin
                            scl_o <= 1'b0;
                            state <= STOP; // temp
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
