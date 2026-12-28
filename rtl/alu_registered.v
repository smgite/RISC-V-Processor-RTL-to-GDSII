
module alu_registered (
    input wire clk,
    input wire rst,
    input wire [31:0] a,
    input wire [31:0] b,
    input wire [3:0] alu_control,

    output reg [31:0] result,
    output reg zero
);

    // Input registers
    reg [31:0] a_reg;
    reg [31:0] b_reg;
    reg [3:0] control_reg;

    // Internal ALU outputs
    wire [31:0] alu_result;
    wire alu_zero;

    // Instantiate original ALU
    alu alu_core (
        .a(a_reg),
        .b(b_reg),
        .alu_control(control_reg),
        .result(alu_result),
        .zero(alu_zero)
    );

    always @(posedge clk) begin
        if (rst) begin
            a_reg <= 32'b0;
            b_reg <= 32'b0;
            control_reg <= 4'b0;
            result <= 32'b0;
            zero <= 1'b1;
        end else begin
            a_reg <= a;
            b_reg <= b;
            control_reg <= alu_control;

            result <= alu_result;
            zero <= alu_zero;
        end
    end

endmodule
