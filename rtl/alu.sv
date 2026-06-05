`timescale 1ns / 1ps
import cpu_pkg::*;

module alu (
    input  logic [DATA_WIDTH-1:0] a,
    input  logic [DATA_WIDTH-1:0] b,
    input  alu_ctrl_t             alu_ctrl,
    output logic [DATA_WIDTH-1:0] result,
    output logic                  zero
);
    // ALU tính toán (Combinational logic)
    always_comb begin
        result = '0; // Default giá trị để tránh latch
        case (alu_ctrl)
            ALU_ADD:   result = a + b;
            ALU_SUB:   result = a - b;
            ALU_PASSB: result = b;
            default:   result = '0;
        endcase
    end
    
    // Zero flag dùng cho lệnh branch (BEQ)
    assign zero = (result == '0);
endmodule
