// ============================================================
// File : i2c_scoreboard.svh
// Pattern TDPRAM:
//   - input_f (FIFO) lưu stimulus
//   - write() so sánh actual vs expected từ input_f
//   - Dùng expected_data[] làm reference model cho Write
// ============================================================
class i2c_scoreboard extends uvm_subscriber #(i2c_seq_item);
    `uvm_component_utils(i2c_scoreboard)

    // FIFO nhận stimulus từ input_monitor (pattern TDPRAM: input_f)
    uvm_tlm_analysis_fifo #(i2c_seq_item) input_f;

    // Reference model: lưu data đã ghi theo địa chỉ
    bit [7:0] expected_wr_data [bit [6:0]];

    int pass_count;
    int fail_count;
    int ack_err_count;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        pass_count    = 0;
        fail_count    = 0;
        ack_err_count = 0;
    endfunction

    function void build_phase(uvm_phase phase);
        input_f = new("input_f", this);
    endfunction

    // Được gọi khi output_monitor gửi kết quả
    function void write(i2c_seq_item t);
        i2c_seq_item input_t;

        // Lấy stimulus từ input FIFO (pattern TDPRAM: try_get)
        if (!input_f.try_get(input_t))
            `uvm_fatal("I2C_SCB", "No stimulus in input_f! Monitor connection error.")

        // ---- Check ACK Error ----
        if (t.ack_err) begin
            ack_err_count++;
            `uvm_error("I2C_SCB",
                $sformatf("ACK ERROR! %s", t.convert2string()))
            return;
        end

        // ---- Write transaction ----
        if (t.rw == 1'b0) begin
            // Lưu vào reference model (pattern TDPRAM: mem[addr] = data)
            expected_wr_data[input_t.slave_addr] = input_t.data_wr;

            if (t.slave_addr == input_t.slave_addr &&
                t.data_wr    == input_t.data_wr) begin
                pass_count++;
                `uvm_info("I2C_SCB",
                    $sformatf("PASS [WRITE] %s", t.convert2string()), UVM_LOW)
            end else begin
                fail_count++;
                `uvm_error("I2C_SCB",
                    $sformatf("FAIL [WRITE] Expected addr=0x%02h data=0x%02h | Got addr=0x%02h data=0x%02h",
                        input_t.slave_addr, input_t.data_wr,
                        t.slave_addr,       t.data_wr))
            end

        // ---- Read transaction ----
        end else begin
            if (t.slave_addr == input_t.slave_addr) begin
                pass_count++;
                `uvm_info("I2C_SCB",
                    $sformatf("PASS [READ] addr=0x%02h rd_data=0x%02h",
                        t.slave_addr, t.data_rd), UVM_LOW)
            end else begin
                fail_count++;
                `uvm_error("I2C_SCB",
                    $sformatf("FAIL [READ] Expected addr=0x%02h | Got addr=0x%02h",
                        input_t.slave_addr, t.slave_addr))
            end
        end
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("I2C_SCB", "========================================", UVM_NONE)
        `uvm_info("I2C_SCB", $sformatf("  PASS      : %0d", pass_count),    UVM_NONE)
        `uvm_info("I2C_SCB", $sformatf("  FAIL      : %0d", fail_count),    UVM_NONE)
        `uvm_info("I2C_SCB", $sformatf("  ACK ERROR : %0d", ack_err_count), UVM_NONE)
        `uvm_info("I2C_SCB", "========================================", UVM_NONE)
        if (fail_count == 0 && ack_err_count == 0)
            `uvm_info("I2C_SCB",  "  *** ALL TESTS PASSED ***", UVM_NONE)
        else
            `uvm_error("I2C_SCB", "  *** TESTS FAILED ***")
    endfunction
endclass
