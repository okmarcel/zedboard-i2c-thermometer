`timescale 1ns / 1ps


module i2c_timing #(
    parameter int CLK_FREQ = 100_000_000,
    parameter int I2C_FREQ = 100_000
)(
    input logic clk,
    input logic rst,
    input logic enable,
    output logic tick
);

    localparam int TICKS = CLK_FREQ / (4 * I2C_FREQ);
    localparam int WIDTH = (TICKS > 1) ? $clog2(TICKS) : 1;
    
    logic [WIDTH-1:0] counter;
    
    always_ff @(posedge clk) begin
        tick <= 1'b0;
        
        if (rst || !enable) begin
            counter <= '0;
        end
        else if (counter == TICKS - 1) begin
            counter <= '0;
            tick <= 1'b1;
        end
        else begin
            counter <= counter + 1'b1;
        end
    end

endmodule
