`timescale 1ns / 1ps
import cpu_pkg::*;

module regfile (
    input  logic clk,
    input  logic rst,
    input  logic reg_write,
    input  logic [2:0] rs,
    input  logic [2:0] rt,
    input  logic [2:0] rd, // Địa chỉ ghi (Write Address) từ MUX RegDst
    input  logic [DATA_WIDTH-1:0] write_data,
    output logic [DATA_WIDTH-1:0] read_data1,
    output logic [DATA_WIDTH-1:0] read_data2
);
    // 8 thanh ghi x 8-bit
    logic [DATA_WIDTH-1:0] registers [0:7];
    
    // 2 cổng đọc không đồng bộ (Asynchronous Read)
    assign read_data1 = registers[rs];
    assign read_data2 = registers[rt];
    
    // 1 cổng ghi đồng bộ (Synchronous Write)
    always_ff @(posedge clk) begin
        if (rst) begin
            for (int i = 0; i < 8; i++) begin
                registers[i] <= '0;
            end
        end else if (reg_write) begin
            registers[rd] <= write_data;
        end
    end
endmodule
