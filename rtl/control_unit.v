
module control_unit (
    input wire [6:0] opcode,
    input wire [2:0] funct3,
    input wire [6:0] funct7,

    output reg       reg_write,
    output reg [3:0] alu_control,
    output reg [1:0] alu_src_a,
    output reg       alu_src_b,
    output reg [2:0] imm_sel,
    output reg       mem_read,
    output reg       mem_write,
    output reg [1:0] wb_sel,
    output reg       branch,
    output reg       jump,
    output reg       jalr,
    output reg       illegal_instr
);

    // ALU operation encodings
    localparam ALU_ADD  = 4'b0000;
    localparam ALU_SUB  = 4'b0001;
    localparam ALU_AND  = 4'b0010;
    localparam ALU_OR   = 4'b0011;
    localparam ALU_XOR  = 4'b0100;
    localparam ALU_SLL  = 4'b0101;
    localparam ALU_SRL  = 4'b0110;
    localparam ALU_SRA  = 4'b0111;
    localparam ALU_SLT  = 4'b1000;
    localparam ALU_SLTU = 4'b1001;

    // Immediate selection
    localparam IMM_I = 3'b000;
    localparam IMM_S = 3'b001;
    localparam IMM_B = 3'b010;
    localparam IMM_U = 3'b011;
    localparam IMM_J = 3'b100;

    // ALU operand A selection
    localparam SRC_RS1  = 2'b00;
    localparam SRC_PC   = 2'b01;
    localparam SRC_ZERO = 2'b10;

    // Write-back selection
    localparam WB_ALU = 2'b00;
    localparam WB_MEM = 2'b01;
    localparam WB_PC4 = 2'b10;

    always @(*) begin

        // Safe default values
        reg_write     = 1'b0;
        alu_control   = ALU_ADD;
        alu_src_a     = SRC_RS1;
        alu_src_b     = 1'b0;
        imm_sel       = IMM_I;
        mem_read      = 1'b0;
        mem_write     = 1'b0;
        wb_sel        = WB_ALU;
        branch        = 1'b0;
        jump          = 1'b0;
        jalr          = 1'b0;
        illegal_instr = 1'b0;

        case (opcode)

            // R-type arithmetic instructions
            7'b0110011: begin

                reg_write = 1'b1;

                case (funct3)

                    3'b000: begin
                        if (funct7 == 7'b0000000)
                            alu_control = ALU_ADD;
                        else if (funct7 == 7'b0100000)
                            alu_control = ALU_SUB;
                        else
                            illegal_instr = 1'b1;
                    end

                    3'b001: alu_control = ALU_SLL;
                    3'b010: alu_control = ALU_SLT;
                    3'b011: alu_control = ALU_SLTU;
                    3'b100: alu_control = ALU_XOR;

                    3'b101: begin
                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SRL;
                        else if (funct7 == 7'b0100000)
                            alu_control = ALU_SRA;
                        else
                            illegal_instr = 1'b1;
                    end

                    3'b110: alu_control = ALU_OR;
                    3'b111: alu_control = ALU_AND;

                    default: illegal_instr = 1'b1;

                endcase

                if ((funct3 != 3'b000) &&
                    (funct3 != 3'b101) &&
                    (funct7 != 7'b0000000))
                    illegal_instr = 1'b1;

            end

            // I-type arithmetic instructions
            7'b0010011: begin

                reg_write = 1'b1;
                alu_src_b = 1'b1;
                imm_sel   = IMM_I;

                case (funct3)

                    3'b000: alu_control = ALU_ADD;
                    3'b010: alu_control = ALU_SLT;
                    3'b011: alu_control = ALU_SLTU;
                    3'b100: alu_control = ALU_XOR;
                    3'b110: alu_control = ALU_OR;
                    3'b111: alu_control = ALU_AND;

                    3'b001: begin
                        alu_control = ALU_SLL;

                        if (funct7 != 7'b0000000)
                            illegal_instr = 1'b1;
                    end

                    3'b101: begin
                        if (funct7 == 7'b0000000)
                            alu_control = ALU_SRL;
                        else if (funct7 == 7'b0100000)
                            alu_control = ALU_SRA;
                        else
                            illegal_instr = 1'b1;
                    end

                    default: illegal_instr = 1'b1;

                endcase

            end

            // Load instructions
            7'b0000011: begin

                reg_write   = 1'b1;
                alu_src_b   = 1'b1;
                alu_control = ALU_ADD;
                imm_sel     = IMM_I;
                mem_read    = 1'b1;
                wb_sel      = WB_MEM;

                case (funct3)
                    3'b000,  // LB
                    3'b001,  // LH
                    3'b010,  // LW
                    3'b100,  // LBU
                    3'b101:  // LHU
                        illegal_instr = 1'b0;

                    default:
                        illegal_instr = 1'b1;
                endcase

            end

            // Store instructions
            7'b0100011: begin

                alu_src_b   = 1'b1;
                alu_control = ALU_ADD;
                imm_sel     = IMM_S;
                mem_write   = 1'b1;

                case (funct3)
                    3'b000,  // SB
                    3'b001,  // SH
                    3'b010:  // SW
                        illegal_instr = 1'b0;

                    default:
                        illegal_instr = 1'b1;
                endcase

            end

            // Conditional branches
            7'b1100011: begin

                branch  = 1'b1;
                imm_sel = IMM_B;

                case (funct3)

                    3'b000,  // BEQ
                    3'b001:  // BNE
                        alu_control = ALU_SUB;

                    3'b100,  // BLT
                    3'b101:  // BGE
                        alu_control = ALU_SLT;

                    3'b110,  // BLTU
                    3'b111:  // BGEU
                        alu_control = ALU_SLTU;

                    default:
                        illegal_instr = 1'b1;

                endcase

            end

            // JAL
            7'b1101111: begin

                reg_write   = 1'b1;
                alu_src_a   = SRC_PC;
                alu_src_b   = 1'b1;
                alu_control = ALU_ADD;
                imm_sel     = IMM_J;
                wb_sel      = WB_PC4;
                jump        = 1'b1;

            end

            // JALR
            7'b1100111: begin

                reg_write   = 1'b1;
                alu_src_a   = SRC_RS1;
                alu_src_b   = 1'b1;
                alu_control = ALU_ADD;
                imm_sel     = IMM_I;
                wb_sel      = WB_PC4;
                jump        = 1'b1;
                jalr        = 1'b1;

                if (funct3 != 3'b000)
                    illegal_instr = 1'b1;

            end

            // LUI
            7'b0110111: begin

                reg_write   = 1'b1;
                alu_src_a   = SRC_ZERO;
                alu_src_b   = 1'b1;
                alu_control = ALU_ADD;
                imm_sel     = IMM_U;
                wb_sel      = WB_ALU;

            end

            // AUIPC
            7'b0010111: begin

                reg_write   = 1'b1;
                alu_src_a   = SRC_PC;
                alu_src_b   = 1'b1;
                alu_control = ALU_ADD;
                imm_sel     = IMM_U;
                wb_sel      = WB_ALU;

            end

            // Unsupported instruction
            default: begin
                illegal_instr = 1'b1;
            end

        endcase

        // Prevent architectural side effects
        // for unsupported or invalid instructions
        if (illegal_instr) begin

            reg_write   = 1'b0;
            mem_read    = 1'b0;
            mem_write   = 1'b0;
            branch      = 1'b0;
            jump        = 1'b0;
            jalr        = 1'b0;
            alu_control = ALU_ADD;
            alu_src_a   = SRC_RS1;
            alu_src_b   = 1'b0;
            imm_sel     = IMM_I;
            wb_sel      = WB_ALU;

        end

    end

endmodule
