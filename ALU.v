module ALU #(parameter WIDTH = 64) (
    input  [WIDTH-1:0] A,
    input  [WIDTH-1:0] B,
    input              SUB,
    output [WIDTH-1:0] ALU_out
);
    assign ALU_out = SUB ? (A - B) : (A + B);
endmodule
