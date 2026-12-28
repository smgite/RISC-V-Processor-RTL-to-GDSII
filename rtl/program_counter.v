
module program_counter (
    input wire clk,
    input wire rst,
    input wire stall,
    input wire redirect,
    input wire [31:0] target_addr,

    output reg [31:0] pc,
    output wire [31:0] pc_plus4
);

    // Calculate next sequential address
    assign pc_plus4 = pc + 32'd4;

    // Update Program Counter
    always @(posedge clk) begin
        if (rst)
            pc <= 32'h00000000;

        else if (redirect)
            pc <= target_addr;

        else if (stall)
            pc <= pc;

        else
            pc <= pc_plus4;
    end

endmodule
