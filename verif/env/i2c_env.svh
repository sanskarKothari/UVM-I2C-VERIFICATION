// ============================================================
// File : i2c_env.svh
// Pattern TDPRAM: env chỉ tạo agent và pass config
// Coverage + Scoreboard đã được agent quản lý
// ============================================================
class i2c_env extends uvm_env;
    `uvm_component_utils(i2c_env)

    i2c_agent i2c_agent_h;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        virtual i2c_interface vif;
        i2c_agent_config agent_cfg;

        // Lấy vif từ config_db
        if (!uvm_config_db#(virtual i2c_interface)::get(this, "", "vif", vif))
            `uvm_fatal("I2C_ENV", "Failed to get virtual interface!")

        // Tạo agent_config và set vào config_db cho agent
        agent_cfg = new(.vif(vif), .is_active(UVM_ACTIVE));
        uvm_config_db#(i2c_agent_config)::set(this, "i2c_agent_h*", "agent_cfg", agent_cfg);

        i2c_agent_h = i2c_agent::type_id::create("i2c_agent_h", this);
    endfunction
endclass
