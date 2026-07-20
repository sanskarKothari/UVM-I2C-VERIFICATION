// ============================================================
// File : i2c_agent_config.svh
// Pattern từ TDPRAM: config object gói vif + is_active
// Truyền qua config_db thay vì truyền vif trực tiếp
// → Driver, Monitor lấy vif qua config, không cần config_db riêng
// ============================================================
class i2c_agent_config;
    virtual i2c_interface     vif;
    protected uvm_active_passive_enum is_active;

    function new(
        virtual i2c_interface         vif,
        uvm_active_passive_enum       is_active = UVM_ACTIVE
    );
        this.vif       = vif;
        this.is_active = is_active;
    endfunction

    function uvm_active_passive_enum get_is_active();
        return is_active;
    endfunction
endclass
