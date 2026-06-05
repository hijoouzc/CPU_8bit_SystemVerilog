`timescale 1ns / 1ps
import cpu_pkg::*;

module control_unit (
    input  opcode_t   opcode,
    output logic      reg_write,
    output logic      reg_dst,
    output logic      mem_read,
    output logic      mem_write,
    output logic      branch,
    output logic      alu_src,
    output logic      mem_to_reg,
    output alu_ctrl_t alu_ctrl
);
    always_comb begin
        // Cấp giá trị mặc định để tránh sinh ra chốt (latch) không mong muốn
        reg_write  = 1'b0;
        reg_dst    = 1'b0;
        mem_read   = 1'b0;
        mem_write  = 1'b0;
        branch     = 1'b0;
        alu_src    = 1'b0;
        mem_to_reg = 1'b0;
        alu_ctrl   = ALU_ADD;

        case (opcode)
            OP_ADD: begin
                reg_write  = 1'b1;
                reg_dst    = 1'b1; // rd
                alu_src    = 1'b0; // rt
                mem_to_reg = 1'b0; // Lấy từ ALU
                alu_ctrl   = ALU_ADD;
            end
            OP_SUB: begin
                reg_write  = 1'b1;
                reg_dst    = 1'b1; // rd
                alu_src    = 1'b0; // rt
                mem_to_reg = 1'b0; // Lấy từ ALU
                alu_ctrl   = ALU_SUB;
            end
            OP_LI: begin
                reg_write  = 1'b1;
                reg_dst    = 1'b0; // rt
                alu_src    = 1'b1; // Immediate
                mem_to_reg = 1'b0; // Lấy từ ALU (sau chức năng PASS B)
                alu_ctrl   = ALU_PASSB;
            end
            OP_LOAD: begin
                reg_write  = 1'b1;
                reg_dst    = 1'b0; // rt
                mem_read   = 1'b1;
                alu_src    = 1'b1; // Immediate (tính offset)
                mem_to_reg = 1'b1; // Lấy từ Memory
                alu_ctrl   = ALU_ADD;
            end
            OP_STORE: begin
                mem_write  = 1'b1;
                alu_src    = 1'b1; // Immediate (tính offset)
                alu_ctrl   = ALU_ADD;
            end
            OP_BEQ: begin
                branch     = 1'b1;
                alu_src    = 1'b0; // rt (để làm phép trừ so sánh)
                alu_ctrl   = ALU_SUB;
            end
            default: begin
                // Nếu Opcode không hợp lệ, giữ mọi cờ ở mức 0
            end
        endcase
    end
endmodule
