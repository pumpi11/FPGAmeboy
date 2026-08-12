`timescale 1ns / 1ps
import cpu_pkg::*;

module ALU(
    input alu_op_e op,              // pove ALU katero operacijo naj izvede
    input logic [7:0] a,            // prvi operand
    input logic [7:0] b,            // drugi operand
    input logic carry_in,           // pri določenih operacijah moramo gledati C zastavico ki jo je postavila prejšnja operacija in ta bo posredovana tukaj
    output logic [7:0] result,      // rezultat
    output logic [3:0] flags        // prikazala bo primerne zastavice (z,n,h,c) trenutne operacije 
    );

    // Pomožne spremenljivke
    logic z, n, h, c;
    logic [8:0] y;
    logic [4:0] hc;

    // ALU je neodvisna od ure in izhodi temeljijo le na vhodih, torej je kombinacijska.
    always_comb begin
        // Privzete vrednosti spremenljivk.
        // Preprečujejo zapah (latch)
        result = 0;
        z = 0;
        n = 0;
        h = 0;
        c = 0;
        y = 0;
        hc = 0;
        flags = 0;

        case(op)
            // sorodne oziroma tiste operacije ki so skoraj popolnoma enake bodo grupirane skupaj
            // vsaka operacija mora nastaviti vse 4 zastavice. Nekatere so izračunane nekatere pa v naprej določene za specifično operacijo
            OP_ADD, OP_ADC: begin // seštevek operandov, pri ADC prištet še C (carry) zastavica
                y = a + b + (op == OP_ADC && carry_in);
                result = y[7:0];
                z = (result == 8'h00);
                n = 0;
                hc = a[3:0] + b[3:0] + (op == OP_ADC && carry_in);
                h = hc[4];
                c = y[8];

            end
            OP_SUB, OP_SBC, OP_CP: begin    //odštevanje operandov, pri SBC je odštet še carry bit.
                // CP primerja bajta in naredi popolnoma enako operacijo kakor SUB le da bo krmilnik rezultat ignoriral in spremljal Z in C zastavico
                y  = a - b - (op == OP_SBC && carry_in);
                result = y[7:0];
                z = (result == 8'h00);
                n = 1;
                hc = a[3:0] - b[3:0] - (op == OP_SBC && carry_in);
                h = hc[4];
                c = y[8];
            end
            OP_AND: begin   // bitovni IN
                result = a & b;
                z = (result == 8'h00);
                n = 0;
                h = 1;
                c = 0;
            end
            OP_XOR: begin   // bitovni XOR (izključni ali)
                result = a ^ b;
                z = (result == 8'h00);
                n = 0;
                h = 0;
                c = 0;
            end
            OP_OR: begin    // bitovni ALI
                result = a | b;
                z = (result == 8'h00);
                n = 0;
                h = 0;
                c = 0;
            end
            default:;
        endcase
        flags={z, n, h, c}; //pomožne spremenljivke slepimo v izhod zastavic
    end

endmodule
