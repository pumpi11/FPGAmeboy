`timescale 1ns / 1ps
module pomnilnik_tb;
    
    logic clk;
    logic we;
    logic [15:0] addr;
    logic [7:0] din;
    logic [7:0] dout;

    pomnilnik #(.DATOTEKA("test1.mem")) dut (
        .clk(clk),
        .we(we),
        .addr(addr),
        .din(din),
        .dout(dout)
    );

    initial clk = 0;
    always #5 clk = ~clk;

    initial begin
        we = 0;
        addr = 0;
        din = 0;

        #10;

        // v test1.mem sem dal od naslova 100 naprej vrednosti 80, 81, 82
        // ko sem naredil dut je ta že rabil zapolniti svoj BRAM z vsebino test1.mem
        // zdaj bom testiral če je ta vsebina naložena
        @(posedge clk);
        addr = 16'h0100;
        //zaradi sinhronega branja bo treba pocakati se eno takt ure (in pol da se vrednost zagotovo ustali)
        @(negedge clk); //pol
        @(negedge clk); //ena in pol
        if(dout !== 8'h80) $error("Na dout se nahaja napačna vrednost. Pričakovana je 80 dobili smo %h", dout);  //preverim če se je vrednost na izhodu enaka pričakovani
        // ponovim še za dve vrednosti
        addr = 16'h0101;
        @(negedge clk);
        @(negedge clk);
        if(dout !== 8'h81) $error("Na dout se nahaja napačna vrednost. Pričakovana je 81 dobili smo %h", dout); 
        addr = 16'h0102;
        @(negedge clk);
        @(negedge clk);
        if(dout !== 8'h82) $error("Na dout se nahaja napačna vrednost. Pričakovana je 82 dobili smo %h", dout); 

        #10;

        // zdaj preverim če je branje sinhrono. Torej če zamenjam naslov bi rabili še kar brati na izhodu staro vrednost, nova pa se mora pojaviti v naslednjem taktu
        // trenutno smo na naslovu 102

        @(negedge clk);
        if(dout !== 8'h82) $error("Na dout se nahaja napačna vrednost. Pričakovana je 82 dobili smo %h", dout); 
        addr = 16'h0100;
        // naslov je spremenjen priačkujemo staro vrednost saj se tu šele nastavi nov naslov on pa rabi pozitivno fronto da posodobi vrednost na dout
        #2; //rahel zamik da se v primeru asinhronosti že vidi sprememba (do pozitivne fronte še imamo #3 rezerve)
        if(dout !== 8'h82) $error("Na dout se nahaja napačna vrednost. Pričakovana je 82 dobili smo %h", dout); 
        //šele po naslednji pozitivni fronti mora biti sprememba
        @(negedge clk);
        if(dout !== 8'h80) $error("Na dout se nahaja napačna vrednost. Pričakovana je 80 dobili smo %h", dout); 

        #10;

        // Testiram še pisanje
        // nastavim kaj bom pisal in kam bom pisal. Signal we bom pustil na 0 da preverim da se pisanje res zgodi le ob visokem we, nato pa ga prizgem in stestiram se ce deluje pisanje kot more
        @(negedge clk);
        din = 8'h55;
        addr = 16'h0105;
        we = 0;
        @(negedge clk); //na temu posedgu ki smo ga preskocili se na pokvarjenem dutu BRAM spremeni dout ne 
        @(negedge clk); // na temu preskocenem posedgu pa se posodobi se dout, seveda pa pri delujocem ostajana xx ker imamo we na 0
        if(dout !== 8'hxx) $error("Na dout se nahaja napačna vrednost. Pričakovana je neznana (xx) dobili smo %h", dout); 
        // na naslovu 105 ni nic napisanega, bo pa zdaj ko prizgem we
        we = 1;
        @(negedge clk);
        we = 0;
        @(negedge clk);
        if(dout !== 8'h55) $error("Na dout se nahaja napačna vrednost. Pričakovana je 55 dobili smo %h", dout); 

        // zdaj preverm če imam res cel naslovni prostor torej od 0x0000 do 0xFFFF
        // preverim s pisanjem na naslov 8106 in preverim da to ni spremenilo vrednosti na 0106 (zanemarjanje msb)
        // s tem preverjam v bistbu le petnajsti bit, če bi želel vse bi rabil dodatne teste, morda dodam kasneje

        din = 8'hAA;
        addr = 16'h8106;
        we = 1;
        @(negedge clk);
        we = 0;
        @(negedge clk);
        // najprej preverim če smo res zapisali na 8106
        if(dout !== 8'hAA) $error("Na dout se nahaja napačna vrednost. Pričakovana je AA dobili smo %h", dout); 
        // zdaj pa še preverimo da na 0106 ostaja xx
        addr = 16'h0106;
        @(negedge clk);
        if(dout !== 8'hxx) $error("Na dout se nahaja napačna vrednost. Pričakovana je neznana (xx) dobili smo %h", dout);

        // prav tako sem z vrednostima 55 in AA preveril zataknjene bite in zlepljene (če sta skupaj da bi vse preveril bi rabil ločen test z "walking 1s")
        // na fizični plošči je lahko to problem raznih kratkih stikov med pini in podobno, v simulaciji pa s tem hitro vidimo če smo določili napačno širino vodila




        $display("Simulacija se je izvedla do konca.");
        $finish;
    end
endmodule
