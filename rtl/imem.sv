`timescale 1ns / 1ps
import cpu_pkg::*;

module imem (
    input  logic [ADDR_WIDTH-1:0] pc,
    output logic [INST_WIDTH-1:0] instruction
);
    // ROM với 256 lệnh, mỗi lệnh 16-bit
    logic [INST_WIDTH-1:0] rom [0:255];
    
    // Nạp dữ liệu mô phỏng từ file Hex
    initial begin
        // Bạn có thể tạo file "program.hex" sau để test
        // Dùng $readmemb cho binary hoặc $readmemh cho hexa
        // $readmemh("program.hex", rom); 
    end
    
    // Đọc không đồng bộ (Asynchronous Read) cho Single-cycle CPU
    assign instruction = rom[pc];
endmodule
