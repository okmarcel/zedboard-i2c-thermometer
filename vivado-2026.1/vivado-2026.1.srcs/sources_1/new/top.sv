`timescale 1ns / 1ps


module top (
    input  logic clk,
    input  logic rst,
    output logic led
);

    logic [26:0] counter = '0;

    always_ff @(posedge clk) begin
        if (rst)
            counter <= '0;
        else
            counter <= counter + 1'b1;
    end

    assign led = counter[26];

endmodule
