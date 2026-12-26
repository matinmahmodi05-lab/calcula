module Counter (
    input clk,
    input reset,
    input load,
    input dec,
    output reg [5:0] count
);
    always @(posedge clk) begin
        if (reset)
            count <= 6'd0;
        else if (load)
            count <= 6'd31;
        else if (dec && count != 0)
            count <= count - 1'b1;
    end
endmodule
