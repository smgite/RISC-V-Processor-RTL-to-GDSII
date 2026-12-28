`timescale 1ns/1ps

module riscv_exception_post_tb;

    reg clk = 0;
    reg rst = 1;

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

    reg [31:0] imem [0:255];
    reg [31:0] dmem [0:255];

    integer i;
    integer passed = 0;
    integer failed = 0;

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
    always #10 clk = ~clk;

    // Instruction memory
    always @(*) begin
        if (instr_addr < 1024)
            instr = imem[instr_addr[9:2]];
        else
            instr = 32'hFFFFFFFF;
    end

    // Data memory read
    always @(*) begin
        if (mem_addr < 1024)
            mem_rdata = dmem[mem_addr[9:2]];
        else
            mem_rdata = 32'b0;
    end

    // Data memory write
    always @(posedge clk) begin
        if (!rst && mem_req && mem_we &&
            mem_addr < 1024) begin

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

    // Self-checking task
    task check_value;
        input string name;
        input [31:0] actual;
        input [31:0] expected;

        begin
            if (actual === expected) begin
                passed = passed + 1;
                $display("PASS: %s | value=%h",
                         name, actual);
            end else begin
                failed = failed + 1;
                $display(
                    "FAIL: %s | expected=%h actual=%h",
                    name, expected, actual
                );
            end
        end
    endtask

    // Initialize a new test scenario
    task prepare_test;
        begin
            @(negedge clk);
            rst = 1;

            for (i = 0; i < 256; i = i + 1) begin
                imem[i] = 32'h00000013;
                dmem[i] = 32'b0;
            end

            dmem[0] = 32'hDEADBEEF;

            // ADDI x1, x0, 1
            imem[0] = 32'h00100093;

            // ADDI x2, x0, 85
            imem[1] = 32'h05500113;

            // ADDI x3, x0, 123
            imem[2] = 32'h07B00193;
        end
    endtask

    // Execute one fault scenario
    task run_fault_test;

        input string name;
        input [31:0] fault_instruction;
        input [2:0] expected_fault;

        integer timeout;
        reg [31:0] halt_snapshot [1:31];
        reg halt_registers_preserved;

        begin

            $display("");
            $display("==============================");
            $display("TEST: %s", name);
            $display("==============================");

            prepare_test;

            imem[3] = fault_instruction;

            // Must not execute after fault
            // ADDI x3, x0, 99
            imem[4] = 32'h06300193;

            repeat (2) @(negedge clk);
            rst = 0;

            timeout = 0;

            while (!halted && timeout < 20) begin
                @(negedge clk);
                timeout = timeout + 1;
            end

            check_value("Processor halted",
                {31'b0, halted}, 32'd1);

            check_value("Correct fault code",
                {29'b0, fault_code},
                {29'b0, expected_fault});

            check_value("Faulting PC",
                instr_addr, 32'h0000000C);

            check_value("Register x3 preserved",
                dut.\u_register_file.registers[3] ,
                32'd123);

            check_value("Memory preserved",
                dmem[0], 32'hDEADBEEF);

            

            check_value("Memory request disabled",
                {31'b0, mem_req}, 32'd0);

            check_value("Memory write disabled",
                {31'b0, mem_we}, 32'd0);

            check_value("Write strobes disabled",
                {28'b0, mem_wstrb}, 32'd0);

            

            // Verify sticky halt
                        halt_snapshot[1] = dut.\u_register_file.registers[1] ;
            halt_snapshot[2] = dut.\u_register_file.registers[2] ;
            halt_snapshot[3] = dut.\u_register_file.registers[3] ;
            halt_snapshot[4] = dut.\u_register_file.registers[4] ;
            halt_snapshot[5] = dut.\u_register_file.registers[5] ;
            halt_snapshot[6] = dut.\u_register_file.registers[6] ;
            halt_snapshot[7] = dut.\u_register_file.registers[7] ;
            halt_snapshot[8] = dut.\u_register_file.registers[8] ;
            halt_snapshot[9] = dut.\u_register_file.registers[9] ;
            halt_snapshot[10] = dut.\u_register_file.registers[10] ;
            halt_snapshot[11] = dut.\u_register_file.registers[11] ;
            halt_snapshot[12] = dut.\u_register_file.registers[12] ;
            halt_snapshot[13] = dut.\u_register_file.registers[13] ;
            halt_snapshot[14] = dut.\u_register_file.registers[14] ;
            halt_snapshot[15] = dut.\u_register_file.registers[15] ;
            halt_snapshot[16] = dut.\u_register_file.registers[16] ;
            halt_snapshot[17] = dut.\u_register_file.registers[17] ;
            halt_snapshot[18] = dut.\u_register_file.registers[18] ;
            halt_snapshot[19] = dut.\u_register_file.registers[19] ;
            halt_snapshot[20] = dut.\u_register_file.registers[20] ;
            halt_snapshot[21] = dut.\u_register_file.registers[21] ;
            halt_snapshot[22] = dut.\u_register_file.registers[22] ;
            halt_snapshot[23] = dut.\u_register_file.registers[23] ;
            halt_snapshot[24] = dut.\u_register_file.registers[24] ;
            halt_snapshot[25] = dut.\u_register_file.registers[25] ;
            halt_snapshot[26] = dut.\u_register_file.registers[26] ;
            halt_snapshot[27] = dut.\u_register_file.registers[27] ;
            halt_snapshot[28] = dut.\u_register_file.registers[28] ;
            halt_snapshot[29] = dut.\u_register_file.registers[29] ;
            halt_snapshot[30] = dut.\u_register_file.registers[30] ;
            halt_snapshot[31] = dut.\u_register_file.registers[31] ;

            repeat (3) @(negedge clk);

            halt_registers_preserved = 1'b1;
            if (dut.\u_register_file.registers[1] !== halt_snapshot[1])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[2] !== halt_snapshot[2])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[3] !== halt_snapshot[3])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[4] !== halt_snapshot[4])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[5] !== halt_snapshot[5])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[6] !== halt_snapshot[6])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[7] !== halt_snapshot[7])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[8] !== halt_snapshot[8])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[9] !== halt_snapshot[9])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[10] !== halt_snapshot[10])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[11] !== halt_snapshot[11])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[12] !== halt_snapshot[12])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[13] !== halt_snapshot[13])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[14] !== halt_snapshot[14])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[15] !== halt_snapshot[15])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[16] !== halt_snapshot[16])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[17] !== halt_snapshot[17])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[18] !== halt_snapshot[18])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[19] !== halt_snapshot[19])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[20] !== halt_snapshot[20])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[21] !== halt_snapshot[21])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[22] !== halt_snapshot[22])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[23] !== halt_snapshot[23])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[24] !== halt_snapshot[24])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[25] !== halt_snapshot[25])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[26] !== halt_snapshot[26])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[27] !== halt_snapshot[27])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[28] !== halt_snapshot[28])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[29] !== halt_snapshot[29])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[30] !== halt_snapshot[30])
                halt_registers_preserved = 1'b0;
            if (dut.\u_register_file.registers[31] !== halt_snapshot[31])
                halt_registers_preserved = 1'b0;

            check_value("All registers preserved",
                {31'b0, halt_registers_preserved}, 32'd1);

            check_value("PC remains halted",
                instr_addr, 32'h0000000C);

            check_value("Fault code remains latched",
                {29'b0, fault_code},
                {29'b0, expected_fault});

            check_value("Register remains preserved",
                dut.\u_register_file.registers[3] ,
                32'd123);

            check_value("Memory remains preserved",
                dmem[0], 32'hDEADBEEF);

        end

    endtask

    initial begin

        $dumpfile("simulation/post_synth/riscv_exception_post.vcd");
        $dumpvars(0, riscv_exception_post_tb);

        // Test 1: Illegal instruction
        run_fault_test(
            "Illegal instruction",
            32'hFFFFFFFF, 3'b001
        );

        // Test 2: LW x3, 0(x1)
        run_fault_test(
            "Misaligned LW",
            32'h0000A183, 3'b011
        );

        // Test 3: LH x3, 0(x1)
        run_fault_test(
            "Misaligned LH",
            32'h00009183, 3'b011
        );

        // Test 4: SW x2, 0(x1)
        run_fault_test(
            "Misaligned SW",
            32'h0020A023, 3'b011
        );

        // Test 5: SH x2, 0(x1)
        run_fault_test(
            "Misaligned SH",
            32'h00209023, 3'b011
        );

        // Test 6: JAL x3, +2
        run_fault_test(
            "Misaligned JAL",
            32'h002001EF, 3'b010
        );

        // Test 7: JALR x3, 2(x1)
        // Target = (1 + 2) & ~1 = 2
        run_fault_test(
            "Misaligned JALR",
            32'h002081E7, 3'b010
        );

        // Test 8: BEQ x1, x1, +2
        run_fault_test(
            "Misaligned taken branch",
            32'h00108163, 3'b010
        );

        // Test 9: Not-taken misaligned branch
        $display("");
        $display("TEST: Misaligned not-taken branch");

        prepare_test;

        // BEQ x1, x2, +2
        // Condition is false
        imem[3] = 32'h00208163;

        // ADDI x3, x0, 99
        imem[4] = 32'h06300193;

        repeat (2) @(negedge clk);
        rst = 0;

        repeat (5) @(negedge clk);

        check_value("Processor not halted",
            {31'b0, halted}, 32'd0);

        check_value("No fault",
            {29'b0, fault_code}, 32'd0);

        check_value("Next instruction executed",
            dut.\u_register_file.registers[3] ,
            32'd99);

        check_value("Normal PC progression",
            instr_addr, 32'h00000014);

        // Test 10: Reset after fault
        $display("");
        $display("TEST: Reset recovery");

        run_fault_test(
            "Fault before reset",
            32'hFFFFFFFF, 3'b001
        );

        prepare_test;

        repeat (2) @(negedge clk);

        check_value("Reset clears halt",
            {31'b0, halted}, 32'd0);

        check_value("Reset clears fault",
            {29'b0, fault_code}, 32'd0);

        check_value("Reset clears PC",
            instr_addr, 32'd0);

        rst = 0;

        repeat (3) @(negedge clk);

        check_value("Execution resumes",
            instr_addr, 32'h0000000C);

        check_value("Register write resumes",
            dut.\u_register_file.registers[3] ,
            32'd123);

        $display("");
        $display("==============================");
        $display("EXCEPTION VERIFICATION RESULTS");
        $display("==============================");
        $display("Passed : %0d", passed);
        $display("Failed : %0d", failed);
        $display("Total  : %0d", passed + failed);

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $fatal(1, "EXCEPTION TEST FAILED");

        $finish;

    end

endmodule
