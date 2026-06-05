Đây là bản thiết kế kiến trúc chi tiết cho CPU 8-bit Single-cycle dựa trên tập lệnh 16-bit Custom ISA chúng ta vừa định nghĩa, cùng với kế hoạch triển khai RTL chuyên nghiệp.

### 1. Bản thiết kế Kiến trúc (Microarchitecture)

Để CPU xử lý trọn vẹn 1 lệnh trong 1 chu kỳ, chúng ta sẽ sử dụng **Kiến trúc Harvard** (tách biệt hoàn toàn bộ nhớ Lệnh và bộ nhớ Dữ liệu) nhằm tránh xung đột tín hiệu (Structural Hazard).

#### A. Các thành phần Datapath (Đường dẫn dữ liệu)

Toàn bộ hệ thống sẽ xoay quanh các bus dữ liệu 8-bit, ngoại trừ đường truyền lệnh là 16-bit.

1. **PC (Program Counter):** Thanh ghi 8-bit chứa địa chỉ của lệnh hiện tại. Tích hợp tín hiệu `EN` (Enable) **active-high** để linh hoạt trong việc tạm dừng (stall) CPU nếu cần mở rộng sau này.
2. **Instruction Memory (IMEM):** ROM có bus địa chỉ 8-bit (tối đa 256 lệnh) và bus dữ liệu đầu ra 16-bit.
3. **Register File:**
* Kích thước: 8 thanh ghi x 8-bit.
* Cổng: 2 cổng đọc không đồng bộ (Asynchronous Read) và 1 cổng ghi đồng bộ (Synchronous Write).
* Điều khiển ghi: Tín hiệu `RegWrite` (active-high).


4. **ALU (Arithmetic Logic Unit):** Thực hiện `ADD`, `SUB` và `PASS B`. Có đầu ra cờ `Zero` (Zero Flag) khi kết quả bằng 0 (dùng cho lệnh `BEQ`).
5. **Data Memory (DMEM):** RAM 8-bit với các tín hiệu điều khiển `MemWrite` và `MemRead` (đều active-high).
6. **ImmGen (Immediate Generator):** Khối mở rộng bit dấu (Sign-Extend) cho 6-bit Immediate thành 8-bit (dùng cho lệnh `LI`, `LOAD`, `STORE`, `BEQ`).
7. **Branch Target Adder:** Bộ cộng riêng biệt tính địa chỉ rẽ nhánh bằng `PC + 1 + SignExt(imm)`.

#### B. Các bộ ghép kênh (Multiplexer - MUX)

Các MUX sẽ đóng vai trò bẻ ghi định tuyến dữ liệu dựa trên lệnh:

* **MUX `ALUSrc`:** Chọn đầu vào thứ 2 cho ALU. Lấy từ Register File (đối với lệnh `ADD`, `SUB`, `BEQ`) hoặc lấy từ khối ImmGen (đối với `LI`, `LOAD`, `STORE`).
* **MUX `MemtoReg`:** Chọn dữ liệu để ghi ngược lại vào Register File. Lấy từ đầu ra ALU (lệnh `ADD`, `SUB`, `LI`) hoặc lấy từ Data Memory (lệnh `LOAD`).
* **MUX `PCSrc`:** Chọn địa chỉ lệnh tiếp theo. Bằng `PC + 1` (chạy bình thường) hoặc `PC + 1 + SignExt(imm)` (nếu có lệnh `BEQ` và cờ `Zero` = 1).
* **MUX `RegDst`:** Chọn địa chỉ thanh ghi đích để ghi. Bằng `rd [5:3]` đối với lệnh R-Type (`ADD`, `SUB`) hoặc `rt [8:6]` đối với lệnh I-Type (`LI`, `LOAD`).

#### C. Control Unit (Khối điều khiển)

Là một khối tổ hợp thuần túy (Combinational Logic). Nhận vào 4-bit Opcode và xuất ra các bit điều khiển:

* `RegWrite`, `MemRead`, `MemWrite`, `Branch`
* `ALUSrc`, `MemtoReg`, `RegDst`
* `ALUControl` (2-bit để báo ALU cộng, trừ hoặc PASS B)

---

#### D. Đặc tả Tập lệnh (Custom 16-bit ISA)

**Cấu trúc chung 16-bit:**
- **R-Type (Các lệnh tính toán với thanh ghi):**
  `[15:12] Opcode` | `[11:9] rs` | `[8:6] rt` | `[5:3] rd` | `[2:0] Không dùng (000)`
- **I-Type (Các lệnh với số Immediate):**
  `[15:12] Opcode` | `[11:9] rs` | `[8:6] rt` | `[5:0] Immediate (bù 2, 6-bit)`

**Danh sách Lệnh & Opcode:**
| Lệnh | Type | Opcode | Chức năng (RTL logic) |
|---|---|---|---|
| **ADD** | R | `0000` | `R[rd] = R[rs] + R[rt]` |
| **SUB** | R | `0001` | `R[rd] = R[rs] - R[rt]` |
| **LI** | I | `0010` | `R[rt] = SignExt(imm)` *(rs = 000)* |
| **LOAD** | I | `0011` | `R[rt] = DMEM[ R[rs] + SignExt(imm) ]` |
| **STORE**| I | `0100` | `DMEM[ R[rs] + SignExt(imm) ] = R[rt]` |
| **BEQ** | I | `0101` | `if (R[rs] == R[rt]) PC = PC + 1 + SignExt(imm)` |

*(Lưu ý về RTL: Ở lệnh BEQ, khi cộng `PC` (8-bit) với `SignExt(imm)` (8-bit), hệ thống phải ép kiểu tường minh về 8-bit để tránh tràn số học khi tổng hợp).*

**Tín hiệu Điều khiển ALU (ALUControl - 2 bit):**
- `00`: **ADD** (Cộng `A + B`) - Dùng cho `ADD`, `LOAD`, `STORE`.
- `01`: **SUB** (Trừ `A - B`) - Dùng cho `SUB`, `BEQ`.
- `10`: **PASS B** (Xuất `B`) - Dùng cho `LI`.
- `11`: *(Dự phòng)*

**Bảng chân lý Control Unit (Truth Table):**

| Lệnh | Opcode | RegWrite | RegDst | MemRead | MemWrite | Branch | ALUSrc | MemtoReg | ALUControl |
|---|---|:---:|:---:|:---:|:---:|:---:|:---:|:---:|:---:|
| **ADD** | `0000` | 1 | 1 *(rd)* | 0 | 0 | 0 | 0 *(rt)* | 0 *(ALU)* | `00` *(ADD)* |
| **SUB** | `0001` | 1 | 1 *(rd)* | 0 | 0 | 0 | 0 *(rt)* | 0 *(ALU)* | `01` *(SUB)* |
| **LI** | `0010` | 1 | 0 *(rt)* | 0 | 0 | 0 | 1 *(imm)*| 0 *(ALU)* | `10` *(PASS B)*|
| **LOAD** | `0011` | 1 | 0 *(rt)* | 1 | 0 | 0 | 1 *(imm)*| 1 *(Mem)* | `00` *(ADD)* |
| **STORE**| `0100` | 0 | X | 0 | 1 | 0 | 1 *(imm)*| X | `00` *(ADD)* |
| **BEQ** | `0101` | 0 | X | 0 | 0 | 1 | 0 *(rt)* | X | `01` *(SUB)* |

---

### 2. Kế hoạch triển khai RTL (Implementation Plan)

Quy trình này được thiết kế theo luồng làm việc chuẩn (Standard ASIC/FPGA Flow), từ thiết kế thành phần, ghép nối đến mô phỏng.

#### Phase 1: Định nghĩa System (Ngày 1)

* **File `cpu_pkg.sv`:** Đưa toàn bộ các `typedef enum`, `struct`, và `union` của tập lệnh 16-bit vào một package dùng chung. Việc này giúp mọi module đều hiểu được `opcode_t` mà không cần define lại nhiều lần.

#### Phase 2: Code RTL các module Datapath (Ngày 2 - Ngày 4)

Triển khai từng khối độc lập (Bottom-up). Tất cả thanh ghi nên ưu tiên sử dụng Reset đồng bộ và Enable dạng **active-high**.

* **`pc_reg.sv`:** Thanh ghi PC cơ bản với logic `next_pc`.
* **`regfile.sv`:** Tập thanh ghi. Đảm bảo logic đọc kết hợp (always_comb hoặc assign) và logic ghi tuần tự (always_ff). Chú ý R0 thường được hardcode bằng 0 trong các ISA, nhưng với hệ thống 8-bit nhỏ, bạn có thể cho phép ghi/đọc bình thường để tối ưu không gian.
* **`alu.sv`:** Bộ làm toán.
* **`imem.sv` & `dmem.sv`:** Code mô phỏng bộ nhớ. Có thể dùng mảng 2 chiều (2D Array) kết hợp với hàm `$readmemh` để nạp mã máy (hex file) từ ngoài vào.

#### Phase 3: Thiết kế Control Unit & Tích hợp Top-level (Ngày 5 - Ngày 7)

* **`control_unit.sv`:** Sử dụng `always_comb` với cấu trúc `unique case(opcode)` để tạo bảng ánh xạ từ Opcode sang các tín hiệu điều khiển.
* **`cpu_top.sv`:** Instantiate (gọi) tất cả các module trên. Khai báo các tín hiệu logic bên trong (internal wires) theo kiểu SystemVerilog `logic` để nối chúng lại với nhau theo sơ đồ cấu trúc.

#### Phase 4: Mô phỏng System-level Testbench (Tuần 2)

* Tự viết một đoạn chương trình Assembly ngắn (ví dụ: vòng lặp tính tổng các số từ 1 đến 5).
* Dịch tay đoạn code đó sang file `program.hex`.
* Viết một file `tb_cpu_top.sv` để cấp xung Clock và tín hiệu Reset cho CPU.
* Sử dụng **QuestaSim** hoặc trình mô phỏng tích hợp của **Vivado** để chạy testbench. Kiểm tra Waveform xem PC có nhảy đúng địa chỉ không, Register File có cập nhật đúng dữ liệu không, và xung đột bộ nhớ có xảy ra không.

#### Phase 5: Tổng hợp và ánh xạ phần cứng (Tuần 3 - Tùy chọn)

* Đưa thiết kế `cpu_top.sv` vào phần mềm tổng hợp (Synthesis).
* Ràng buộc (Constrain) tài nguyên phần cứng (gán chân Clock, Reset, và các LED hiển thị giá trị thanh ghi) và tạo Bitstream để chạy trực tiếp trên kit phần cứng thực tế (như các board FPGA Xilinx Zynq).