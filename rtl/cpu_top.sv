`timescale 1ns / 1ps
import cpu_pkg::*;

module cpu_top (
    input logic clk,
    input logic rst,
    input logic en
);

    // ==========================================
    // 1. Tín hiệu nội bộ (Internal Wires)
    // ==========================================
    
    // Tín hiệu PC & Lệnh
    logic [DATA_WIDTH-1:0] pc_curr;
    logic [DATA_WIDTH-1:0] pc_next;
    logic [DATA_WIDTH-1:0] pc_plus_1;
    logic [DATA_WIDTH-1:0] branch_target;
    logic [INST_WIDTH-1:0] inst_raw;
    instruction_t          inst;
    
    assign inst.raw = inst_raw; // Ép kiểu 16-bit raw thành cấu trúc union để bóc tách

    // Tín hiệu từ Control Unit
    logic      reg_write;
    logic      reg_dst;
    logic      mem_read;
    logic      mem_write;
    logic      branch;
    logic      alu_src;
    logic      mem_to_reg;
    alu_ctrl_t alu_ctrl;

    // Tín hiệu Register File
    logic [2:0]            write_reg_addr;
    logic [DATA_WIDTH-1:0] write_data;
    logic [DATA_WIDTH-1:0] read_data1;
    logic [DATA_WIDTH-1:0] read_data2;

    // Tín hiệu ImmGen & ALU
    logic [DATA_WIDTH-1:0] imm_ext;
    logic [DATA_WIDTH-1:0] alu_in_b;
    logic [DATA_WIDTH-1:0] alu_result;
    logic                  zero_flag;

    // Tín hiệu Memory
    logic [DATA_WIDTH-1:0] dmem_read_data;


    // ==========================================
    // 2. Gọi & Ghép Nối Các Module (Instantiation)
    // ==========================================

    // Thanh ghi Program Counter
    pc_reg u_pc (
        .clk    (clk),
        .rst    (rst),
        .en     (en),
        .next_pc(pc_next),
        .pc     (pc_curr)
    );

    // Bộ nhớ lệnh (Instruction Memory)
    imem u_imem (
        .pc         (pc_curr),
        .instruction(inst_raw)
    );

    // Bộ điều khiển trung tâm (Control Unit)
    control_unit u_control (
        .opcode    (inst.r_type.opcode), 
        .reg_write (reg_write),
        .reg_dst   (reg_dst),
        .mem_read  (mem_read),
        .mem_write (mem_write),
        .branch    (branch),
        .alu_src   (alu_src),
        .mem_to_reg(mem_to_reg),
        .alu_ctrl  (alu_ctrl)
    );

    // MUX RegDst: Chọn thanh ghi đích để ghi (rd hay rt)
    assign write_reg_addr = reg_dst ? inst.r_type.rd : inst.r_type.rt;

    // Tập thanh ghi (Register File)
    regfile u_regfile (
        .clk       (clk),
        .rst       (rst),
        .reg_write (reg_write),
        .rs        (inst.r_type.rs),
        .rt        (inst.r_type.rt),
        .rd        (write_reg_addr),
        .write_data(write_data),
        .read_data1(read_data1),
        .read_data2(read_data2)
    );

    // Khối mở rộng bit dấu (ImmGen)
    imm_gen u_imm_gen (
        .imm_in (inst.i_type.imm),
        .imm_out(imm_ext)
    );

    // MUX ALUSrc: Chọn nguồn cho cổng B của ALU (thanh ghi rt hay số Immediate)
    assign alu_in_b = alu_src ? imm_ext : read_data2;

    // Bộ ALU
    alu u_alu (
        .a       (read_data1),
        .b       (alu_in_b),
        .alu_ctrl(alu_ctrl),
        .result  (alu_result),
        .zero    (zero_flag)
    );

    // Bộ nhớ dữ liệu (Data Memory)
    dmem u_dmem (
        .clk       (clk),
        .mem_read  (mem_read),
        .mem_write (mem_write),
        .address   (alu_result), // Kết quả ALU chính là địa chỉ bộ nhớ (với LOAD/STORE)
        .write_data(read_data2), // Dữ liệu cần ghi vào bộ nhớ lấy từ cổng đọc thứ 2 (rt)
        .read_data (dmem_read_data)
    );

    // MUX MemtoReg: Chọn dữ liệu ghi lại vào thanh ghi (từ ALU hay từ Memory)
    assign write_data = mem_to_reg ? dmem_read_data : alu_result;


    // ==========================================
    // 3. Logic Rẽ Nhánh (Branching Logic)
    // ==========================================
    
    // Tính toán tuần tự PC + 1
    assign pc_plus_1 = pc_curr + 8'd1;
    
    // Branch Target Adder (PC + 1 + offset)
    assign branch_target = pc_plus_1 + imm_ext; 
    
    // MUX PCSrc (có nhảy branch hay không)
    logic do_branch;
    assign do_branch = branch & zero_flag;
    
    assign pc_next = do_branch ? branch_target : pc_plus_1;

endmodule
