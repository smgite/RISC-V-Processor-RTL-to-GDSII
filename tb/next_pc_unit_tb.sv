`timescale 1ns/1ps

module next_pc_unit_tb;

    reg [31:0] pc;
    reg [31:0] imm;
    reg [31:0] rs1_data;

    reg branch_taken;
    reg jump;
    reg jalr;

    wire [31:0] target_addr;
    wire redirect;
    wire instr_misaligned;

    reg [31:0] expected_target;
    reg expected_redirect;
    reg expected_misaligned;

    integer passed = 0;
    integer failed = 0;
    integer i;

    reg [31:0] random_pc;
    reg [31:0] random_imm;
    reg [31:0] random_rs1;
    reg [31:0] ref_target;

    reg random_branch;
    reg random_jump;
    reg random_jalr;
    reg ref_redirect;
    reg ref_misaligned;

    next_pc_unit dut (
        .pc(pc),
        .imm(imm),
        .rs1_data(rs1_data),
        .branch_taken(branch_taken),
        .jump(jump),
        .jalr(jalr),
        .target_addr(target_addr),
        .redirect(redirect),
        .instr_misaligned(instr_misaligned)
    );

    task check_result;

        input string test_name;

        input [31:0] test_pc;
        input [31:0] test_imm;
        input [31:0] test_rs1;

        input test_branch;
        input test_jump;
        input test_jalr;

        input [31:0] exp_target;
        input exp_redirect;
        input exp_misaligned;

        begin

            pc           = test_pc;
            imm          = test_imm;
            rs1_data     = test_rs1;
            branch_taken = test_branch;
            jump         = test_jump;
            jalr         = test_jalr;

            expected_target     = exp_target;
            expected_redirect   = exp_redirect;
            expected_misaligned = exp_misaligned;

            #10;

            if ((target_addr === expected_target) &&
                (redirect === expected_redirect) &&
                (instr_misaligned === expected_misaligned)) begin

                passed = passed + 1;

                $display("PASS: %s | target=%h redirect=%b misaligned=%b",
                         test_name, target_addr,
                         redirect, instr_misaligned);

            end else begin

                failed = failed + 1;

                $display("FAIL: %s", test_name);

                $display("Expected: target=%h redirect=%b misaligned=%b",
                         expected_target,
                         expected_redirect,
                         expected_misaligned);

                $display("Actual  : target=%h redirect=%b misaligned=%b",
                         target_addr,
                         redirect,
                         instr_misaligned);

            end

        end

    endtask

    initial begin

        $dumpfile("simulation/next_pc_unit.vcd");
        $dumpvars(0, next_pc_unit_tb);

        $display("==============================");
        $display("NEXT-PC UNIT VERIFICATION");
        $display("==============================");

        // 1. Normal instruction
        check_result("Normal instruction",
            32'h100, 32'h10, 32'h200,
            0, 0, 0,
            32'h0, 0, 0);

        // 2. Branch not taken
        check_result("Branch not taken",
            32'h100, 32'h2, 32'h0,
            0, 0, 0,
            32'h0, 0, 0);

        // 3. Forward branch
        check_result("Forward branch",
            32'h100, 32'h10, 32'h0,
            1, 0, 0,
            32'h110, 1, 0);

        // 4. Backward branch
        check_result("Backward branch",
            32'h100, 32'hFFFFFFF0, 32'h0,
            1, 0, 0,
            32'hF0, 1, 0);

        // 5. Branch with zero offset
        check_result("Zero offset branch",
            32'h100, 32'h0, 32'h0,
            1, 0, 0,
            32'h100, 1, 0);

        // 6. Forward JAL
        check_result("Forward JAL",
            32'h100, 32'h20, 32'h0,
            0, 1, 0,
            32'h120, 1, 0);

        // 7. Backward JAL
        check_result("Backward JAL",
            32'h100, 32'hFFFFFFE0, 32'h0,
            0, 1, 0,
            32'hE0, 1, 0);

        // 8. JALR
        check_result("Normal JALR",
            32'h100, 32'h10, 32'h200,
            0, 1, 1,
            32'h210, 1, 0);

        // 9. JALR with negative immediate
        check_result("Negative JALR",
            32'h100, 32'hFFFFFFF0, 32'h200,
            0, 1, 1,
            32'h1F0, 1, 0);

        // 10. JALR bit zero clearing
        check_result("JALR odd address",
            32'h100, 32'h1, 32'h200,
            0, 1, 1,
            32'h200, 1, 0);

        // 11. Misaligned branch
        check_result("Misaligned branch",
            32'h100, 32'h2, 32'h0,
            1, 0, 0,
            32'h102, 0, 1);

        // 12. Misaligned JAL
        check_result("Misaligned JAL",
            32'h100, 32'h6, 32'h0,
            0, 1, 0,
            32'h106, 0, 1);

        // 13. Misaligned JALR
        check_result("Misaligned JALR",
            32'h100, 32'h2, 32'h200,
            0, 1, 1,
            32'h202, 0, 1);

        // 14. Misalignment after bit clearing
        check_result("JALR masking and misalignment",
            32'h100, 32'h3, 32'h200,
            0, 1, 1,
            32'h202, 0, 1);

        // 15. Branch address overflow
        check_result("Branch overflow",
            32'hFFFFFFFC, 32'h8, 32'h0,
            1, 0, 0,
            32'h4, 1, 0);

        // 16. JALR address overflow
        check_result("JALR overflow",
            32'h0, 32'h8, 32'hFFFFFFFC,
            0, 1, 1,
            32'h4, 1, 0);

        // 17. Address underflow
        check_result("Address underflow",
            32'h0, 32'hFFFFFFFC, 32'h0,
            1, 0, 0,
            32'hFFFFFFFC, 1, 0);

        // 18. JALR control without jump
        check_result("Inactive JALR",
            32'h100, 32'h10, 32'h200,
            0, 0, 1,
            32'h0, 0, 0);

        // 19. Jump priority
        check_result("Jump priority",
            32'h100, 32'h10, 32'h200,
            1, 1, 1,
            32'h210, 1, 0);

        // 20. Jump to address zero
        check_result("Jump to zero",
            32'h100, 32'hFFFFFF00, 32'h0,
            0, 1, 0,
            32'h0, 1, 0);

        // Randomized verification
        for (i = 0; i < 1000; i = i + 1) begin

            random_pc  = $urandom & 32'hFFFFFFFC;
            random_imm = $urandom;
            random_rs1 = $urandom;

            random_branch = $urandom_range(0, 1);
            random_jump   = $urandom_range(0, 1);
            random_jalr   = $urandom_range(0, 1);

            ref_target     = 32'b0;
            ref_redirect   = 1'b0;
            ref_misaligned = 1'b0;

            if (random_jump && random_jalr)
                ref_target =
                    (random_rs1 + random_imm)
                    & 32'hFFFFFFFE;

            else if (random_jump || random_branch)
                ref_target = random_pc + random_imm;

            if (random_jump || random_branch) begin

                ref_misaligned = (ref_target % 4 != 0);
                ref_redirect   = !ref_misaligned;

            end

            check_result(
                $sformatf("Random test %0d", i),
                random_pc,
                random_imm,
                random_rs1,
                random_branch,
                random_jump,
                random_jalr,
                ref_target,
                ref_redirect,
                ref_misaligned
            );

        end

        $display("==============================");
        $display("NEXT-PC UNIT TEST RESULTS");
        $display("==============================");
        $display("Passed : %0d", passed);
        $display("Failed : %0d", failed);
        $display("Total  : %0d", passed + failed);

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $fatal(1, "TESTS FAILED");

        $finish;

    end

endmodule
