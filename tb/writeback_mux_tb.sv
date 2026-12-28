`timescale 1ns/1ps

module writeback_mux_tb;

    reg [31:0] alu_result;
    reg [31:0] load_data;
    reg [31:0] pc_plus4;
    reg [1:0] wb_sel;

    wire [31:0] wb_data;

    reg [31:0] expected_data;

    integer passed = 0;
    integer failed = 0;
    integer i;

    writeback_mux dut (
        .alu_result(alu_result),
        .load_data(load_data),
        .pc_plus4(pc_plus4),
        .wb_sel(wb_sel),
        .wb_data(wb_data)
    );

    task check_result;
        input string test_name;

        begin

            // Reference model
            if (wb_sel == 2'b00)
                expected_data = alu_result;
            else if (wb_sel == 2'b01)
                expected_data = load_data;
            else if (wb_sel == 2'b10)
                expected_data = pc_plus4;
            else
                expected_data = 32'b0;

            #10;

            if (wb_data === expected_data) begin

                passed = passed + 1;

                $display(
                    "PASS: %s | sel=%b data=%h",
                    test_name, wb_sel, wb_data
                );

            end else begin

                failed = failed + 1;

                $display(
                    "FAIL: %s | expected=%h actual=%h",
                    test_name, expected_data, wb_data
                );

            end

        end

    endtask

    initial begin

        $dumpfile("simulation/writeback_mux.vcd");
        $dumpvars(0, writeback_mux_tb);

        $display("==============================");
        $display("WRITEBACK MUX VERIFICATION");
        $display("==============================");

        // Directed tests
        alu_result = 32'h11111111;
        load_data  = 32'h22222222;
        pc_plus4   = 32'h00000104;

        for (i = 0; i < 4; i = i + 1) begin

            wb_sel = i[1:0];

            check_result(
                $sformatf("Directed test %0d", i+1)
            );

        end

        // Randomized tests
        for (i = 0; i < 1000; i = i + 1) begin

            alu_result = $urandom;
            load_data  = $urandom;
            pc_plus4   = $urandom & 32'hFFFFFFFC;

            wb_sel = $urandom_range(3, 0);

            check_result(
                $sformatf("Random test %0d", i)
            );

        end

        $display("==============================");
        $display("WRITEBACK MUX TEST RESULTS");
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
