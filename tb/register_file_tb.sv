
`timescale 1ns/1ps

module register_file_tb;

    reg clk;
    reg we;

    reg [4:0] rs1;
    reg [4:0] rs2;
    reg [4:0] rd;

    reg [31:0] wd;

    wire [31:0] rd1;
    wire [31:0] rd2;

    integer passed = 0;
    integer failed = 0;
    integer i;

    // Device Under Test
    register_file dut (
        .clk(clk),
        .we(we),
        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),
        .wd(wd),
        .rd1(rd1),
        .rd2(rd2)
    );

    // 50 MHz clock
    initial clk = 0;
    always #10 clk = ~clk;

    // Write operation
    task automatic write_reg(
        input [4:0] addr,
        input [31:0] data,
        input enable
    );
        begin
            @(negedge clk);
            rd = addr;
            wd = data;
            we = enable;

            @(posedge clk);
            #1;
            we = 0;
        end
    endtask

    // Check both read ports
    task automatic check_read(
        input [4:0] addr1,
        input [4:0] addr2,
        input [31:0] expected1,
        input [31:0] expected2
    );
        begin
            rs1 = addr1;
            rs2 = addr2;
            #1;

            if ((rd1 === expected1) &&
                (rd2 === expected2)) begin

                passed = passed + 1;

                $display(
                    "PASS: x%0d=%h, x%0d=%h",
                    rs1, rd1, rs2, rd2
                );

            end else begin

                failed = failed + 1;

                $display(
                    "FAIL: x%0d=%h expected=%h",
                    rs1, rd1, expected1
                );

                $display(
                    "      x%0d=%h expected=%h",
                    rs2, rd2, expected2
                );
            end
        end
    endtask

    initial begin

        $dumpfile("simulation/register_file.vcd");
        $dumpvars(0, register_file_tb);

        we  = 0;
        rs1 = 0;
        rs2 = 0;
        rd  = 0;
        wd  = 0;

        // Test 1: Hardwired zero
        check_read(0, 0, 0, 0);

        // Test 2-4: Basic writes and dual reads
        write_reg(1, 32'd10, 1);
        check_read(1, 0, 10, 0);

        write_reg(2, 32'd20, 1);
        check_read(2, 0, 20, 0);

        check_read(1, 2, 10, 20);

        // Test 5: x0 protection
        write_reg(0, 32'd999, 1);
        check_read(0, 1, 0, 10);

        // Test 6: Write disabled
        write_reg(1, 32'd999, 0);
        check_read(1, 2, 10, 20);

        // Test 7: Overwrite
        write_reg(1, 32'd100, 1);
        check_read(1, 2, 100, 20);

        // Test 8: Write all registers
        for (i = 1; i < 32; i = i + 1)
            write_reg(i, i * 100, 1);

        // Test 9: Verify all addresses
        for (i = 0; i < 32; i = i + 1)
            check_read(
                i, 31-i,
                i*100, (31-i)*100
            );

        // Test 10: Synchronous write
        @(negedge clk);
        rd = 5;
        wd = 32'd555;
        we = 1;

        // Old value before rising edge
        check_read(5, 5, 500, 500);

        @(posedge clk);
        #1;
        we = 0;

        // New value after rising edge
        check_read(5, 5, 555, 555);

        // Test 11: Maximum 32-bit value
        write_reg(31, 32'hFFFFFFFF, 1);
        check_read(31, 0, 32'hFFFFFFFF, 0);

        // Test 12: Same register on both ports
        check_read(
            31, 31,
            32'hFFFFFFFF,
            32'hFFFFFFFF
        );

        $display("");
        $display("==========================");
        $display("REGISTER FILE TEST RESULTS");
        $display("==========================");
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
