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

        // testiram ali je perioda pulza enaka 96 taktov
        
        @(posedge en_M); // cakam na pulz
        @(negedge clk); // postavim se na negativno fronto pulz je še zmeraj visok, preverim v naslednji vrstici
        if(en_M !== 1) $error("Pulz ni aktiven pol takta po prizigu");
        for (int i = 0; i < 95; i++) begin  //prestejem 95 negativnih front (vsaka perioda ima pulz en takt visok in 95 taktov nizek)
            @(negedge clk);
            if(en_M !== 0) $error("en_M se je dvignil po %0d taktih namesto 96, t=%0t", i+1, $time);  //preverjam da pulz ostaja nizek med svojo periodo
        end
        @(negedge clk); //pocakam na negativno fronto na kateri bo en_M aktiven (pozitivna fronta pol takta nazaj bi ga rabila prizgati)
        if(en_M !== 1) $error("Po periodi 96 taktov en_M ni aktiven");  //preverim če se je pulz prižgal nazaj

        // tukaj bom stestiral še reset

        @(posedge en_M); // Pockam na en_M pulz
        for (int i = 0; i < 40; i++) begin // Počakam na približno sredino intervala en_M pulza ko je ta ugasnjen
            @(negedge clk);
        end

        rst = 1; // prizgem reset
        @(negedge clk); // počakam na naslednjo negativno fronto da reset signal opravi svoje
        for (int i = 0; i < 96*10; i++) begin // Držim reset na 1 za čas parih ciklov en_M, ta pa se v tem času ne sme spreminjati
            @(negedge clk);
            if(en_M !== 0) $error("Med visokim resetom se je prižgal en_M"); 
        end

        @(negedge clk); // signal sprostim na negatvini fronti da ga bo naslednja pozitvna obravnala
        rst = 0;
        // od te fronte (oziroma pozitivne fronte pred prvo negativno v for zanki) dalje bi rabil DUT šteti 95 taktov ure preden se en_M pulz sproži na 96tem taktu(če je count bil pravilno resetiran)
        for (int i = 0; i < 95; i++) begin // 95 taktov rabi biti pulz na 0 če se sproži vmes je bil count v uri narobe ponastavljen
            @(negedge clk);
            if(en_M !== 0) $error("en_M se je dvignil po %0d taktih namesto 96, t=%0t", i+1, $time);
        end
        @(negedge clk); //počakamo na negativno fronto po domnevnem prižigu pulza
        if(en_M !== 1) $error("en_M se ni prižgal po 96 taktih po resetu");  //preverim če se je pulz prižgal nazaj


        $display("Simulacija se je izvedla do konca.");
        $finish;
    end

    initial begin
        #1_000_000
        $fatal(1, "Simulacija je obvisela");
    end
endmodule
