`timescale 1ns / 1ps
module ura(
        input logic clk,
        input logic rst,
        output logic en_M
    );
    localparam PERIODA = 96;
    logic [6:0] count;
    always_ff @(posedge clk) begin
        if(rst) begin
            en_M <= 0;
            count <= 0;
        end else begin
            if(count == PERIODA-1) begin
                en_M <= 1;
                count <= 0;
            end else begin
                en_M <= 0;
                count <= count + 1;
            end
        end
    end
endmodule
