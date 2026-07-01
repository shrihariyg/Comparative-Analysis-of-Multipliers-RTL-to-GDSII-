module mul_array(a, b, p);
    input [7:0] a, b;
    output [15:0] p;

    assign p = a * b;
endmodule
