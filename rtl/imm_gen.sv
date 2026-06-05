`timescale 1ns / 1ps
import cpu_pkg::*;

module imm_gen (
    input  logic [5:0] imm_in,
    output logic [DATA_WIDTH-1:0] imm_out
);
    // Mở rộng bit dấu (Sign-Extend) từ 6-bit sang 8-bit
    // Bằng cách nhân đôi bit dấu (bit thứ 5) lên 2 lần
    assign imm_out = { {2{imm_in[5]}}, imm_in };
endmodule
