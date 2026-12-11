`timescale 1ns / 1ps
module pomnilnik #(
        parameter string DATOTEKA = "spomin.mem"
    )(
        input logic clk,
        input logic we,
        input logic [15:0] addr,
        input logic [7:0] din,
        output logic [7:0] dout
    );

    
    // deklaracija BRAMa. [7:0] ker je vsaka beseda 8 bitov, [0:(1 << 16) - 1] pa ker je 2^16 naslovov
    logic [7:0] bram [0:(1 << 16) - 1];
    
    // nalaganje vsebine mem datoteke v BRAM
    initial $readmemh(DATOTEKA, bram);

    always_ff @(posedge clk) begin
        // ob visokem we podatkovni vhod spravimo v BRAM, kamor kaže addr
        if(we)begin
            bram[addr] <= din;
        end
        // sinhrono posodabljamo vrednost na podatkovnem izhodu
        dout <= bram[addr];

    end
endmodule
