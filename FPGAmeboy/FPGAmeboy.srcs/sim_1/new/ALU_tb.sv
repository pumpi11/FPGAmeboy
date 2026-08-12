`timescale 1ns / 1ps
import cpu_pkg::*;



module ALU_tb;

    alu_op_e op;
    logic [7:0] a;
    logic [7:0] b;
    logic carry_in;
    logic [7:0] result;
    logic [3:0] flags;

    ALU dut (
        .op(op),
        .a(a),
        .b(b),
        .carry_in(carry_in),
        .result(result),
        .flags(flags)
    );

    task automatic check(
        input alu_op_e op_i,
        input logic [7:0] a_i, b_i,
        input logic carry_in_i,
        input logic [7:0] exp_res,
        input logic [3:0] exp_flags);
        op = op_i; a = a_i; b = b_i; carry_in = carry_in_i;
        #1;
        if (result !== exp_res) $error("%s: rezultat=%02h (pricakovan %02h)", op_i.name(), result, exp_res); 
        if (flags !== exp_flags) $error("%s: zastavice=%04b (pricakovane %04b)", op_i.name(), flags, exp_flags);
    endtask

    initial begin
        
        check(OP_ADD, 8'h05, 8'h03, 1'b0, 8'h08, 4'b0000); // navaden add
        check(OP_ADD, 8'h0F, 8'h01, 1'b0, 8'h10, 4'b0010); // add s pricakovano half-carry zastavico 
        check(OP_ADD, 8'hFF, 8'h01, 1'b0, 8'h00, 4'b1011); // add s pricakovanimi vsemi tremi zastavicami 
        check(OP_ADC, 8'h0E, 8'h01, 1'b1, 8'h10, 4'b0010); // add carry z h zastavico
        check(OP_SUB, 8'h05, 8'h05, 1'b0, 8'h00, 4'b1100); // sub z zero zastavico
        check(OP_SUB, 8'h00, 8'h01, 1'b0, 8'hFF, 4'b0111); // sub z pricakovanim prelivom
        check(OP_SBC, 8'h11, 8'h01, 1'b1, 8'h0F, 4'b0110); // subc s pričakovano half carry zastavico
        check(OP_CP,  8'h00, 8'h01, 1'b0, 8'hFF, 4'b0111); // ididentično sub testu rezultat je u bistvu nepomemben
        check(OP_AND, 8'hF0, 8'h0F, 1'b0, 8'h00, 4'b1010); // and z zero zastavico
        check(OP_XOR, 8'hFF, 8'h0F, 1'b0, 8'hF0, 4'b0000); // xor brez zastavic
        check(OP_OR,  8'hF0, 8'h0F, 1'b0, 8'hFF, 4'b0000); // or brez zastavic
        
        $display("Simulacija se je izvedla do konca.");
        $finish;
    end
endmodule
