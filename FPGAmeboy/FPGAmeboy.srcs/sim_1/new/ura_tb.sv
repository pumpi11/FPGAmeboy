`timescale 1ns / 1ps

module ura_tb;
    logic clk, rst;
    logic en_M;

    ura dut(
        .clk(clk),
        .rst(rst),
        .en_M(en_M)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        // reset vrednosti
        rst = 1;
        #10
        rst = 0;

        // testiram ali je pulz en takt širok
        
        //po polovici takta mora biti pulz = 1
        @(posedge en_M); // počakam na dvig en_M
        @(negedge clk);  // počakam polovico takta
        if(en_M !== 1) $error("Po polovici takta en_M ni aktiven"); //preverim ce je en_M aktiven

        // po taktu in pol (polovica zraven ker če bi preverjali takoj po enem se en_M še ne bi sprostil
        // ker je prav ta posedge ta ki ga bo sprostil)
        @(negedge clk); 
        if(en_M !== 0) $error("en_M je daljsi od enega takta"); //preverim ce je en_M po taktu in pol enak 0, če ni, je v tem primeru en_M predolg

        $display("Simulacija se je izvedla do konca.");
        $finish;
    end

    initial begin
        #1_000_000
        $fatal(1, "Simulacija je obvisela");
    end
endmodule
