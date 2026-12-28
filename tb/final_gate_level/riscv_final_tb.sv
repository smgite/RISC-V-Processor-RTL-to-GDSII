`timescale 1ns/1ps

module riscv_final_tb;

    reg clk = 0;
    reg rst = 1;

    reg [31:0] instr;
    reg [31:0] mem_rdata;

    wire [31:0] instr_addr;
    wire [31:0] mem_addr;
    wire [31:0] mem_wdata;
    wire [3:0] mem_wstrb;

    wire mem_req;
    wire mem_we;
    wire halted;
    wire [2:0] fault_code;

    reg [31:0] imem [0:255];
    reg [31:0] dmem [0:255];

    integer i;
    integer passed = 0;
    integer failed = 0;
    integer cycles = 0;
    integer writes = 0;

    reg [31:0] halted_pc;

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

    // Approximately 30 MHz
    always #16.6665 clk = ~clk;

    always @(*) begin
        if (instr_addr < 1024)
            instr = imem[instr_addr[9:2]];
        else
            instr = 32'hFFFFFFFF;
    end

    always @(*) begin
        if (mem_addr < 1024)
            mem_rdata = dmem[mem_addr[9:2]];
        else
            mem_rdata = 0;
    end

    always @(posedge clk) begin
        if (!rst && mem_req && mem_we &&
            mem_addr < 1024) begin

            writes = writes + 1;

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

            $display(
                "STORE: address=%h data=%h strobe=%b",
                mem_addr, mem_wdata, mem_wstrb
            );
        end
    end

    always @(posedge clk) begin
        if (!rst && !halted) begin
            cycles = cycles + 1;

            $display(
                "Cycle=%0d PC=%h Instr=%h",
                cycles, instr_addr, instr
            );
        end
    end

    task check_value;
        input string name;
        input [31:0] actual;
        input [31:0] expected;
        begin
            if (actual === expected) begin
                passed = passed + 1;
                $display("PASS: %s = %h",
                         name, actual);
            end else begin
                failed = failed + 1;
                $display(
                    "FAIL: %s expected=%h actual=%h",
                    name, expected, actual
                );
            end
        end
    endtask

    initial begin

        $dumpfile(
            "simulation/final_gate_level/riscv_final.vcd"
        );

        $dumpvars(1, riscv_final_tb);

        for (i = 0; i < 256; i = i + 1) begin
            imem[i] = 32'hFFFFFFFF;
            dmem[i] = 0;
        end

        // ADDI x1, x0, 10
        imem[0] = 32'h00A00093;

        // ADDI x2, x0, 20
        imem[1] = 32'h01400113;

        // ADD x3, x1, x2
        imem[2] = 32'h002081B3;

        // SW x3, 0(x0)
        imem[3] = 32'h00302023;

        // LW x4, 0(x0)
        imem[4] = 32'h00002203;

        // ADDI x5, x4, 5
        imem[5] = 32'h00520293;

        // SW x5, 4(x0)
        imem[6] = 32'h00502223;

        // Illegal instruction
        imem[7] = 32'hFFFFFFFF;

        // Must not execute after halt
        imem[8] = 32'h00502423;

        repeat (4) @(negedge clk);

        check_value("Reset PC", instr_addr, 0);
        check_value("Reset halted", halted, 0);
        check_value("Reset fault", fault_code, 0);

        rst = 0;

        repeat (20) @(negedge clk);

        $display("===== FINAL CHECKS =====");

        check_value("Addition and store", dmem[0], 30);
        check_value("Load and addition", dmem[1], 35);
        check_value("No post-halt store", dmem[2], 0);
        check_value("Total memory writes", writes, 2);
        check_value("Halted", halted, 1);
        check_value("Illegal instruction fault",
                    fault_code, 1);
        check_value("Final PC", instr_addr, 28);
        check_value("Memory request disabled", mem_req, 0);
        check_value("Memory write disabled", mem_we, 0);
        check_value("Word-aligned memory address",
                    mem_addr[1:0], 0);

        halted_pc = instr_addr;

        repeat (5) @(negedge clk);

        check_value("PC remains halted",
                    instr_addr, halted_pc);

        check_value("No additional writes", writes, 2);

        rst = 1;

        repeat (3) @(negedge clk);

        check_value("Reset recovery PC", instr_addr, 0);
        check_value("Reset recovery halt", halted, 0);
        check_value("Reset recovery fault", fault_code, 0);

        $display("==============================");
        $display("FINAL SKY130 GATE LEVEL RESULT");
        $display("Passed : %0d", passed);
        $display("Failed : %0d", failed);
        $display("Total  : %0d", passed + failed);

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $fatal(1, "GATE LEVEL TEST FAILED");

        $finish;
    end

    initial begin
        #10000;
        $fatal(1, "SIMULATION TIMEOUT");
    end

endmodule
