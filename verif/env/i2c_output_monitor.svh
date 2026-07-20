// ============================================================
// File : i2c_output_monitor.svh
// Pattern TDPRAM: output monitor capture kết quả khi done
// ============================================================
class i2c_output_monitor extends uvm_monitor;
    `uvm_component_utils(i2c_output_monitor)

    virtual i2c_interface vif;
    uvm_analysis_port #(i2c_seq_item) output_port;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        i2c_agent_config agent_cfg;
        if (!uvm_config_db#(i2c_agent_config)::get(this, "", "agent_cfg", agent_cfg))
            `uvm_fatal("I2C_OUT_MON", "Failed to get i2c_agent_config!")
        vif = agent_cfg.vif;
        output_port = new("output_port", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        vif.i2c_output_monitor_h = this;
    endfunction

    // Callback từ interface khi done rising edge
    function void write_to_monitor(
        bit [6:0] slave_addr,
        bit       rw,
        bit [7:0] data_wr,
        bit [7:0] data_rd,
        bit       ack_err
    );
        i2c_seq_item t;
        t = i2c_seq_item::type_id::create("t_output");
        t.slave_addr = slave_addr;
        t.rw         = rw;
        t.data_wr    = data_wr;
        t.data_rd    = data_rd;
        t.ack_err    = ack_err;
        t.done       = 1'b1;
        output_port.write(t);
    endfunction
endclass
