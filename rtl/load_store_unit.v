module load_store_unit (
    input wire [31:0] addr,
    input wire [31:0] rs2_data,
    input wire [31:0] mem_rdata,

    input wire [2:0] funct3,
    input wire mem_read,
    input wire mem_write,

    output wire [31:0] mem_addr,
    output reg [31:0] mem_wdata,
    output reg [3:0] mem_wstrb,
    output reg [31:0] load_data,

    output reg mem_req,
    output reg misaligned,
    output reg illegal_access
);

    wire [1:0] byte_offset;
    wire [31:0] shifted_rdata;

    assign byte_offset = addr[1:0];

    // Word-aligned memory address
    assign mem_addr = {addr[31:2], 2'b00};

    // Move selected byte or halfword to LSB
    assign shifted_rdata =
        mem_rdata >> {byte_offset, 3'b000};

    always @(*) begin

        // Default values prevent latch inference
        mem_wdata      = 32'b0;
        mem_wstrb      = 4'b0000;
        load_data      = 32'b0;
        mem_req        = 1'b0;
        misaligned     = 1'b0;
        illegal_access = 1'b0;

        // Simultaneous read and write is invalid
        if (mem_read && mem_write) begin

            illegal_access = 1'b1;

        end

        // LOAD INSTRUCTIONS
        else if (mem_read) begin

            case (funct3)

                // LB: Load signed byte
                3'b000: begin
                    load_data = {
                        {24{shifted_rdata[7]}},
                        shifted_rdata[7:0]
                    };
                end

                // LH: Load signed halfword
                3'b001: begin
                    if (addr[0])
                        misaligned = 1'b1;
                    else
                        load_data = {
                            {16{shifted_rdata[15]}},
                            shifted_rdata[15:0]
                        };
                end

                // LW: Load word
                3'b010: begin
                    if (byte_offset != 2'b00)
                        misaligned = 1'b1;
                    else
                        load_data = mem_rdata;
                end

                // LBU: Load unsigned byte
                3'b100: begin
                    load_data = {
                        24'b0,
                        shifted_rdata[7:0]
                    };
                end

                // LHU: Load unsigned halfword
                3'b101: begin
                    if (addr[0])
                        misaligned = 1'b1;
                    else
                        load_data = {
                            16'b0,
                            shifted_rdata[15:0]
                        };
                end

                default:
                    illegal_access = 1'b1;

            endcase

        end

        // STORE INSTRUCTIONS
        else if (mem_write) begin

            case (funct3)

                // SB: Store byte
                3'b000: begin
                    mem_wstrb =
                        4'b0001 << byte_offset;

                    mem_wdata =
                        {24'b0, rs2_data[7:0]}
                        << {byte_offset, 3'b000};
                end

                // SH: Store halfword
                3'b001: begin
                    if (addr[0])
                        misaligned = 1'b1;
                    else begin
                        mem_wstrb =
                            4'b0011 << byte_offset;

                        mem_wdata =
                            {16'b0, rs2_data[15:0]}
                            << {byte_offset, 3'b000};
                    end
                end

                // SW: Store word
                3'b010: begin
                    if (byte_offset != 2'b00)
                        misaligned = 1'b1;
                    else begin
                        mem_wstrb = 4'b1111;
                        mem_wdata = rs2_data;
                    end
                end

                default:
                    illegal_access = 1'b1;

            endcase

        end

        // Generate valid memory request
        mem_req = (mem_read || mem_write)
                  && !misaligned
                  && !illegal_access;

    end

endmodule
