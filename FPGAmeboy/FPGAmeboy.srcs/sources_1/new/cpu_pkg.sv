`timescale 1ns / 1ps
package cpu_pkg;
    typedef enum logic [2:0] {
        // začnem s temi, ker so v istem bloku, sledijo nekem logičnem vzorcu in boto enostavno testljivi. Predstavljajo OP kode od 0x80 do 0xBF
        OP_ADD, OP_ADC, OP_SUB, OP_SBC, OP_AND, OP_XOR, OP_OR, OP_CP
    } alu_op_e;
endpackage