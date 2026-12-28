
`timescale 1ns/1ps

module load_store_unit_tb;

    reg [31:0] addr;
    reg [31:0] rs2_data;
    reg [31:0] mem_rdata;

    reg [2:0] funct3;
    reg mem_read;
    reg mem_write;

    wire [31:0] mem_addr;
    wire [31:0] mem_wdata;
    wire [3:0] mem_wstrb;
    wire [31:0] load_data;

    wire mem_req;
    wire misaligned;
    wire illegal_access;

    integer passed = 0;
    integer failed = 0;

    integer i, j, k;

    reg [31:0] random_addr;
    reg [31:0] random_data;
    reg [31:0] random_mem;

    // Device Under Test
    load_store_unit dut (
        .addr(addr),
        .rs2_data(rs2_data),
        .mem_rdata(mem_rdata),
        .funct3(funct3),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .mem_addr(mem_addr),
        .mem_wdata(mem_wdata),
        .mem_wstrb(mem_wstrb),
        .load_data(load_data),
        .mem_req(mem_req),
        .misaligned(misaligned),
        .illegal_access(illegal_access)
    );

    // Expected outputs
    reg [31:0] exp_addr;
    reg [31:0] exp_wdata;
    reg [3:0] exp_wstrb;
    reg [31:0] exp_load;
    reg exp_req;
    reg exp_misaligned;
    reg exp_illegal;

    // Self-checking reference model
    task automatic check_access (
        input [31:0] test_addr,
        input [31:0] test_store,
        input [31:0] test_memory,
        input [2:0] test_funct3,
        input test_read,
        input test_write
    );

        integer offset;
        integer width_bytes;
        integer lane;

        reg signed_load;
        reg [7:0] selected_byte;
        reg [15:0] selected_half;

        begin

            addr      = test_addr;
            rs2_data  = test_store;
            mem_rdata = test_memory;
            funct3    = test_funct3;
            mem_read  = test_read;
            mem_write = test_write;

            offset = test_addr % 4;

            exp_addr = test_addr - offset;

            exp_wdata      = 0;
            exp_wstrb      = 0;
            exp_load       = 0;
            exp_req        = 0;
            exp_misaligned = 0;
            exp_illegal    = 0;

            width_bytes = 0;
            signed_load = 0;

            // Invalid simultaneous operation
            if (test_read && test_write)
                exp_illegal = 1;

            else if (test_read) begin

                case (test_funct3)

                    3'b000: begin
                        width_bytes = 1;
                        signed_load = 1;
                    end

                    3'b001: begin
                        width_bytes = 2;
                        signed_load = 1;
                    end

                    3'b010:
                        width_bytes = 4;

                    3'b100:
                        width_bytes = 1;

                    3'b101:
                        width_bytes = 2;

                    default:
                        exp_illegal = 1;

                endcase

            end

            else if (test_write) begin

                case (test_funct3)

                    3'b000: width_bytes = 1;
                    3'b001: width_bytes = 2;
                    3'b010: width_bytes = 4;

                    default:
                        exp_illegal = 1;

                endcase

            end

            // Independent alignment check
            if (width_bytes != 0 &&
                !exp_illegal) begin

                if ((offset % width_bytes) != 0)
                    exp_misaligned = 1;

                else begin

                    exp_req = 1;

                    // Expected load result
                    if (test_read) begin

                        case (width_bytes)

                            1: begin
                                selected_byte =
                                    test_memory[offset*8 +: 8];

                                if (signed_load)
                                    exp_load =
                                        $signed(selected_byte);
                                else
                                    exp_load = selected_byte;
                            end

                            2: begin
                                selected_half =
                                    test_memory[offset*8 +: 16];

                                if (signed_load)
                                    exp_load =
                                        $signed(selected_half);
                                else
                                    exp_load = selected_half;
                            end

                            4:
                                exp_load = test_memory;

                        endcase

                    end

                    // Expected store result
                    if (test_write) begin

                        for (lane = 0;
                             lane < width_bytes;
                             lane = lane + 1) begin

                            exp_wstrb[offset + lane] = 1'b1;

                            exp_wdata[
                                (offset + lane)*8 +: 8
                            ] = test_store[lane*8 +: 8];

                        end

                    end

                end

            end

            // Allow combinational logic to settle
            #10;

            // Compare all seven output signals
            if (
                mem_addr       === exp_addr       &&
                mem_wdata      === exp_wdata      &&
                mem_wstrb      === exp_wstrb      &&
                load_data      === exp_load       &&
                mem_req        === exp_req        &&
                misaligned     === exp_misaligned &&
                illegal_access === exp_illegal
            ) begin

                passed = passed + 1;

                $display(
                    "PASS %0d: addr=%h funct3=%b R=%b W=%b",
                    passed, addr, funct3,
                    mem_read, mem_write
                );

            end

            else begin

                failed = failed + 1;

                $display("FAIL: addr=%h funct3=%b",
                         addr, funct3);

                $display("Read=%b Write=%b",
                         mem_read, mem_write);

                $display("Address: actual=%h expected=%h",
                         mem_addr, exp_addr);

                $display("Load: actual=%h expected=%h",
                         load_data, exp_load);

                $display("Store: actual=%h expected=%h",
                         mem_wdata, exp_wdata);

                $display("Strobe: actual=%b expected=%b",
                         mem_wstrb, exp_wstrb);

                $display("Request: actual=%b expected=%b",
                         mem_req, exp_req);

                $display("Misaligned: actual=%b expected=%b",
                         misaligned, exp_misaligned);

                $display("Illegal: actual=%b expected=%b",
                         illegal_access, exp_illegal);

            end

        end

    endtask

    initial begin

        $dumpfile("simulation/load_store_unit.vcd");
        $dumpvars(0, load_store_unit_tb);

        // =====================================
        // TEST 1: All funct3 values and offsets
        // =====================================

        for (i = 0; i < 8; i = i + 1) begin

            for (j = 0; j < 4; j = j + 1) begin

                // Load operation
                check_access(
                    32'h00001000 + j,
                    32'hAABBCCDD,
                    32'h80FF7F01,
                    i[2:0],
                    1'b1,
                    1'b0
                );

                // Store operation
                check_access(
                    32'h00001000 + j,
                    32'hAABBCCDD,
                    32'h80FF7F01,
                    i[2:0],
                    1'b0,
                    1'b1
                );

                // Idle condition
                check_access(
                    32'h00001000 + j,
                    32'hAABBCCDD,
                    32'h80FF7F01,
                    i[2:0],
                    1'b0,
                    1'b0
                );

                // Simultaneous read/write
                check_access(
                    32'h00001000 + j,
                    32'hAABBCCDD,
                    32'h80FF7F01,
                    i[2:0],
                    1'b1,
                    1'b1
                );

            end

        end

        // =====================================
        // TEST 2: Boundary data patterns
        // =====================================

        for (i = 0; i < 8; i = i + 1) begin

            for (j = 0; j < 4; j = j + 1) begin

                check_access(
                    32'h00002000 + j,
                    32'hFFFFFFFF,
                    32'hFFFFFFFF,
                    i[2:0], 1, 0
                );

                check_access(
                    32'h00002000 + j,
                    32'h00000000,
                    32'h00000000,
                    i[2:0], 1, 0
                );

                check_access(
                    32'hFFFFFFFC + j,
                    32'h80000000,
                    32'h80000000,
                    i[2:0], 1, 0
                );

                check_access(
                    32'hFFFFFFFC + j,
                    32'hFFFFFFFF,
                    32'h00000000,
                    i[2:0], 0, 1
                );

            end

        end

        // =====================================
        // TEST 3: Randomized verification
        // =====================================

        for (k = 0; k < 100; k = k + 1) begin

            random_addr = $urandom;
            random_data = $urandom;
            random_mem  = $urandom;

            for (i = 0; i < 8; i = i + 1) begin

                check_access(
                    random_addr,
                    random_data,
                    random_mem,
                    i[2:0],
                    1'b1,
                    1'b0
                );

                check_access(
                    random_addr,
                    random_data,
                    random_mem,
                    i[2:0],
                    1'b0,
                    1'b1
                );

            end

        end

        // =====================================
        // FINAL RESULTS
        // =====================================

        $display("");
        $display("==============================");
        $display("LOAD STORE UNIT TEST RESULTS");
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
