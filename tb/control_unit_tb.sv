
`timescale 1ns/1ps

module control_unit_tb;

    reg [6:0] opcode;
    reg [2:0] funct3;
    reg [6:0] funct7;

    wire reg_write;
    wire [3:0] alu_control;
    wire [1:0] alu_src_a;
    wire alu_src_b;
    wire [2:0] imm_sel;
    wire mem_read;
    wire mem_write;
    wire [1:0] wb_sel;
    wire branch;
    wire jump;
    wire jalr;
    wire illegal_instr;

    integer passed = 0;
    integer failed = 0;
    integer valid_count = 0;
    integer invalid_count = 0;

    integer op, f3, f7;

    reg [18:0] expected;
    wire [18:0] actual;

    control_unit dut (
        .opcode(opcode),
        .funct3(funct3),
        .funct7(funct7),
        .reg_write(reg_write),
        .alu_control(alu_control),
        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),
        .imm_sel(imm_sel),
        .mem_read(mem_read),
        .mem_write(mem_write),
        .wb_sel(wb_sel),
        .branch(branch),
        .jump(jump),
        .jalr(jalr),
        .illegal_instr(illegal_instr)
    );

    assign actual = {
        reg_write,
        alu_control,
        alu_src_a,
        alu_src_b,
        imm_sel,
        mem_read,
        mem_write,
        wb_sel,
        branch,
        jump,
        jalr,
        illegal_instr
    };

    // Pack all expected control signals
    function automatic [18:0] pack_controls(
        input rw,
        input [3:0] alu,
        input [1:0] src_a,
        input src_b,
        input [2:0] imm,
        input mr,
        input mw,
        input [1:0] wb,
        input br,
        input j,
        input jr,
        input ill
    );
        begin
            pack_controls = {
                rw, alu, src_a, src_b,
                imm, mr, mw, wb,
                br, j, jr, ill
            };
        end
    endfunction

    // Independent reference model
    function automatic [18:0] reference_model(
        input [6:0] o,
        input [2:0] f,
        input [6:0] g
    );

        reg valid;
        reg [3:0] alu;

        begin

            valid = 0;
            alu = 0;

            // Default: illegal instruction
            reference_model = 19'd1;

            case (o)

                // R-type
                7'h33: begin

                    case ({g,f})
                        10'h000: begin valid=1; alu=0; end
                        10'h100: begin valid=1; alu=1; end
                        10'h007: begin valid=1; alu=2; end
                        10'h006: begin valid=1; alu=3; end
                        10'h004: begin valid=1; alu=4; end
                        10'h001: begin valid=1; alu=5; end
                        10'h005: begin valid=1; alu=6; end
                        10'h105: begin valid=1; alu=7; end
                        10'h002: begin valid=1; alu=8; end
                        10'h003: begin valid=1; alu=9; end
                        default: valid=0;
                    endcase

                    if (valid)
                        reference_model = pack_controls(
                            1,alu,0,0,0,0,0,0,0,0,0,0
                        );
                end

                // I-type arithmetic
                7'h13: begin

                    valid = 1;

                    case (f)
                        0: alu=0;
                        2: alu=8;
                        3: alu=9;
                        4: alu=4;
                        6: alu=3;
                        7: alu=2;

                        1: begin
                            alu=5;
                            valid=(g==7'h00);
                        end

                        5: begin
                            valid=(g==7'h00 ||
                                   g==7'h20);

                            alu=(g==7'h20) ? 7 : 6;
                        end

                        default: valid=0;
                    endcase

                    if (valid)
                        reference_model = pack_controls(
                            1,alu,0,1,0,0,0,0,0,0,0,0
                        );
                end

                // Loads
                7'h03: begin
                    if (f==0 || f==1 || f==2 ||
                        f==4 || f==5)

                        reference_model = pack_controls(
                            1,0,0,1,0,1,0,1,0,0,0,0
                        );
                end

                // Stores
                7'h23: begin
                    if (f==0 || f==1 || f==2)

                        reference_model = pack_controls(
                            0,0,0,1,1,0,1,0,0,0,0,0
                        );
                end

                // Branches
                7'h63: begin

                    valid = 1;

                    case (f)
                        0,1: alu=1;
                        4,5: alu=8;
                        6,7: alu=9;
                        default: valid=0;
                    endcase

                    if (valid)
                        reference_model = pack_controls(
                            0,alu,0,0,2,0,0,0,1,0,0,0
                        );
                end

                // JAL
                7'h6F:
                    reference_model = pack_controls(
                        1,0,1,1,4,0,0,2,0,1,0,0
                    );

                // JALR
                7'h67:
                    if (f==0)
                        reference_model = pack_controls(
                            1,0,0,1,0,0,0,2,0,1,1,0
                        );

                // LUI
                7'h37:
                    reference_model = pack_controls(
                        1,0,2,1,3,0,0,0,0,0,0,0
                    );

                // AUIPC
                7'h17:
                    reference_model = pack_controls(
                        1,0,1,1,3,0,0,0,0,0,0,0
                    );

                default:
                    reference_model = 19'd1;

            endcase
        end
    endfunction

    // Self-checking test task
    task automatic check_instruction(
        input [6:0] o,
        input [2:0] f,
        input [6:0] g
    );

        begin

            opcode = o;
            funct3 = f;
            funct7 = g;

            expected = reference_model(o,f,g);

            #10;

            if (expected[0])
                invalid_count = invalid_count + 1;
            else
                valid_count = valid_count + 1;

            if (actual === expected) begin
                passed = passed + 1;
            end
            else begin
                failed = failed + 1;

                if (failed <= 20) begin
                    $display(
                        "FAIL: opcode=%h funct3=%h funct7=%h",
                        opcode,funct3,funct7
                    );

                    $display(
                        "Expected=%h Actual=%h",
                        expected,actual
                    );
                end
            end
        end
    endtask

    initial begin

        $dumpfile("simulation/control_unit.vcd");
        $dumpvars(0,control_unit_tb);

        // Directed tests for waveform analysis

        // R-type: 10 instructions
        check_instruction(7'h33,0,7'h00);
        check_instruction(7'h33,0,7'h20);
        check_instruction(7'h33,7,7'h00);
        check_instruction(7'h33,6,7'h00);
        check_instruction(7'h33,4,7'h00);
        check_instruction(7'h33,1,7'h00);
        check_instruction(7'h33,5,7'h00);
        check_instruction(7'h33,5,7'h20);
        check_instruction(7'h33,2,7'h00);
        check_instruction(7'h33,3,7'h00);

        // I-type: 9 instructions
        check_instruction(7'h13,0,7'h7F);
        check_instruction(7'h13,7,7'h00);
        check_instruction(7'h13,6,7'h00);
        check_instruction(7'h13,4,7'h00);
        check_instruction(7'h13,1,7'h00);
        check_instruction(7'h13,5,7'h00);
        check_instruction(7'h13,5,7'h20);
        check_instruction(7'h13,2,7'h00);
        check_instruction(7'h13,3,7'h00);

        // Loads: 5 instructions
        check_instruction(7'h03,0,0);
        check_instruction(7'h03,1,0);
        check_instruction(7'h03,2,0);
        check_instruction(7'h03,4,0);
        check_instruction(7'h03,5,0);

        // Stores: 3 instructions
        check_instruction(7'h23,0,0);
        check_instruction(7'h23,1,0);
        check_instruction(7'h23,2,0);

        // Branches: 6 instructions
        check_instruction(7'h63,0,0);
        check_instruction(7'h63,1,0);
        check_instruction(7'h63,4,0);
        check_instruction(7'h63,5,0);
        check_instruction(7'h63,6,0);
        check_instruction(7'h63,7,0);

        // Jump instructions
        check_instruction(7'h6F,0,0);
        check_instruction(7'h67,0,0);

        // Upper immediate instructions
        check_instruction(7'h37,0,0);
        check_instruction(7'h17,0,0);

        // Invalid or unsupported instructions
        check_instruction(7'h33,0,7'h01);
        check_instruction(7'h33,7,7'h20);
        check_instruction(7'h13,1,7'h20);
        check_instruction(7'h03,7,0);
        check_instruction(7'h23,4,0);
        check_instruction(7'h63,2,0);
        check_instruction(7'h67,1,0);
        check_instruction(7'h7F,0,0);
        check_instruction(7'h73,0,0);
        check_instruction(7'h0F,0,0);

        $display("============================");
        $display("DIRECTED TEST RESULTS");
        $display("============================");
        $display("Passed : %0d",passed);
        $display("Failed : %0d",failed);

        // Stop waveform recording to avoid
        // unnecessarily large VCD files.
        $dumpoff;

        // Exhaustive verification
        for (op=0; op<128; op=op+1)
            for (f3=0; f3<8; f3=f3+1)
                for (f7=0; f7<128; f7=f7+1)
                    check_instruction(op,f3,f7);

        $display("");
        $display("============================");
        $display("CONTROL UNIT TEST RESULTS");
        $display("============================");
        $display("Valid inputs   : %0d",valid_count);
        $display("Invalid inputs : %0d",invalid_count);
        $display("Passed         : %0d",passed);
        $display("Failed         : %0d",failed);
        $display("Total          : %0d",passed+failed);

        if (failed == 0)
            $display("ALL TESTS PASSED");
        else
            $fatal(1,"VERIFICATION FAILED");

        $finish;

    end

endmodule
