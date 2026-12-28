module next_pc_unit (
    input wire [31:0] pc,
    input wire [31:0] imm,
    input wire [31:0] rs1_data,

    input wire branch_taken,
    input wire jump,
    input wire jalr,

    output reg [31:0] target_addr,
    output reg redirect,
    output reg instr_misaligned
);

    wire [31:0] pc_target;
    wire [31:0] jalr_sum;
    wire [31:0] jalr_target;

    // PC-relative target for branch and JAL
    assign pc_target = pc + imm;

    // Register-relative target for JALR
    assign jalr_sum = rs1_data + imm;

    // Clear least significant bit
    assign jalr_target = {jalr_sum[31:1], 1'b0};

    always @(*) begin

        // Safe default values
        target_addr      = 32'b0;
        redirect         = 1'b0;
        instr_misaligned = 1'b0;

        // Unconditional jump
        if (jump) begin

            if (jalr)
                target_addr = jalr_target;
            else
                target_addr = pc_target;

            redirect = 1'b1;

        end

        // Conditional branch
        else if (branch_taken) begin

            target_addr = pc_target;
            redirect    = 1'b1;

        end

        // Check 4-byte instruction alignment
        if (redirect && (target_addr[1:0] != 2'b00)) begin

            instr_misaligned = 1'b1;
            redirect         = 1'b0;

        end

    end

endmodule
