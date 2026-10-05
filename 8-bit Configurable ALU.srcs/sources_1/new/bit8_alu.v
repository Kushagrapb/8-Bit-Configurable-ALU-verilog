/*
 * 8-bit Configurable ALU - TinyTapeout Compatible
 */

module bit8_alu (
    input  wire [7:0] ui_in,
    output wire [7:0] uo_out,
    input  wire [7:0] uio_in,
    output wire [7:0] uio_out,
    output wire [7:0] uio_oe,
    input  wire       ena,
    input  wire       clk,
    input  wire       rst_n
);

    wire [7:0] A      = ui_in;
    wire [7:0] B      = {uio_in[7:4], 4'b0000};
    wire [3:0] opcode = uio_in[3:0];

    localparam OP_ADD  = 4'b0000;
    localparam OP_SUB  = 4'b0001;
    localparam OP_AND  = 4'b0010;
    localparam OP_OR   = 4'b0011;
    localparam OP_XOR  = 4'b0100;
    localparam OP_NOT  = 4'b0101;
    localparam OP_SHL  = 4'b0110;
    localparam OP_SHR  = 4'b0111;
    localparam OP_INC  = 4'b1000;
    localparam OP_DEC  = 4'b1001;
    localparam OP_PASS = 4'b1010;

    reg [8:0] result;
    reg       overflow;

    always @(*) begin
        result   = 9'b0;
        overflow = 1'b0;

        case (opcode)
            OP_ADD: begin
                result   = {1'b0, A} + {1'b0, B};
                overflow = (A[7] == B[7]) && (result[7] != A[7]);
            end
            OP_SUB: begin
                result   = {1'b0, A} - {1'b0, B};
                overflow = (A[7] != B[7]) && (result[7] != A[7]);
            end
            OP_AND:  result = {1'b0, A & B};
            OP_OR:   result = {1'b0, A | B};
            OP_XOR:  result = {1'b0, A ^ B};
            OP_NOT:  result = {1'b0, ~A};
            OP_SHL:  result = {A[7], A[6:0], 1'b0};
            OP_SHR:  result = {1'b0, 1'b0, A[7:1]};
            OP_INC:  result = {1'b0, A} + 9'b1;
            OP_DEC:  result = {1'b0, A} - 9'b1;
            OP_PASS: result = {1'b0, A};
            default: begin
                result   = 9'b0;
                overflow = 1'b0;
            end
        endcase
    end

    wire flag_carry    = result[8];
    wire flag_zero     = (result[7:0] == 8'b0);
    wire flag_negative = result[7];
    wire flag_overflow = overflow;

    assign uo_out  = result[7:0];
    assign uio_out = {4'b0000, flag_overflow, flag_carry, flag_zero, flag_negative};
    assign uio_oe  = 8'hFF;

endmodule