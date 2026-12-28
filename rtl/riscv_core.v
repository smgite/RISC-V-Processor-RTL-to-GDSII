module riscv_core (

    input wire clk,
    input wire rst,

    // Instruction memory interface
    input wire [31:0] instr,
    output wire [31:0] instr_addr,

    // Data memory interface
    input wire [31:0] mem_rdata,
    output wire [31:0] mem_addr,
    output wire [31:0] mem_wdata,
    output wire [3:0] mem_wstrb,
    output wire mem_req,
    output wire mem_we,

    // Processor status
    output reg halted,
    output reg [2:0] fault_code

);

    // =====================================
    // Program counter signals
    // =====================================

    wire [31:0] pc;
    wire [31:0] pc_plus4;
    wire [31:0] target_addr;

    wire redirect;
    wire pc_stall;
    wire pc_redirect;

    // =====================================
    // Instruction decoder signals
    // =====================================

    wire [6:0] opcode;
    wire [4:0] rd;
    wire [4:0] rs1;
    wire [4:0] rs2;
    wire [2:0] funct3;
    wire [6:0] funct7;

    // =====================================
    // Control unit signals
    // =====================================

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

    // =====================================
    // Datapath signals
    // =====================================

    wire [31:0] rs1_data;
    wire [31:0] rs2_data;

    wire [31:0] imm;

    wire [31:0] alu_a;
    wire [31:0] alu_b;
    wire [31:0] alu_result;
    wire alu_zero;

    wire branch_taken;

    wire [31:0] load_data;
    wire [31:0] wb_data;

    // =====================================
    // Raw memory interface signals
    // =====================================

    wire [31:0] raw_mem_addr;
    wire [31:0] raw_mem_wdata;
    wire [3:0] raw_mem_wstrb;
    wire raw_mem_req;

    // =====================================
    // Fault detection signals
    // =====================================

    wire instr_misaligned;
    wire data_misaligned;
    wire illegal_access;

    wire fault_now;
    wire execute_enable;
    wire rf_we;

    reg [2:0] current_fault;

    // Fault codes
    localparam FAULT_NONE       = 3'b000;
    localparam FAULT_ILLEGAL    = 3'b001;
    localparam FAULT_INSTR_MIS  = 3'b010;
    localparam FAULT_DATA_MIS   = 3'b011;
    localparam FAULT_ACCESS     = 3'b100;

    // =====================================
    // Module 1: Program Counter
    // =====================================

    program_counter u_pc (
        .clk(clk),
        .rst(rst),
        .stall(pc_stall),
        .redirect(pc_redirect),
        .target_addr(target_addr),
        .pc(pc),
        .pc_plus4(pc_plus4)
    );

    assign instr_addr = pc;

    // =====================================
    // Module 2: Instruction Decoder
    // =====================================

    instruction_decoder u_decoder (
        .instr(instr),
        .opcode(opcode),
        .rd(rd),
        .funct3(funct3),
        .rs1(rs1),
        .rs2(rs2),
        .funct7(funct7)
    );

    // =====================================
    // Module 3: Control Unit
    // =====================================

    control_unit u_control (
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

    // =====================================
    // Module 4: Register File
    // =====================================

    register_file u_register_file (
        .clk(clk),
        .we(rf_we),

        .rs1(rs1),
        .rs2(rs2),
        .rd(rd),

        .wd(wb_data),

        .rd1(rs1_data),
        .rd2(rs2_data)
    );

    // =====================================
    // Module 5: Immediate Generator
    // =====================================

    immediate_generator u_immediate (
        .instr(instr),
        .imm_sel(imm_sel),
        .imm(imm)
    );

    // =====================================
    // Module 6: ALU Operand Selection
    // =====================================

    alu_operand_select u_operand_select (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .pc(pc),
        .imm(imm),

        .alu_src_a(alu_src_a),
        .alu_src_b(alu_src_b),

        .alu_a(alu_a),
        .alu_b(alu_b)
    );

    // =====================================
    // Module 7: Arithmetic Logic Unit
    // =====================================

    alu u_alu (
        .a(alu_a),
        .b(alu_b),
        .alu_control(alu_control),
        .result(alu_result),
        .zero(alu_zero)
    );

    // =====================================
    // Module 8: Branch Decision Unit
    // =====================================

    branch_decision_unit u_branch (
        .rs1_data(rs1_data),
        .rs2_data(rs2_data),
        .funct3(funct3),
        .branch(branch),
        .branch_taken(branch_taken)
    );

    // =====================================
    // Module 9: Next-PC Unit
    // =====================================

    next_pc_unit u_next_pc (
        .pc(pc),
        .imm(imm),
        .rs1_data(rs1_data),

        .branch_taken(branch_taken),
        .jump(jump),
        .jalr(jalr),

        .target_addr(target_addr),
        .redirect(redirect),
        .instr_misaligned(instr_misaligned)
    );

    // =====================================
    // Module 10: Load/Store Unit
    // =====================================

    load_store_unit u_lsu (
        .addr(alu_result),
        .rs2_data(rs2_data),
        .mem_rdata(mem_rdata),

        .funct3(funct3),
        .mem_read(mem_read),
        .mem_write(mem_write),

        .mem_addr(raw_mem_addr),
        .mem_wdata(raw_mem_wdata),
        .mem_wstrb(raw_mem_wstrb),

        .load_data(load_data),

        .mem_req(raw_mem_req),
        .misaligned(data_misaligned),
        .illegal_access(illegal_access)
    );

    // =====================================
    // Module 11: Writeback Multiplexer
    // =====================================

    writeback_mux u_writeback (
        .alu_result(alu_result),
        .load_data(load_data),
        .pc_plus4(pc_plus4),

        .wb_sel(wb_sel),
        .wb_data(wb_data)
    );

    // =====================================
    // Fault detection and priority
    // =====================================

    always @(*) begin

        current_fault = FAULT_NONE;

        if (illegal_instr)
            current_fault = FAULT_ILLEGAL;

        else if (instr_misaligned)
            current_fault = FAULT_INSTR_MIS;

        else if ((mem_read || mem_write) &&
                 data_misaligned)
            current_fault = FAULT_DATA_MIS;

        else if ((mem_read || mem_write) &&
                 illegal_access)
            current_fault = FAULT_ACCESS;

    end

    assign fault_now =
        (current_fault != FAULT_NONE);

    // =====================================
    // Execution permission
    // =====================================

    assign execute_enable =
        !rst && !halted && !fault_now;

    // Register write protection
    assign rf_we =
        reg_write && execute_enable;

    // Program counter protection
    assign pc_stall =
        halted || fault_now;

    assign pc_redirect =
        redirect && execute_enable;

    // =====================================
    // External memory interface
    // =====================================

    assign mem_addr = raw_mem_addr;

    assign mem_wdata = raw_mem_wdata;

    assign mem_req =
        raw_mem_req && execute_enable;

    assign mem_we =
        mem_req && mem_write;

    assign mem_wstrb =
        mem_we ? raw_mem_wstrb : 4'b0000;

    // =====================================
    // Sticky processor halt
    // =====================================

    always @(posedge clk) begin

        if (rst) begin

            halted <= 1'b0;
            fault_code <= FAULT_NONE;

        end

        else if (!halted && fault_now) begin

            halted <= 1'b1;
            fault_code <= current_fault;

        end

    end

endmodule
