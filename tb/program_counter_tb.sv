
`timescale 1ns/1ps

module program_counter_tb;

    reg clk;
    reg rst;
    reg stall;
    reg redirect;
    reg [31:0] target_addr;

    wire [31:0] pc;
    wire [31:0] pc_plus4;

    integer passed = 0;
    integer failed = 0;

    // Device Under Test
    program_counter dut (
        .clk(clk),
        .rst(rst),
        .stall(stall),
        .redirect(redirect),
        .target_addr(target_addr),
        .pc(pc),
        .pc_plus4(pc_plus4)
    );

    // 50 MHz clock generation
    initial clk = 0;
    always #10 clk = ~clk;

    // Self-checking test task
    task automatic check_pc(
        input test_rst,
        input test_stall,
        input test_redirect,
        input [31:0] test_target,
        input [31:0] expected_pc,
        input string test_name
    );

        reg [31:0] expected_plus4;

        begin
            // Apply inputs at falling edge
            @(negedge clk);

            rst = test_rst;
            stall = test_stall;
            redirect = test_redirect;
            target_addr = test_target;

            // Wait for PC update
            @(posedge clk);
            #1;

            expected_plus4 = expected_pc + 32'd4;

            // Verify both outputs
            if ((pc === expected_pc) &&
                (pc_plus4 === expected_plus4)) begin

                passed = passed + 1;

                $display(
                    "PASS: %s | PC=%h | PC+4=%h",
                    test_name, pc, pc_plus4
                );

            end else begin

                failed = failed + 1;

                $display("FAIL: %s", test_name);
                $display("PC: %h Expected: %h",
                         pc, expected_pc);
                $display("PC+4: %h Expected: %h",
                         pc_plus4, expected_plus4);
            end
        end
    endtask

    initial begin

        $dumpfile("simulation/program_counter.vcd");
        $dumpvars(0, program_counter_tb);

        rst = 1;
        stall = 0;
        redirect = 0;
        target_addr = 0;

        // Test 1: Reset
        check_pc(1,0,0,0,32'h00000000,
                 "Reset");

        // Tests 2-4: Sequential execution
        check_pc(0,0,0,0,32'h00000004,
                 "Sequential 1");

        check_pc(0,0,0,0,32'h00000008,
                 "Sequential 2");

        check_pc(0,0,0,0,32'h0000000C,
                 "Sequential 3");

        // Tests 5-6: Stall
        check_pc(0,1,0,0,32'h0000000C,
                 "Stall");

        check_pc(0,1,0,0,32'h0000000C,
                 "Extended stall");

        // Test 7: Resume
        check_pc(0,0,0,0,32'h00000010,
                 "Resume execution");

        // Test 8: Forward branch
        check_pc(0,0,1,32'h00000100,
                 32'h00000100,"Forward branch");

        // Test 9: Sequential after branch
        check_pc(0,0,0,0,32'h00000104,
                 "After branch");

        // Test 10: Backward branch
        check_pc(0,0,1,32'h00000020,
                 32'h00000020,"Backward branch");

        // Test 11: Jump
        check_pc(0,0,1,32'h00001000,
                 32'h00001000,"Jump");

        // Test 12: Redirect priority over stall
        check_pc(0,1,1,32'h00002000,
                 32'h00002000,"Redirect vs stall");

        // Test 13: Reset has highest priority
        check_pc(1,1,1,32'h00003000,
                 32'h00000000,"Reset priority");

        // Test 14: Resume after reset
        check_pc(0,0,0,0,32'h00000004,
                 "After reset");

        // Test 15: Maximum aligned address
        check_pc(0,0,1,32'hFFFFFFFC,
                 32'hFFFFFFFC,"Maximum address");

        // Test 16: 32-bit overflow
        check_pc(0,0,0,0,32'h00000000,
                 "Address overflow");

        // Test 17: Continue after overflow
        check_pc(0,0,0,0,32'h00000004,
                 "After overflow");

        // Final verification summary
        $display("");
        $display("===========================");
        $display("PROGRAM COUNTER TEST RESULTS");
        $display("===========================");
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
