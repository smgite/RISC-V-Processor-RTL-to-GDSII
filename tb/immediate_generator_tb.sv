
`timescale 1ns/1ps

module immediate_generator_tb;

    reg [31:0] instr;
    reg [2:0] imm_sel;

    wire [31:0] imm;

    reg [31:0] expected_imm;

    integer passed = 0;
    integer failed = 0;

    localparam IMM_I = 3'b000;
    localparam IMM_S = 3'b001;
    localparam IMM_B = 3'b010;
    localparam IMM_U = 3'b011;
    localparam IMM_J = 3'b100;

    // Device under test
    immediate_generator dut (
        .instr(instr),
        .imm_sel(imm_sel),
        .imm(imm)
    );

    // Self-checking task
    task automatic check_imm(
        input [31:0] instruction,
        input [2:0] selection,
        input [31:0] expected,
        input string test_name
    );

        begin

            instr = instruction;
            imm_sel = selection;
            expected_imm = expected;

            #10;

            if (imm === expected) begin

                passed = passed + 1;

                $display(
                    "PASS: %s | imm=%h",
                    test_name, imm
                );

            end else begin

                failed = failed + 1;

                $display(
                    "FAIL: %s | actual=%h expected=%h",
                    test_name, imm, expected
                );

            end

        end

    endtask

    initial begin

        $dumpfile("simulation/immediate_generator.vcd");
        $dumpvars(0, immediate_generator_tb);

        instr = 0;
        imm_sel = 0;
        expected_imm = 0;

        // =========================
        // I-TYPE TESTS
        // =========================

        check_imm(32'h00000013, IMM_I,
                  32'h00000000, "I-type zero");

        check_imm(32'h00A18293, IMM_I,
                  32'h0000000A, "I-type +10");

        check_imm(32'hFFB18293, IMM_I,
                  32'hFFFFFFFB, "I-type -5");

        check_imm(32'h80000013, IMM_I,
                  32'hFFFFF800, "I-type minimum");

        check_imm(32'h7FF00013, IMM_I,
                  32'h000007FF, "I-type maximum");

        // =========================
        // S-TYPE TESTS
        // =========================

        check_imm(32'h00002023, IMM_S,
                  32'h00000000, "S-type zero");

        check_imm(32'h0020A823, IMM_S,
                  32'h00000010, "S-type +16");

        check_imm(32'hFE20AC23, IMM_S,
                  32'hFFFFFFF8, "S-type -8");

        check_imm(32'h80002023, IMM_S,
                  32'hFFFFF800, "S-type minimum");

        check_imm(32'h7E002FA3, IMM_S,
                  32'h000007FF, "S-type maximum");

        // =========================
        // B-TYPE TESTS
        // =========================

        check_imm(32'h00000063, IMM_B,
                  32'h00000000, "B-type zero");

        check_imm(32'h00208863, IMM_B,
                  32'h00000010, "B-type +16");

        check_imm(32'hFE208CE3, IMM_B,
                  32'hFFFFFFF8, "B-type -8");

        check_imm(32'h80000063, IMM_B,
                  32'hFFFFF000, "B-type minimum");

        check_imm(32'h7E000FE3, IMM_B,
                  32'h00000FFE, "B-type maximum");

        // =========================
        // U-TYPE TESTS
        // =========================

        check_imm(32'h000000B7, IMM_U,
                  32'h00000000, "U-type zero");

        check_imm(32'h123450B7, IMM_U,
                  32'h12345000, "U-type positive");

        check_imm(32'hFFFFF0B7, IMM_U,
                  32'hFFFFF000, "U-type negative");

        check_imm(32'h800000B7, IMM_U,
                  32'h80000000, "U-type minimum");

        check_imm(32'h7FFFF0B7, IMM_U,
                  32'h7FFFF000, "U-type maximum");

        // =========================
        // J-TYPE TESTS
        // =========================

        check_imm(32'h000000EF, IMM_J,
                  32'h00000000, "J-type zero");

        check_imm(32'h010000EF, IMM_J,
                  32'h00000010, "J-type +16");

        check_imm(32'hFF9FF0EF, IMM_J,
                  32'hFFFFFFF8, "J-type -8");

        check_imm(32'h800000EF, IMM_J,
                  32'hFFF00000, "J-type minimum");

        check_imm(32'h7FFFF0EF, IMM_J,
                  32'h000FFFFE, "J-type maximum");

        // =========================
        // RESERVED SELECTIONS
        // =========================

        check_imm(32'hFFFFFFFF, 3'b101,
                  32'h00000000, "Reserved 101");

        check_imm(32'hFFFFFFFF, 3'b110,
                  32'h00000000, "Reserved 110");

        check_imm(32'hFFFFFFFF, 3'b111,
                  32'h00000000, "Reserved 111");

        // =========================
        // FORMAT SWITCHING TESTS
        // =========================

        check_imm(32'hFFFFFFFF, IMM_I,
                  32'hFFFFFFFF, "Switch to I");

        check_imm(32'hFFFFFFFF, IMM_S,
                  32'hFFFFFFFF, "Switch to S");

        check_imm(32'hFFFFFFFF, IMM_B,
                  32'hFFFFFFFE, "Switch to B");

        check_imm(32'hFFFFFFFF, IMM_U,
                  32'hFFFFF000, "Switch to U");

        check_imm(32'hFFFFFFFF, IMM_J,
                  32'hFFFFFFFE, "Switch to J");

        // =========================
        // FINAL RESULTS
        // =========================

        $display("");
        $display("===============================");
        $display("IMMEDIATE GENERATOR TEST RESULTS");
        $display("===============================");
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
