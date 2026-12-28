`timescale 1ns/1ps

module alu_operand_select_tb;

    reg [31:0] rs1_data;
    reg [31:0] rs2_data;
    reg [31:0] pc;
    reg [31:0] imm;

    reg [1:0] alu_src_a;
    reg alu_src_b;

    wire [31:0] alu_a;
    wire [31:0] alu_b;

    reg [31:0] expected_a;
    reg [31:0] expected_b;

    integer passed = 0;
    integer failed = 0;

    integer i;
    integer j;

    alu_operand_select dut (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .pc(pc),
        .imm(imm),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .alu_a(alu_a),
        .alu_b(alu_b)
    );

    task check_result;

        input string test_name;

        begin

            // Reference model for operand A
            if (alu_src_a == 2'b00)
                expected_a = rs1_data;
            else if (alu_src_a == 2'b01)
                expected_a = pc;
            else
                expected_a = 32'b0;

            // Reference model for operand B
            if (alu_src_b == 1'b0)
                expected_b = rs2_data;
            else
                expected_b = imm;

            #10;

            if ((alu_a === expected_a) &&
                (alu_b === expected_b)) begin

                passed = passed + 1;

                $display(
                    "PASS: %s | sel_a=%b sel_b=%b A=%h B=%h",
                    test_name, alu_src_a,
                    alu_src_b, alu_a, alu_b
                );

            end else begin

                failed = failed + 1;

                $display("FAIL: %s", test_name);

                $display(
                    "Expected A=%h B=%h",
                    expected_a, expected_b
                );

                $display(
                    "Actual   A=%h B=%h",
                    alu_a, alu_b
                );

            end

        end

    endtask

    initial begin

        $dumpfile("simulation/alu_operand_select.vcd");
        $dumpvars(0, alu_operand_select_tb);

        $display("==============================");
        $display("ALU OPERAND SELECT VERIFICATION");
        $display("==============================");

        // Distinct values for directed testing
        rs1_data = 32'h11111111;
        rs2_data = 32'h22222222;
        pc       = 32'h00000100;
        imm      = 32'hFFFFFFF0;

        // Test all 8 selection combinations
        for (i = 0; i < 4; i = i + 1) begin

            for (j = 0; j < 2; j = j + 1) begin

                alu_src_a = i[1:0];
                alu_src_b = j[0];

                check_result(
                    $sformatf("Directed test %0d",
                              i * 2 + j + 1)
                );

            end

        end

        // Randomized verification
        for (i = 0; i < 1000; i = i + 1) begin

            rs1_data = $urandom;
            rs2_data = $urandom;
            pc       = $urandom & 32'hFFFFFFFC;
            imm      = $urandom;

            alu_src_a = $urandom_range(0, 3);
            alu_src_b = $urandom_range(0, 1);

            check_result(
                $sformatf("Random test %0d", i)
            );

        end

        $display("==============================");
        $display("ALU OPERAND SELECT TEST RESULTS");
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
