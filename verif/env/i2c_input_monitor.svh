// ============================================================
// File : i2c_input_monitor.svh
// Pattern TDPRAM: tách input_monitor và output_monitor riêng biệt
// Input monitor: capture stimulus tại start_sig → gửi tới coverage + scoreboard
// ============================================================
class i2c_input_monitor extends uvm_monitor;
    `uvm_component_utils(i2c_input_monitor)

    virtual i2c_interface vif;
    uvm_analysis_port #(i2c_seq_item) input_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    // Pattern TDPRAM: lấy vif qua agent_config
    // Thêm: kết nối handle ngược vào interface
    function void build_phase(uvm_phase phase);
        i2c_agent_config agent_cfg;
        if (!uvm_config_db#(i2c_agent_config)::get(this, "", "agent_cfg", agent_cfg))
            `uvm_fatal("I2C_IN_MON", "Failed to get i2c_agent_config!")
        vif = agent_cfg.vif;
        input_port = new("input_port", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        // Kết nối handle để interface gọi callback
        vif.i2c_input_monitor_h = this;
    endfunction

    // Callback từ interface khi start_sig rising edge
    function void write_to_monitor(
        bit [6:0] slave_addr,
        bit       rw,
        bit [7:0] data_wr
    );
        i2c_seq_item t;
        t = i2c_seq_item::type_id::create("t_input");
        t.slave_addr = slave_addr;
        t.rw         = rw;
        t.data_wr    = data_wr;
        input_port.write(t);
    endfunction
endclass
