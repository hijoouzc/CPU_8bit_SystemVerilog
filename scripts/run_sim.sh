#!/bin/bash

# Nạp môi trường Vivado
source /home/tools/Xilinx/Vivado/2024.2/settings64.sh

echo "==========================================="
echo "   BẮT ĐẦU MÔ PHỎNG CPU 8-BIT VỚI VIVADO   "
echo "==========================================="

# Dừng script nếu có lỗi xảy ra
set -e

# Lấy đường dẫn thư mục hiện tại của script để linh hoạt
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_ROOT="$(dirname "$SCRIPT_DIR")"

# Di chuyển vào thư mục sim để tất cả các file rác (log, pb, jou) được lưu tại đây
cd "$PROJECT_ROOT/sim"

echo "-> 1. Đang biên dịch (Compile) các tệp mã nguồn..."
xvlog -sv \
    ../rtl/cpu_pkg.sv \
    ../rtl/pc_reg.sv \
    ../rtl/regfile.sv \
    ../rtl/alu.sv \
    ../rtl/imm_gen.sv \
    ../rtl/imem.sv \
    ../rtl/dmem.sv \
    ../rtl/control_unit.sv \
    ../rtl/cpu_top.sv \
    ../tb/tb_cpu_top.sv

echo "-> 2. Đang tạo snapshot (Elaborate)..."
xelab -debug typical -top tb_cpu_top -snapshot tb_cpu_top_snapshot

# Copy file hex vào thư mục mô phỏng để hàm $readmemh tìm thấy
cp ../tb/program.hex .

echo "-> 3. Đang chạy mô phỏng (Simulate)..."
echo "-------------------------------------------"
xsim tb_cpu_top_snapshot -R
echo "-------------------------------------------"

echo "Mô phỏng hoàn tất! Xem các file log tại thư mục 'sim/'."
