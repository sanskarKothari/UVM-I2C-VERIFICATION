// ============================================================
// File : i2c_driver.svh
// Pattern từ TDPRAM: lấy vif qua agent_config thay vì config_db trực tiếp
// ============================================================
class i2c_driver extends uvm_driver #(i2c_seq_item);
    `uvm_component_utils(i2c_driver)

    virtual i2c_interface vif;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    // Pattern TDPRAM: lấy agent_config trước, rồi lấy vif từ config
    function void build_phase(uvm_phase phase);
        i2c_agent_config agent_cfg;
        if (!uvm_config_db#(i2c_agent_config)::get(this, "", "agent_cfg", agent_cfg))
            `uvm_fatal("I2C_DRIVER", "Failed to get i2c_agent_config!")
        vif = agent_cfg.vif;
    endfunction

    task run_phase(uvm_phase phase);
        i2c_seq_item req;
        vif.reset_dut();
        forever begin
            seq_item_port.get_next_item(req);
            `uvm_info("I2C_DRIVER",
                $sformatf("Driving: %s", req.convert2string()), UVM_MEDIUM)
            vif.send_req(req.slave_addr, req.rw, req.data_wr);
            seq_item_port.item_done();
        end
    endtask
endclass
