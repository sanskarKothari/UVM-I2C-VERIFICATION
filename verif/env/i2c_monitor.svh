// ============================================================
// File : i2c_monitor.svh
// Mô tả: Monitor - nhận callback từ interface, gửi đến
//        coverage và scoreboard qua analysis_port
//        Cấu trúc giống sfifo_monitor
// ============================================================
class i2c_monitor extends uvm_monitor;
    `uvm_component_utils(i2c_monitor)

    virtual i2c_interface vif;

    // Hai port: gửi input (trước khi giao dịch) và output (sau khi done)
    uvm_analysis_port #(i2c_seq_item) input_port;   // Tới coverage
    uvm_analysis_port #(i2c_seq_item) output_port;  // Tới scoreboard

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        if (!uvm_config_db#(virtual i2c_interface)::get(this, "", "vif", vif))
            `uvm_fatal("I2C_MONITOR", "Failed to get virtual interface!")

        input_port  = new("input_port",  this);
        output_port = new("output_port", this);
    endfunction

    // Kết nối handle ngược vào interface để interface gọi callback
    function void connect_phase(uvm_phase phase);
        vif.i2c_monitor_h = this;
    endfunction

    // ---- Callback từ interface khi start_sig ----
    // Gửi stimulus tới coverage
    function void write_to_coverage(
        bit [6:0] slave_addr,
        bit       rw,
        bit [7:0] data_wr
    );
        i2c_seq_item t;
        t = i2c_seq_item::type_id::create("t_cov");
        t.slave_addr = slave_addr;
        t.rw         = rw;
        t.data_wr    = data_wr;
        input_port.write(t);
    endfunction

    // ---- Callback từ interface khi done ----
    // Gửi kết quả tới scoreboard
    function void write_to_scoreboard(
        bit [6:0] slave_addr,
        bit       rw,
        bit [7:0] data_wr,
        bit [7:0] data_rd,
        bit       ack_err
    );
        i2c_seq_item t;
        t = i2c_seq_item::type_id::create("t_scb");
        t.slave_addr = slave_addr;
        t.rw         = rw;
        t.data_wr    = data_wr;
        t.data_rd    = data_rd;
        t.ack_err    = ack_err;
        t.done       = 1'b1;
        output_port.write(t);
    endfunction

endclass
