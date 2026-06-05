`timescale 1ns / 1ps
import cpu_pkg::*;

module tb_cpu_top;

    // Tín hiệu Testbench
    logic clk;
    logic rst;
    logic en;

    // Khởi tạo CPU
    cpu_top dut (
        .clk(clk),
        .rst(rst),
        .en (en)
    );

    // Tạo xung Clock (Chu kỳ 10ns)
    initial begin
        clk = 0;
        forever #5 clk = ~clk;
    end

    // Kịch bản Test
    initial begin
        // Khởi tạo file Hex vào ROM
        $readmemh("program.hex", dut.u_imem.rom);
        
        // 1. Reset hệ thống
        en = 0;
        rst = 1;
        #15; // Đợi qua 1 chu kỳ clock để reset ăn vào
        
        // 2. Bắt đầu chạy CPU
        rst = 0;
        en = 1;
        
        // 3. Theo dõi giá trị
        $display("Thời gian\tPC\tLệnh (Hex)\tR1\tR2\tR3\tMEM[10]");
        $monitor("%0t\t\t%0d\t%h\t\t%0d\t%0d\t%0d\t%0d", 
                 $time, 
                 dut.pc_curr, 
                 dut.inst_raw,
                 dut.u_regfile.registers[1], // R1
                 dut.u_regfile.registers[2], // R2
                 dut.u_regfile.registers[3], // R3
                 dut.u_dmem.ram[10]          // MEM[10]
        );

        // 4. Chạy mô phỏng trong 100ns (10 chu kỳ) rồi dừng
        #100;
        $display("Hoàn thành mô phỏng. Dừng Testbench!");
        $finish;
    end

endmodule
