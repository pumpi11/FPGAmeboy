`timescale 1ns / 1ps

module registri_tb;
    logic clk, rst;
    
    logic we8, we16, we_f;
    logic [2:0] sel8, sel16;
    logic [3:0] wd_f;
    logic [7:0] wd8, A, B, C, D, E, F, H, L;
    logic [15:0] wd16, SP, PC;
    
    registri dut (
        .clk(clk),
        .rst(rst),
        .we8(we8),
        .we16(we16),
        .we_f(we_f),
        .sel8(sel8),
        .sel16(sel16),
        .wd8(wd8),
        .wd16(wd16),
        .wd_f(wd_f),
        .A(A),
        .B(B),
        .C(C),
        .D(D),
        .E(E),
        .F(F),
        .H(H),
        .L(L),
        .SP(SP),
        .PC(PC)
    );
    
    initial clk = 0;
    always #5 clk = ~clk;
    
    initial begin
        // nastavim privzete vrednosti signalov 
        rst = 0; 
        we8 = 0; 
        we16 = 0; 
        we_f = 0;
        sel8 = 0; 
        sel16 = 0; 
        wd8 = 0; 
        wd16 = 0; 
        wd_f = 0;
        #10
        
        // stestiram najprej reset ce pravilno nastavi registre
        rst = 1;
        @(posedge clk);
        #1
        if (A !== 8'h01)$error("Napacen A: %02h", A);
        if (F !== 8'hB0)$error("Napacen F: %02h", F);
        if (B !== 8'h00)$error("Napacen B: %02h", B);
        if (C !== 8'h13)$error("Napacen C: %02h", C);
        if (D !== 8'h00)$error("Napacen D: %02h", D);
        if (E !== 8'hD8)$error("Napacen E: %02h", E);
        if (H !== 8'h01)$error("Napacen H: %02h", H);
        if (L !== 8'h4D)$error("Napacen L: %02h", L);
        if (PC !== 16'h0100)$error("Napacen PC: %04h", PC);
        if (SP !== 16'hFFFE)$error("Napacen SP: %04h", SP);
        rst = 0;
        
        #10

        // testiram 8 bitni zapis
        
        we8 = 1;
        sel8 = 3'd0; // B register
        wd8 = 8'h34;
        @(posedge clk);
        #1
        if(B !== 8'h34) $error("Narobe vstavljena vrednost v B (8-bit): %02h", B);
        we8 = 0;
        
        #10
        
        // testiram 16 bitni zapis
        
        we16 = 1;
        sel16 = 3'd0; // BC registra
        wd16 = 16'h8465;
        @(posedge clk);
        #1
        if({B,C} !== 16'h8465) $error("Narobe vstavljena vrednost v BC (16-bit): %04h", {B,C});
        we16 = 0;
        
        #10
        
        // nazadnje se stestiram delovanje nastavljanja zastavic
        
        we_f = 1;
        wd_f = 4'b1111;
        @(posedge clk);
        #1
        if(F !== 8'hF0) $error("Narobe nastavljene zastavice v registru F: %02h", F);
        we_f = 0;
        $display("Simulacija se je izvedla do konca.");
        $finish;
    end
    
endmodule
