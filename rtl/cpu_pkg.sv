`timescale 1ns / 1ps
package cpu_pkg;

    // Kích thước mặc định của hệ thống
    parameter int DATA_WIDTH = 8;  // 8-bit Datapath
    parameter int ADDR_WIDTH = 8;  // 8-bit Address Bus
    parameter int INST_WIDTH = 16; // 16-bit Instruction Bus

    // Tập lệnh (Opcode) - 4 bit
    typedef enum logic [3:0] {
        OP_ADD   = 4'b0000,
        OP_SUB   = 4'b0001,
        OP_LI    = 4'b0010,
        OP_LOAD  = 4'b0011,
        OP_STORE = 4'b0100,
        OP_BEQ   = 4'b0101
    } opcode_t;

    // Tín hiệu điều khiển ALU (ALUControl) - 2 bit
    typedef enum logic [1:0] {
        ALU_ADD   = 2'b00,
        ALU_SUB   = 2'b01,
        ALU_PASSB = 2'b10
    } alu_ctrl_t;

    // Định nghĩa cấu trúc lệnh R-Type
    typedef struct packed {
        opcode_t    opcode; // [15:12]
        logic [2:0] rs;     // [11:9]
        logic [2:0] rt;     // [8:6]
        logic [2:0] rd;     // [5:3]
        logic [2:0] unused; // [2:0]
    } inst_r_t;

    // Định nghĩa cấu trúc lệnh I-Type
    typedef struct packed {
        opcode_t    opcode; // [15:12]
        logic [2:0] rs;     // [11:9]
        logic [2:0] rt;     // [8:6]
        logic [5:0] imm;    // [5:0]
    } inst_i_t;

    // Union để linh hoạt bóc tách (Decode) lệnh 16-bit
    typedef union packed {
        inst_r_t    r_type;
        inst_i_t    i_type;
        logic [15:0] raw;
    } instruction_t;

endpackage : cpu_pkg
