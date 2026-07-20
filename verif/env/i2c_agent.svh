// ============================================================
// File : i2c_agent.svh
// Pattern TDPRAM:
//   - coverage + scoreboard trong agent (không phải env)
//   - Lấy config qua config_db("agent_cfg")
//   - Kết nối monitor ports trong agent.connect_phase
// ============================================================
class i2c_agent extends uvm_agent;
    `uvm_component_utils(i2c_agent)

    i2c_agent_config      agent_cfg_h;

    i2c_sequencer         i2c_sequencer_h;
    i2c_driver            i2c_driver_h;
    i2c_input_monitor     i2c_input_monitor_h;
    i2c_output_monitor    i2c_output_monitor_h;

    i2c_coverage          i2c_coverage_h;
    i2c_scoreboard        i2c_scoreboard_h;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        // Lấy agent config (pattern TDPRAM)
        if (!uvm_config_db#(i2c_agent_config)::get(this, "", "agent_cfg", agent_cfg_h))
            `uvm_fatal("I2C_AGENT", "Failed to get i2c_agent_config!")

        // Áp dụng is_active từ config
        is_active = agent_cfg_h.get_is_active();

        if (get_is_active() == UVM_ACTIVE) begin
            i2c_sequencer_h = i2c_sequencer::type_id::create("i2c_sequencer_h", this);
            i2c_driver_h    = i2c_driver::type_id::create("i2c_driver_h", this);
        end

        // Monitor luôn tạo (cả active và passive)
        i2c_input_monitor_h  = i2c_input_monitor::type_id::create("i2c_input_monitor_h", this);
        i2c_output_monitor_h = i2c_output_monitor::type_id::create("i2c_output_monitor_h", this);

        // Pattern TDPRAM: coverage + scoreboard trong agent
        i2c_coverage_h   = i2c_coverage::type_id::create("i2c_coverage_h", this);
        i2c_scoreboard_h = i2c_scoreboard::type_id::create("i2c_scoreboard_h", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        if (get_is_active() == UVM_ACTIVE)
            i2c_driver_h.seq_item_port.connect(i2c_sequencer_h.seq_item_export);

        // Pattern TDPRAM: kết nối trong agent
        // input_monitor → coverage + scoreboard.input_f
        i2c_input_monitor_h.input_port.connect(i2c_coverage_h.analysis_export);
        i2c_input_monitor_h.input_port.connect(i2c_scoreboard_h.input_f.analysis_export);

        // output_monitor → scoreboard.write()
        i2c_output_monitor_h.output_port.connect(i2c_scoreboard_h.analysis_export);
    endfunction
endclass
