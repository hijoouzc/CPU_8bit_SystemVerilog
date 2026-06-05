`timescale 1ns / 1ps
import cpu_pkg::*;

module dmem (
    input  logic clk,
    input  logic mem_read,
    input  logic mem_write,
    input  logic [ADDR_WIDTH-1:0] address,
    input  logic [DATA_WIDTH-1:0] write_data,
    output logic [DATA_WIDTH-1:0] read_data
);
    // RAM với 256 ô nhớ, mỗi ô 8-bit
    logic [DATA_WIDTH-1:0] ram [0:255];
    
    // Đọc không đồng bộ để đáp ứng Single-cycle CPU
    assign read_data = (mem_read) ? ram[address] : '0;
    
    // Ghi đồng bộ (Synchronous Write)
    always_ff @(posedge clk) begin
        if (mem_write) begin
            ram[address] <= write_data;
        end
    end
endmodule
