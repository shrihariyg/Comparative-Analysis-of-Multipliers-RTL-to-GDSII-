`timescale 1ns/1ps

module tb_mul_array();

    reg [7:0] a, b;
    wire [15:0] p;

    mul_array uut(a, b, p);

    initial begin
        $dumpfile("wave.vcd");  // waveform dump file
        $dumpvars(0, tb_mul_array);

        a = 10; b = 20;
        #10;

        a = 15; b = 4;
        #10;

        $finish;
    end

endmodule
