`timescale 1ns/1ps

module instruction_decoder_tb;

    reg [31:0] instr;

    wire [6:0] opcode;
    wire [4:0] rd;
    wire [2:0] funct3;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [6:0] funct7;

    integer passed = 0;
    integer failed = 0;
    integer i;

    reg [31:0] random_instr;

    instruction_decoder dut (
        .instr(instr),
        .opcode(opcode),
        .rd(rd),
        .funct3(funct3),
        .rs1(rs1),
        .rs2(rs2),
        .funct7(funct7)
    );

    task automatic check_decode(
        input [31:0] instruction,
        input [6:0] exp_opcode,
        input [4:0] exp_rd,
        input [2:0] exp_funct3,
        input [4:0] exp_rs1,
        input [4:0] exp_rs2,
        input [6:0] exp_funct7
    );

    begin

        instr = instruction;

        #10;

        if (
            (opcode === exp_opcode) &&
            (rd     === exp_rd)     &&
            (funct3 === exp_funct3) &&
            (rs1    === exp_rs1)    &&
            (rs2    === exp_rs2)    &&
            (funct7 === exp_funct7)
        ) begin

            passed = passed + 1;

            $display(
                "PASS: instr=%h opcode=%h rd=%d funct3=%h rs1=%d rs2=%d funct7=%h",
                instr, opcode, rd, funct3,
                rs1, rs2, funct7
            );

        end else begin

            failed = failed + 1;

            $display("FAIL: instr=%h", instr);

            $display(
                "Expected: %h %d %h %d %d %h",
                exp_opcode, exp_rd, exp_funct3,
                exp_rs1, exp_rs2, exp_funct7
            );

            $display(
                "Received: %h %d %h %d %d %h",
                opcode, rd, funct3,
                rs1, rs2, funct7
            );

        end
    end

    endtask

    initial begin

        $dumpfile("simulation/instruction_decoder.vcd");
        $dumpvars(0, instruction_decoder_tb);

        // =========================
        // R-TYPE INSTRUCTIONS
        // =========================

        // ADD x5, x1, x2
        check_decode(
            32'h002082B3,
            7'h33, 5'd5, 3'd0,
            5'd1, 5'd2, 7'h00
        );

        // SUB x5, x1, x2
        check_decode(
            32'h402082B3,
            7'h33, 5'd5, 3'd0,
            5'd1, 5'd2, 7'h20
        );

        // AND x5, x1, x2
        check_decode(
            32'h0020F2B3,
            7'h33, 5'd5, 3'd7,
            5'd1, 5'd2, 7'h00
        );

        // OR x5, x1, x2
        check_decode(
            32'h0020E2B3,
            7'h33, 5'd5, 3'd6,
            5'd1, 5'd2, 7'h00
        );

        // =========================
        // I-TYPE INSTRUCTIONS
        // =========================

        // ADDI x5, x1, 10
        check_decode(
            32'h00A08293,
            7'h13, 5'd5, 3'd0,
            5'd1, 5'd10, 7'h00
        );

        // LW x5, 4(x1)
        check_decode(
            32'h0040A283,
            7'h03, 5'd5, 3'd2,
            5'd1, 5'd4, 7'h00
        );

        // JALR x5, 0(x1)
        check_decode(
            32'h000082E7,
            7'h67, 5'd5, 3'd0,
            5'd1, 5'd0, 7'h00
        );

        // =========================
        // S-TYPE INSTRUCTIONS
        // =========================

        // SW x5, 4(x1)
        check_decode(
            32'h0050A223,
            7'h23, 5'd4, 3'd2,
            5'd1, 5'd5, 7'h00
        );

        // =========================
        // B-TYPE INSTRUCTIONS
        // =========================

        // BEQ x1, x2, 8
        check_decode(
            32'h00208463,
            7'h63, 5'd8, 3'd0,
            5'd1, 5'd2, 7'h00
        );

        // BNE x1, x2, 8
        check_decode(
            32'h00209463,
            7'h63, 5'd8, 3'd1,
            5'd1, 5'd2, 7'h00
        );

        // =========================
        // U-TYPE INSTRUCTIONS
        // =========================

        // LUI x5, 0x12345
        check_decode(
            32'h123452B7,
            7'h37, 5'd5, 3'd5,
            5'd8, 5'd3, 7'h09
        );

        // AUIPC x5, 0x12345
        check_decode(
            32'h12345297,
            7'h17, 5'd5, 3'd5,
            5'd8, 5'd3, 7'h09
        );

        // =========================
        // J-TYPE INSTRUCTIONS
        // =========================

        // JAL x5, 8
        check_decode(
            32'h008002EF,
            7'h6F, 5'd5, 3'd0,
            5'd0, 5'd8, 7'h00
        );

        // =========================
        // BOUNDARY CONDITIONS
        // =========================

        check_decode(
            32'h00000000,
            7'h00, 5'd0, 3'd0,
            5'd0, 5'd0, 7'h00
        );

        check_decode(
            32'hFFFFFFFF,
            7'h7F, 5'd31, 3'd7,
            5'd31, 5'd31, 7'h7F
        );

        // =========================
        // WALKING-ONE BIT TESTS
        // =========================

        for (i = 0; i < 32; i = i + 1) begin

            random_instr = 32'h00000001 << i;

            check_decode(
                random_instr,
                random_instr[6:0],
                random_instr[11:7],
                random_instr[14:12],
                random_instr[19:15],
                random_instr[24:20],
                random_instr[31:25]
            );

        end

        // =========================
        // RANDOM INSTRUCTION TESTS
        // =========================

        for (i = 0; i < 100; i = i + 1) begin

            random_instr = $random;

            check_decode(
                random_instr,
                random_instr[6:0],
                random_instr[11:7],
                random_instr[14:12],
                random_instr[19:15],
                random_instr[24:20],
                random_instr[31:25]
            );

        end

        // =========================
        // FINAL RESULTS
        // =========================

        $display("");
        $display("==============================");
        $display("INSTRUCTION DECODER TEST RESULTS");
        $display("==============================");

        $display("Passed : %0d", passed);
        $display("Failed : %0d", failed);
        $display("Total  : %0d", passed + failed);

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $fatal(1, "VERIFICATION FAILED");

        $finish;

    end

endmodule
