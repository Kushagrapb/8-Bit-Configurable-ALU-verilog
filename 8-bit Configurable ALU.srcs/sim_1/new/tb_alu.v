`timescale 1ns/1ps

module tb_alu;

    reg        clk, rst_n;
    reg  [7:0] ui_in;
    reg  [7:0] uio_in;
    wire [7:0] uo_out;
    wire [7:0] uio_out;
    wire [7:0] uio_oe;

    bit8_alu uut (
        .clk(clk),
        .rst_n(rst_n),
        .ena(1'b1),
        .ui_in(ui_in),
        .uo_out(uo_out),
        .uio_in(uio_in),
        .uio_out(uio_out),
        .uio_oe(uio_oe)
    );

    always #5 clk = ~clk;

    task apply_op;
        input [7:0] a;
        input [3:0] b_upper;
        input [3:0] op;
        begin
            ui_in  = a;
            uio_in = {b_upper, op};
            #10;
            $display("A=0x%02X B=0x%02X Op=%b | Result=0x%02X | OV=%b CY=%b ZR=%b NG=%b",
                a, {b_upper, 4'b0}, op,
                uo_out,
                uio_out[3], uio_out[2],
                uio_out[1], uio_out[0]);
        end
    endtask

    initial begin
        $dumpfile("alu.vcd");
        $dumpvars(0, tb_alu);

        clk   = 0;
        rst_n = 0;
        ui_in  = 8'h00;
        uio_in = 8'h00;

        #20 rst_n = 1;

        $display("=== ALU Simulation Start ===");

        apply_op(8'h0F, 4'h1, 4'b0000); // ADD  0x0F + 0x10 = 0x1F
        apply_op(8'hFF, 4'h0, 4'b0000); // ADD  0xFF + 0x00, Carry
        apply_op(8'h20, 4'h1, 4'b0001); // SUB  0x20 - 0x10 = 0x10
        apply_op(8'hFF, 4'hF, 4'b0010); // AND  0xFF & 0xF0 = 0xF0
        apply_op(8'h0F, 4'hF, 4'b0011); // OR   0x0F | 0xF0 = 0xFF
        apply_op(8'hFF, 4'hF, 4'b0100); // XOR  0xFF ^ 0xF0 = 0x0F
        apply_op(8'hAA, 4'h0, 4'b0101); // NOT  ~0xAA = 0x55
        apply_op(8'h01, 4'h0, 4'b0110); // SHL  0x01 << 1 = 0x02
        apply_op(8'h80, 4'h0, 4'b0111); // SHR  0x80 >> 1 = 0x40
        apply_op(8'hFF, 4'h0, 4'b1000); // INC  0xFF + 1 = 0x00
        apply_op(8'h00, 4'h0, 4'b1001); // DEC  0x00 - 1 = 0xFF
        apply_op(8'hAB, 4'h0, 4'b1010); // PASS 0xAB

        $display("=== Simulation Complete ===");
        #20 $finish;
    end

endmodule