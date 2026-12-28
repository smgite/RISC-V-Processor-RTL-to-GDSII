module alu_operand_select (
    input wire [31:0] rs1_data,
    input wire [31:0] rs2_data,
    input wire [31:0] pc,
    input wire [31:0] imm,

    input wire [1:0] alu_src_a,
    input wire       alu_src_b,

    output reg  [31:0] alu_a,
    output wire [31:0] alu_b
);

    localparam SRC_RS1  = 2'b00;
    localparam SRC_PC   = 2'b01;
    localparam SRC_ZERO = 2'b10;

    // Operand A selection
    always @(*) begin
        case (alu_src_a)

            SRC_RS1:
                alu_a = rs1_data;

            SRC_PC:
                alu_a = pc;

            SRC_ZERO:
                alu_a = 32'b0;

            default:
                alu_a = 32'b0;

        endcase
    end

    // Operand B selection
    assign alu_b = alu_src_b ? imm : rs2_data;

endmodule
