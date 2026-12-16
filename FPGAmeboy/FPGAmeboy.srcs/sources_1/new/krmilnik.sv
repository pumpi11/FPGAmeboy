`timescale 1ns / 1ps
import cpu_pkg::*;
module krmilnik(
        input logic clk,
        input logic rst,
        input logic en_M,
        input logic [7:0] dout,
        output alu_op_e op,
        output logic [2:0] b_opt,
        output logic we8,
        output logic [2:0] sel8,
        output logic we16,
        output logic [2:0] sel16,
        output logic we_f
    );

    typedef enum logic [2:0] {
        WAIT,       // = 0
        FETCH,      // = 1
        LOAD_IR,      // = 2
        EXEC,       // = 3
        LOCKED     // = 4
    } fsm_states;

    fsm_states stanje;
    fsm_states stanje_next;
    logic [2:0] stevec;
    logic [7:0] ir;

    always_ff @(posedge clk) begin
        if(rst) begin
            stanje <= WAIT;
            stevec <= 1;
        end else begin
            case(stanje)
                WAIT: begin // v waitu pocakam da stevec pade do 0 (glej comb), vsak cikel en_M ga zmanjsam
                    if(en_M)begin 
                        stevec <= stevec - 1;
                    end
                end
                FETCH: begin
                    // tukaj dobi bram en takt casa da prebere podatek
                    // u bistvu zaenkrat je se to stanje odvec dokler vedno addr kaze na PC, bo pa potreben takoj ko bomo addr premikali z ukazi kot so recimo ADD A,[HL] kjer se addr prestavi na HL
                end
                LOAD_IR: begin  //naložim ir iz pomnilnika
                    ir <= dout;
                end
                EXEC: begin //naložim K v števec (zaenkrat vedno 1)
                    stevec <= 1; // od trenutnih OP kod so vsi ukazi dolgi en en_M cikel tako da ga kar fiksno zapisem
                end
                LOCKED: begin
                    // ne spreminjam nič
                end
                default:;
            endcase
            stanje <= stanje_next;
        end

        

    end

    always_comb begin
        // privzete vrednosti
        stanje_next = stanje;
        we16 = 0;
        sel16 = 0;
        we8 = 0;
        sel8 = 0;
        op = OP_ADD;
        b_opt = 0;
        we_f = 0;

        case(stanje)
            WAIT: begin
                if(stevec == 0) begin // v waitu cakamo da potece v naprej doloceno stevilo K ciklov en_m signala
                    stanje_next = FETCH;
                end
            end
            FETCH: begin
                stanje_next = LOAD_IR;
            end
            LOAD_IR: begin
                we16 = 1;   // Tukaj povecujemo PC zato rabim odobrit signal
                sel16 = 4;  // zaenkrat fiksno PC
                stanje_next = EXEC;
            end
            EXEC: begin
                sel8 = 7; // zanekrat mesto kamor se pise rezultat vedno A
                op = alu_op_e'(ir[5:3]); // izluščim operacijo ALU
                b_opt = ir[2:0]; // izluščim izbiro drugega operanda

                if(ir[7:6] == 2'b10) begin // edini trenutni blok
                        if(b_opt != 3'd6)begin // če je rrr = 6 pomeni da je izbran [HL], kar ni register in bo potrebno branje iz pomnilnika
                            if(op != OP_CP) begin
                                we8 = 1; //pustimo shranjevanje rezultata na A z izjemo ukaza CP ki tega ne sme 
                            end
                            we_f = 1;
                            stanje_next = WAIT;
                        end else begin
                            //tule bo handling za branje iz [HL] ker tega se nimam bom procesor v primeru takega ukaza zaklenil
                            stanje_next = LOCKED;
                        end
                end else if (ir == 0)begin 
                        // ce je op koda 0x00 ne naredi nič
                        stanje_next = WAIT;
                end else begin
                        //če ne poznam op kode zakleni procesor
                        stanje_next = LOCKED;
                end
            end
            LOCKED: begin
                stanje_next = LOCKED; // ciklamo
            end
            default:;
            
        endcase
    end



endmodule
