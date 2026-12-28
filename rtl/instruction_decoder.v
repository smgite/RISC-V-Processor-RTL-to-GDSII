module instruction_decoder (

    input  wire [31:0] instr,

    output wire [6:0] opcode,
    output wire [4:0] rd,
    output wire [2:0] funct3,
    output wire [4:0] rs1,
    output wire [4:0] rs2,
    output wire [6:0] funct7

);

    // Instruction opcode
    assign opcode = instr[6:0];

    // Destination register
    assign rd = instr[11:7];

    // Function selection
    assign funct3 = instr[14:12];

    // First source register
    assign rs1 = instr[19:15];

    // Second source register
    assign rs2 = instr[24:20];

    // Extended function selection
    assign funct7 = instr[31:25];

endmodule
