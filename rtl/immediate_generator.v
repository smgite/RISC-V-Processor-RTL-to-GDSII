
module immediate_generator (
    input wire [31:0] instr,
    input wire [2:0] imm_sel,
    output reg [31:0] imm
);

    localparam IMM_I = 3'b000;
    localparam IMM_S = 3'b001;
    localparam IMM_B = 3'b010;
    localparam IMM_U = 3'b011;
    localparam IMM_J = 3'b100;

    always @(*) begin

        case (imm_sel)

            // I-type immediate
            IMM_I:
                imm = {
                    {20{instr[31]}},
                    instr[31:20]
                };

            // S-type immediate
            IMM_S:
                imm = {
                    {20{instr[31]}},
                    instr[31:25],
                    instr[11:7]
                };

            // B-type immediate
            IMM_B:
                imm = {
                    {19{instr[31]}},
                    instr[31],
                    instr[7],
                    instr[30:25],
                    instr[11:8],
                    1'b0
                };

            // U-type immediate
            IMM_U:
                imm = {
                    instr[31:12],
                    12'b0
                };

            // J-type immediate
            IMM_J:
                imm = {
                    {11{instr[31]}},
                    instr[31],
                    instr[19:12],
                    instr[20],
                    instr[30:21],
                    1'b0
                };

            // Reserved selection
            default:
                imm = 32'b0;

        endcase

    end

endmodule
