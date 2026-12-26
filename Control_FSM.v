module Control_FSM (
    input clk,
    input reset,
    input start,
    input multiplier_lsb,
    input [5:0] counter,
    output reg load,
    output reg add_en,
    output reg shift_en,
    output reg count_load,
    output reg count_dec,
    output reg done,
    output reg busy,
    output reg [2:0] state
);
    localparam IDLE  = 3'd0,
               CHECK = 3'd1,
               ADD   = 3'd2,
               SHIFT = 3'd3,
               DONE  = 3'd4;

    reg [2:0] next_state;

    always @(*) begin
        load = 1'b0;
        add_en = 1'b0;
        shift_en = 1'b0;
        count_load = 1'b0;
        count_dec = 1'b0;
        done = 1'b0;
        busy = 1'b0;
        next_state = state;

        case (state)
            IDLE: begin
                if (start) begin
                    load = 1'b1;
                    count_load = 1'b1;
                    next_state = CHECK;
                end
            end

            CHECK: begin
                busy = 1'b1;
                if (multiplier_lsb)
                    next_state = ADD;
                else
                    next_state = SHIFT;
            end

            ADD: begin
                busy = 1'b1;
                add_en = 1'b1;
                next_state = SHIFT;
            end

            SHIFT: begin
                busy = 1'b1;
                shift_en = 1'b1;
                if (counter == 0)
                    next_state = DONE;
                else begin
                    count_dec = 1'b1;
                    next_state = CHECK;
                end
            end

            DONE: begin
                done = 1'b1;
                next_state = IDLE;
            end

            default: next_state = IDLE;
        endcase
    end

    always @(posedge clk) begin
        if (reset)
            state <= IDLE;
        else
            state <= next_state;
    end
endmodule
