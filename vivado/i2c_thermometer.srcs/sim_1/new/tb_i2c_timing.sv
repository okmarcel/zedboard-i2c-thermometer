`timescale 1ns / 1ps


module tb_i2c_timing;

    logic clk = 0;
    logic rst = 1;
    logic enable = 0;
    logic tick;
    
    i2c_timing dut (
        .clk,
        .rst,
        .enable,
        .tick
    );
    
    always #5 clk = ~clk;
    
    initial begin
        #100;
        rst = 0;
        enable = 1;
        
        #15000;
        enable = 0;
        
        #5000;
        enable = 1;
        
        #15000;
        $finish;
    end
    
endmodule
