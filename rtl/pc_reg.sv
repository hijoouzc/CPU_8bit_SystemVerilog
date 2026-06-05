`timescale 1ns / 1ps
import cpu_pkg::*;

module pc_reg (
    input  logic clk,
    input  logic rst,      // Active-high synchronous reset
    input  logic en,       // Active-high enable
    input  logic [DATA_WIDTH-1:0] next_pc,
    output logic [DATA_WIDTH-1:0] pc
);
    always_ff @(posedge clk) begin
        if (rst) begin
            pc <= '0;
        end else if (en) begin
            pc <= next_pc;
        end
    end
endmodule
