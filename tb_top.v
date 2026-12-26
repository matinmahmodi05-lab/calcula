`timescale 1ns/1ps

/*
  Option A test vectors:
  1) 0 * 0: verifies the trivial zero result.
  2) 1 * FFFFFFFF: verifies use of all 32 multiplier bits.
  3) FFFFFFFF * FFFFFFFF: verifies the maximum product and carry into the high half.
  4) 1 * 0: verifies ADD is skipped while all 32 shift iterations still execute.
  5) 80000000 * 2: verifies the high-bit/shift boundary case.
*/
module tb_top;
    reg clk;
    reg reset;
    reg start;
    reg [31:0] operand_a;
    reg [31:0] operand_b;

    wire done;
    wire busy;
    wire [31:0] result_high;
    wire [31:0] result_low;
    wire [63:0] product_reg;
    wire [2:0] state;
    wire [5:0] counter;
    wire [63:0] ALU_out;

    mult_top dut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .operand_a(operand_a),
        .operand_b(operand_b),
        .done(done),
        .busy(busy),
        .result_high(result_high),
        .result_low(result_low),
        .product_reg(product_reg),
        .state(state),
        .counter(counter),
        .ALU_out(ALU_out)
    );

    always #10 clk = ~clk;

    task run_test;
        input [31:0] a;
        input [31:0] b;
        input [31:0] expected_high;
        input [31:0] expected_low;
        begin
            @(negedge clk);
            operand_a = a;
            operand_b = b;
            start = 1'b1;

            @(negedge clk);
            start = 1'b0;

            wait (done == 1'b1);
            #1;

            if (result_high === expected_high && result_low === expected_low)
                $display("PASS: A=%08h B=%08h Product=%016h", a, b, product_reg);
            else
                $display("FAIL: A=%08h B=%08h Expected=%08h%08h Got=%016h",
                         a, b, expected_high, expected_low, product_reg);

            @(posedge clk);
        end
    endtask

    initial begin
        clk = 1'b0;
        reset = 1'b1;
        start = 1'b0;
        operand_a = 32'd0;
        operand_b = 32'd0;

        $dumpfile("tb_top.vcd");
        $dumpvars(0, tb_top);

        #35;
        reset = 1'b0;

        run_test(32'h00000000, 32'h00000000,
                 32'h00000000, 32'h00000000);
        run_test(32'h00000001, 32'hFFFFFFFF,
                 32'h00000000, 32'hFFFFFFFF);
        run_test(32'hFFFFFFFF, 32'hFFFFFFFF,
                 32'hFFFFFFFE, 32'h00000001);
        run_test(32'h00000001, 32'h00000000,
                 32'h00000000, 32'h00000000);
        run_test(32'h80000000, 32'h00000002,
                 32'h00000001, 32'h00000000);

        $display("All tests completed.");
        $finish;
    end
endmodule
