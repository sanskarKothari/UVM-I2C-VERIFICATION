// ============================================================
// File : i2c_test.svh  — Industry Standard (5-Day Plan)
// ============================================================

// ============================================================
// Base test — tất cả tests kế thừa từ đây
// ============================================================
class i2c_base_test extends uvm_test;
    `uvm_component_utils(i2c_base_test)

    i2c_env i2c_env_h;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        virtual i2c_interface vif;
        if (!uvm_config_db#(virtual i2c_interface)::get(this, "", "vif", vif))
            `uvm_fatal("I2C_TEST", "Failed to get virtual interface!")
        uvm_config_db#(virtual i2c_interface)::set(this, "i2c_env_h*", "vif", vif);
        i2c_env_h = i2c_env::type_id::create("i2c_env_h", this);
    endfunction

    // Shortcut lấy sequencer
    function i2c_sequencer get_sequencer();
        return i2c_env_h.i2c_agent_h.i2c_sequencer_h;
    endfunction

    function void end_of_elaboration_phase(uvm_phase phase);
        uvm_top.print_topology();
    endfunction
endclass

// ============================================================
// NGÀY 1 — Sanity Tests
// ============================================================

class i2c_write_test extends i2c_base_test;
    `uvm_component_utils(i2c_write_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        i2c_write_sequence seq;
        seq = i2c_write_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY1: i2c_write_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class i2c_read_test extends i2c_base_test;
    `uvm_component_utils(i2c_read_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        i2c_read_sequence seq;
        seq = i2c_read_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY1: i2c_read_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class i2c_boundary_test extends i2c_base_test;
    `uvm_component_utils(i2c_boundary_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        i2c_boundary_sequence seq;
        seq = i2c_boundary_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY1: i2c_boundary_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class i2c_alternating_test extends i2c_base_test;
    `uvm_component_utils(i2c_alternating_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        i2c_alternating_sequence seq;
        seq = i2c_alternating_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY1: i2c_alternating_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

// ============================================================
// NGÀY 2 — Constrained Random Tests
// ============================================================

class i2c_random_test extends i2c_base_test;
    `uvm_component_utils(i2c_random_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        i2c_random_sequence seq;
        seq = i2c_random_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY2: i2c_random_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class i2c_stress_test extends i2c_base_test;
    `uvm_component_utils(i2c_stress_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        i2c_stress_sequence seq;
        seq = i2c_stress_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY2: i2c_stress_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class i2c_addr_sweep_test extends i2c_base_test;
    `uvm_component_utils(i2c_addr_sweep_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        i2c_addr_sweep_sequence seq;
        seq = i2c_addr_sweep_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY2: i2c_addr_sweep_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

// ============================================================
// NGÀY 3 — Coverage Closure Tests
// ============================================================

class i2c_full_coverage_test extends i2c_base_test;
    `uvm_component_utils(i2c_full_coverage_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        i2c_full_coverage_sequence seq;
        seq = i2c_full_coverage_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY3: i2c_full_coverage_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class i2c_back2back_test extends i2c_base_test;
    `uvm_component_utils(i2c_back2back_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        i2c_back2back_sequence seq;
        seq = i2c_back2back_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY3: i2c_back2back_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass

class i2c_data_pattern_test extends i2c_base_test;
    `uvm_component_utils(i2c_data_pattern_test)
    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction
    task run_phase(uvm_phase phase);
        i2c_data_pattern_sequence seq;
        seq = i2c_data_pattern_sequence::type_id::create("seq");
        phase.raise_objection(this);
        `uvm_info("TEST", "=== DAY3: i2c_data_pattern_test ===", UVM_NONE)
        seq.start(get_sequencer());
        phase.drop_objection(this);
    endtask
endclass
