`timescale 1ns / 1ps


module sync_2ff(
    input logic clk,
    input logic rst,
    input logic d,
    output logic q
);

    (* ASYNC_REG = "TRUE" *) logic s1, s2;
    
    always_ff @(posedge clk) begin
        if (rst) {s2, s1} <= {1'b1, 1'b1};
        else {s2, s1} <= {s1, d};
    end
    
    assign q = s2;

endmodule
