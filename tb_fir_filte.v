`timescale 1ns/1ps

module tb_fir_filter;

    reg clk;
    reg reset;
    reg signed [7:0] data_in;
    wire signed [7:0] data_out;

    fir_filter dut (.clk(clk),.reset(reset),.data_in(data_in),.data_out(data_out));

    initial begin
        clk = 0;
        forever #5 clk = ~clk;  // 10ns clock period
    end

    initial begin
        reset = 1;
        data_in = 0;
        #20;
        reset = 0;

        // Apply input sequence: impulse and step
        #10 data_in = 8'd100;  // impulse
        #10 data_in = 8'd0;
        #10 data_in = 8'd0;
        #10 data_in = 8'd0;
        #10 data_in = 8'd0;
        #10 data_in = 8'd50;
        #10 data_in = 8'd50;
        #10 data_in = 8'd50;
        #50;

        $finish;
    end

endmodule
