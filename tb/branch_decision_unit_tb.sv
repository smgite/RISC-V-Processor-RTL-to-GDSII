`timescale 1ns/1ps

module branch_decision_unit_tb;

    reg [31:0] rs1_data;
    reg [31:0] rs2_data;
    reg [2:0] funct3;
    reg branch;

    wire branch_taken;

    integer passed = 0;
    integer failed = 0;
    integer i, j;

    reg [31:0] random_a;
    reg [31:0] random_b;
    reg expected;

    branch_decision_unit dut (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .funct3(funct3),
        .branch(branch),
        .branch_taken(branch_taken)
    );

    // Reference model
    function automatic reference_branch(
        input [31:0] a,
        input [31:0] b,
        input [2:0] f,
        input enable
    );
        begin
            if (!enable)
                reference_branch = 1'b0;
            else begin
                case (f)
                    3'b000:
                        reference_branch = (a == b);

                    3'b001:
                        reference_branch = (a != b);

                    3'b100:
                        reference_branch =
                            ($signed(a) < $signed(b));

                    3'b101:
                        reference_branch =
                            ($signed(a) >= $signed(b));

                    3'b110:
                        reference_branch = (a < b);

                    3'b111:
                        reference_branch = (a >= b);

                    default:
                        reference_branch = 1'b0;
                endcase
            end
        end
    endfunction

    // Test and compare output
    task automatic check_branch(
        input [31:0] a,
        input [31:0] b,
        input [2:0] f,
        input enable,
        input exp
    );
        begin
            rs1_data = a;
            rs2_data = b;
            funct3 = f;
            branch = enable;
            expected = exp;

            #10;

            if (branch_taken === expected) begin
                passed = passed + 1;

                $display(
                    "PASS: A=%h B=%h funct3=%b en=%b taken=%b",
                    a, b, f, enable, branch_taken
                );
            end
            else begin
                failed = failed + 1;

                $display(
                    "FAIL: A=%h B=%h funct3=%b en=%b expected=%b actual=%b",
                    a, b, f, enable, expected,
                    branch_taken
                );
            end
        end
    endtask

    initial begin

        $dumpfile(
            "simulation/branch_decision_unit.vcd"
        );

        $dumpvars(0, branch_decision_unit_tb);

        // =====================================
        // BEQ
        // =====================================

        check_branch(10, 10, 3'b000, 1, 1);
        check_branch(10, 20, 3'b000, 1, 0);
        check_branch(0, 0, 3'b000, 1, 1);

        // =====================================
        // BNE
        // =====================================

        check_branch(10, 20, 3'b001, 1, 1);
        check_branch(10, 10, 3'b001, 1, 0);
        check_branch(0, 1, 3'b001, 1, 1);

        // =====================================
        // BLT - Signed
        // =====================================

        check_branch(10, 20, 3'b100, 1, 1);
        check_branch(20, 10, 3'b100, 1, 0);
        check_branch(10, 10, 3'b100, 1, 0);

        check_branch(
            32'hFFFFFFFF, 32'd1,
            3'b100, 1, 1
        );

        // =====================================
        // BGE - Signed
        // =====================================

        check_branch(20, 10, 3'b101, 1, 1);
        check_branch(10, 20, 3'b101, 1, 0);
        check_branch(10, 10, 3'b101, 1, 1);

        check_branch(
            32'hFFFFFFFF, 32'd1,
            3'b101, 1, 0
        );

        // =====================================
        // BLTU - Unsigned
        // =====================================

        check_branch(10, 20, 3'b110, 1, 1);
        check_branch(20, 10, 3'b110, 1, 0);
        check_branch(10, 10, 3'b110, 1, 0);

        check_branch(
            32'hFFFFFFFF, 32'd1,
            3'b110, 1, 0
        );

        // =====================================
        // BGEU - Unsigned
        // =====================================

        check_branch(20, 10, 3'b111, 1, 1);
        check_branch(10, 20, 3'b111, 1, 0);
        check_branch(10, 10, 3'b111, 1, 1);

        check_branch(
            32'hFFFFFFFF, 32'd1,
            3'b111, 1, 1
        );

        // =====================================
        // Boundary conditions
        // =====================================

        check_branch(
            32'h80000000, 32'h7FFFFFFF,
            3'b100, 1, 1
        );

        check_branch(
            32'h80000000, 32'h7FFFFFFF,
            3'b110, 1, 0
        );

        check_branch(
            32'h7FFFFFFF, 32'h80000000,
            3'b101, 1, 1
        );

        check_branch(
            32'h00000000, 32'hFFFFFFFF,
            3'b110, 1, 1
        );

        // =====================================
        // Reserved funct3 encodings
        // =====================================

        check_branch(10, 10, 3'b010, 1, 0);
        check_branch(10, 20, 3'b011, 1, 0);

        // =====================================
        // Disabled branch
        // =====================================

        for (j = 0; j < 8; j = j + 1)
            check_branch(
                32'd10, 32'd10,
                j[2:0], 0, 0
            );

        // =====================================
        // Randomized verification
        // =====================================

        for (i = 0; i < 100; i = i + 1) begin

            random_a = $random;
            random_b = $random;

            for (j = 0; j < 8; j = j + 1) begin

                check_branch(
                    random_a,
                    random_b,
                    j[2:0],
                    1'b1,
                    reference_branch(
                        random_a,
                        random_b,
                        j[2:0],
                        1'b1
                    )
                );

            end
        end

        // =====================================
        // Final results
        // =====================================

        $display("");
        $display("==============================");
        $display("BRANCH DECISION UNIT RESULTS");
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
