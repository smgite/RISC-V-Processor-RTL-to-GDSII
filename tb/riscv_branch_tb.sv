`timescale 1ns/1ps

module riscv_branch_tb;

    reg clk;
    reg rst;

    reg [31:0] instr;
    wire [31:0] instr_addr;

    reg [31:0] mem_rdata;
    wire [31:0] mem_addr;
    wire [31:0] mem_wdata;
    wire [3:0] mem_wstrb;

    wire mem_req;
    wire mem_we;

    wire halted;
    wire [2:0] fault_code;

    // External memories
    reg [31:0] imem [0:255];
    reg [31:0] dmem [0:255];

    integer i;
    integer passed = 0;
    integer failed = 0;
    integer cycles = 0;

    reg skipped_executed = 0;

    // Processor instance
    riscv_core dut (
        .clk(clk),
        .rst(rst),

        .instr(instr),
        .instr_addr(instr_addr),

        .mem_rdata(mem_rdata),
        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb),
        .mem_req(mem_req),
        .mem_we(mem_we),

        .halted(halted),
        .fault_code(fault_code)
    );

    // 50 MHz clock
    initial clk = 0;
    always #10 clk = ~clk;

    // Instruction memory read
    always @(*) begin
        if (instr_addr < 32'd1024)
            instr = imem[instr_addr[9:2]];
        else
            instr = 32'hFFFFFFFF;
    end

    // Data memory read
    always @(*) begin
        if (mem_addr < 32'd1024)
            mem_rdata = dmem[mem_addr[9:2]];
        else
            mem_rdata = 32'b0;
    end

    // Data memory write with byte enables
    always @(posedge clk) begin

        if (!rst && mem_req && mem_we &&
            mem_addr < 32'd1024) begin

            if (mem_wstrb[0])
                dmem[mem_addr[9:2]][7:0]
                    <= mem_wdata[7:0];

            if (mem_wstrb[1])
                dmem[mem_addr[9:2]][15:8]
                    <= mem_wdata[15:8];

            if (mem_wstrb[2])
                dmem[mem_addr[9:2]][23:16]
                    <= mem_wdata[23:16];

            if (mem_wstrb[3])
                dmem[mem_addr[9:2]][31:24]
                    <= mem_wdata[31:24];

        end

    end

    // Execution monitor
    always @(posedge clk) begin

        if (!rst && !halted) begin

            cycles = cycles + 1;

            if (instr_addr == 32'h00000018 ||
                instr_addr == 32'h00000028 ||
                instr_addr == 32'h00000038 ||
                instr_addr == 32'h00000048 ||
                instr_addr == 32'h00000058 ||
                instr_addr == 32'h00000068)
                skipped_executed = 1;

            $display(
                "Cycle=%0d PC=%h Instr=%h ALU=%h WB=%h",
                cycles,
                instr_addr,
                instr,
                dut.alu_result,
                dut.wb_data
            );

        end

    end

    // Self-checking task
    task check_value;

        input string test_name;
        input [31:0] actual;
        input [31:0] expected;

        begin

            if (actual === expected) begin

                passed = passed + 1;

                $display(
                    "PASS: %s | value=%h",
                    test_name, actual
                );

            end else begin

                failed = failed + 1;

                $display(
                    "FAIL: %s | expected=%h actual=%h",
                    test_name, expected, actual
                );

            end

        end

    endtask

    initial begin

        $dumpfile("simulation/riscv_branch.vcd");
        $dumpvars(0, riscv_branch_tb);

        rst = 1;

        // Initialize external memories
        for (i = 0; i < 256; i = i + 1) begin

            imem[i] = 32'hFFFFFFFF;
            dmem[i] = 32'b0;

        end

        // Load RISC-V machine instructions
        $readmemh(
            "programs/branch_test.hex",
            imem, 0, 34
        );

        // Reset for two clock cycles
        repeat (2) @(negedge clk);
        rst = 0;

        // Execute until processor halts
        while (!halted && cycles < 100) begin

            @(negedge clk);

        end

        #1;

        $display("==============================");
        $display("PROCESSOR VERIFICATION");
        $display("==============================");


        // Verify initial operands

        check_value("Operand x1",
            dut.u_register_file.registers[1],
            32'd1);

        check_value("Operand x2",
            dut.u_register_file.registers[2],
            32'd2);

        check_value("Negative operand x3",
            dut.u_register_file.registers[3],
            32'hFFFFFFFF);

        // Verify all six taken branches

        check_value("Taken branch error counter",
            dut.u_register_file.registers[10],
            32'd0);

        // Verify all six not-taken branches

        check_value("Not-taken branch counter",
            dut.u_register_file.registers[11],
            32'd6);

        // Verify backward loop

        check_value("Loop countdown x12",
            dut.u_register_file.registers[12],
            32'd0);

        check_value("Loop iterations x13",
            dut.u_register_file.registers[13],
            32'd3);

        check_value("Skipped instructions",
            {31'b0, skipped_executed},
            32'd0);

        // Verify fault and halt behaviour

        check_value("Halted",
            {31'b0, halted},
            32'd1);

        check_value("Fault code",
            {29'b0, fault_code},
            32'd1);

        check_value("Final PC",
            instr_addr,
            32'h00000088);

        check_value("Execution attempts",
            cycles,
            32'd35);

        check_value("Memory unchanged",
            dmem[0],
            32'd0);

        // Verify sticky halt
        repeat (3) @(negedge clk);

        check_value("PC remains halted",
            instr_addr, 32'h00000088);

        check_value("Register write disabled",
            {31'b0, dut.rf_we}, 32'd0);

        check_value("Memory request disabled",
            {31'b0, mem_req}, 32'd0);

        check_value("Memory write disabled",
            {31'b0, mem_we}, 32'd0);

        $display("==============================");
        $display("EXTENDED BRANCH TEST RESULTS");
        $display("==============================");

        $display("Passed : %0d", passed);
        $display("Failed : %0d", failed);
        $display("Total  : %0d", passed + failed);

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $fatal(1, "PROCESSOR TEST FAILED");

        $finish;

    end

endmodule
