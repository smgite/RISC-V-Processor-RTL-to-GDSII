`timescale 1ns/1ps

module riscv_memory_tb;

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

        $dumpfile("simulation/riscv_memory.vcd");
        $dumpvars(0, riscv_memory_tb);

        rst = 1;

        // Initialize external memories
        for (i = 0; i < 256; i = i + 1) begin

            imem[i] = 32'hFFFFFFFF;
            dmem[i] = 32'b0;

        end

        // Load RISC-V machine instructions
        $readmemh(
            "programs/memory_test.hex",
            imem, 0, 25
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



        // Verify memory instruction results

        check_value("Register x1",
            dut.u_register_file.registers[1],
            32'h80FF7F01);

        check_value("Register x2",
            dut.u_register_file.registers[2],
            32'h00000001);

        check_value("Register x3",
            dut.u_register_file.registers[3],
            32'h0000007F);

        check_value("Register x4",
            dut.u_register_file.registers[4],
            32'hFFFFFFFF);

        check_value("Register x5",
            dut.u_register_file.registers[5],
            32'hFFFFFF80);

        check_value("Register x6",
            dut.u_register_file.registers[6],
            32'h000000FF);

        check_value("Register x7",
            dut.u_register_file.registers[7],
            32'h00000080);

        check_value("Register x8",
            dut.u_register_file.registers[8],
            32'h00007F01);

        check_value("Register x9",
            dut.u_register_file.registers[9],
            32'hFFFF80FF);

        check_value("Register x10",
            dut.u_register_file.registers[10],
            32'h000080FF);

        check_value("Register x11",
            dut.u_register_file.registers[11],
            32'h80FF7F01);

        check_value("Register x12",
            dut.u_register_file.registers[12],
            32'h00000055);

        check_value("Register x13",
            dut.u_register_file.registers[13],
            32'h80FF5501);

        check_value("Register x14",
            dut.u_register_file.registers[14],
            32'h00009ABC);

        check_value("Register x15",
            dut.u_register_file.registers[15],
            32'h9ABC5501);

        check_value("Register x16",
            dut.u_register_file.registers[16],
            32'hFFFF9ABC);

        check_value("Register x17",
            dut.u_register_file.registers[17],
            32'h00009ABC);

        check_value("Register x18",
            dut.u_register_file.registers[18],
            32'h80FF7F01);

        check_value("Register x19",
            dut.u_register_file.registers[19],
            32'h9ABC5501);

        // Verify final memory contents

        check_value("Memory word 0",
            dmem[0], 32'h9ABC5501);

        check_value("Memory word 1",
            dmem[1], 32'h80FF7F01);

        check_value("Memory word 2 unchanged",
            dmem[2], 32'd0);

        // Verify fault and halt behaviour

        check_value("Halted",
            {31'b0, halted}, 32'd1);

        check_value("Fault code",
            {29'b0, fault_code}, 32'd1);

        check_value("Final PC",
            instr_addr, 32'h00000064);

        check_value("Execution attempts",
            cycles, 32'd26);

        // Verify sticky halt
        repeat (3) @(negedge clk);

        check_value("PC remains halted",
            instr_addr, 32'h00000064);

        check_value("Register write disabled",
            {31'b0, dut.rf_we}, 32'd0);

        check_value("Memory request disabled",
            {31'b0, mem_req}, 32'd0);

        check_value("Memory write disabled",
            {31'b0, mem_we}, 32'd0);

        $display("==============================");
        $display("EXTENDED MEMORY TEST RESULTS");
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
