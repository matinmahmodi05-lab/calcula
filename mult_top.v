module mult_top (
    input clk,
    input reset,
    input start,
    input [31:0] operand_a,
    input [31:0] operand_b,
    output wire done,
    output wire busy,
    output wire [31:0] result_high,
    output wire [31:0] result_low,
    output wire [63:0] product_reg,
    output wire [2:0] state,
    output wire [5:0] counter,
    output wire [63:0] ALU_out
);
    reg [63:0] Multiplicand_reg;
    reg [31:0] Multiplier_reg;
    reg [63:0] Product_reg;

    wire load;
    wire add_en;
    wire shift_en;
    wire count_load;
    wire count_dec;

    ALU #(64) alu_unit (
        .A(Product_reg),
        .B(Multiplicand_reg),
        .SUB(1'b0),
        .ALU_out(ALU_out)
    );

    Counter counter_unit (
        .clk(clk),
        .reset(reset),
        .load(count_load),
        .dec(count_dec),
        .count(counter)
    );

    Control_FSM control_unit (
        .clk(clk),
        .reset(reset),
        .start(start),
        .multiplier_lsb(Multiplier_reg[0]),
        .counter(counter),
        .load(load),
        .add_en(add_en),
        .shift_en(shift_en),
        .count_load(count_load),
        .count_dec(count_dec),
        .done(done),
        .busy(busy),
        .state(state)
    );

    always @(posedge clk) begin
        if (reset) begin
            Multiplicand_reg <= 64'd0;
            Multiplier_reg <= 32'd0;
            Product_reg <= 64'd0;
        end else begin
            if (load) begin
                Multiplicand_reg <= {32'd0, operand_a};
                Multiplier_reg <= operand_b;
                Product_reg <= 64'd0;
            end

            if (add_en)
                Product_reg <= ALU_out;

            if (shift_en) begin
                Multiplicand_reg <= Multiplicand_reg << 1;
                Multiplier_reg <= Multiplier_reg >> 1;
            end
        end
    end

    assign product_reg = Product_reg;
    assign result_high = Product_reg[63:32];
    assign result_low = Product_reg[31:0];
endmodule
