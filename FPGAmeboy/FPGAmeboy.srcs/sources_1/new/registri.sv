`timescale 1ns / 1ps
module registri(
    input logic clk,              // ura
    input logic rst,              // reset signal
    input logic we8,              // signal write enable za 8 bitno pisanje
    input logic [2:0] sel8,       // signal select 8 izbira na kateri 8 bitni register bomo pisali
    input logic [7:0] wd8,        // 8 bitni write data nosi vrednost ki se bo zapisala na izbrani register
    input logic we16,             // signal write enable za 16 bitno pisanje
    input logic [2:0] sel16,      // signal select 16 izbira na kateri par 8 bitnih registrov (oz. PC, SP) bomo pisali (BC/DE/HL/SP/PC/AF)
    input logic [15:0] wd16,      // 16 bitni write data nosi vrednost ki se bo zapisala na izbrani par registrov
    input logic we_f,             // refister F bo imel posebaj kanal za pisanje (zastavice)
    input logic [3:0] wd_f,        
    output logic [7:0] A,         // 8 bitni outputi osnovnih registrov
    output logic [7:0] B,
    output logic [7:0] C,
    output logic [7:0] D,
    output logic [7:0] E,
    output logic [7:0] F,
    output logic [7:0] H,
    output logic [7:0] L,
    output logic [15:0] SP,       // 16 bitna outputa stack pointerja in program counterja
    output logic [15:0] PC
    );
    
    
    
    always_ff @(posedge clk) begin
        if (rst) begin // https://gbdev.io/pandocs/Power_Up_Sequence.html?highlight=power%20up#cpu-registers
            A <= 8'h01;
            F <= 8'hB0;
            B <= 8'h00;
            C <= 8'h13;
            D <= 8'h00;
            E <= 8'hD8;
            H <= 8'h01;
            L <= 8'h4D;
            PC <= 16'h0100;
            SP <= 16'hFFFE;
        end else begin 
            if (we8) begin
                case(sel8) //ni po abecednem vrstnem redu ampak sledi vzorcu op kode da bo majn prevajanja
                    3'd0: B <= wd8;
                    3'd1: C <= wd8;
                    3'd2: D <= wd8;
                    3'd3: E <= wd8;
                    3'd4: H <= wd8;
                    3'd5: L <= wd8;
                    3'd6: ; // [HL] -> v pomnilniku
                    3'd7: A <= wd8;
                endcase
            end else if (we16) begin
                case(sel16)//BC/DE/HL/SP/PC/AF
                    3'd0: {B,C} <= wd16;
                    3'd1: {D,E} <= wd16;
                    3'd2: {H,L} <= wd16;
                    3'd3: SP <= wd16;
                    3'd4: PC <= wd16;
                    3'd5: {A,F} <= wd16;
                endcase
            end
        
            if (we_f) begin // posodobitev zastavic tece mimo sel8/16
                F <= {wd_f, 4'b0000};
            end
        end
    end
    
endmodule
