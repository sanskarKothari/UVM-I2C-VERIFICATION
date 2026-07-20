// ============================================================
// File : i2c_sequence.svh  — Industry Standard (5-Day Plan)
// ============================================================

// ============================================================
// Base sequence — helper task dùng chung
// ============================================================
class i2c_base_sequence extends uvm_sequence #(i2c_seq_item);
    `uvm_object_utils(i2c_base_sequence)

    function new(string name = "i2c_base_sequence");
        super.new(name);
    endfunction

    // Gửi 1 directed transaction với giá trị cụ thể
    task send_directed(input bit rw_val, input bit [7:0] data_val,
                       input bit [6:0] addr_val = 7'h49);
        i2c_seq_item req;
        req = i2c_seq_item::type_id::create("req_d");
        start_item(req);
        if (!req.randomize() with {
            rw         == rw_val;
            data_wr    == data_val;
            slave_addr == addr_val;
        }) `uvm_fatal("SEQ", "randomize failed")
        finish_item(req);
    endtask

    // Gửi 1 fully random transaction (với constraint hiện tại của item)
    task send_random();
        i2c_seq_item req;
        req = i2c_seq_item::type_id::create("req_r");
        start_item(req);
        if (!req.randomize()) `uvm_fatal("SEQ", "randomize failed")
        finish_item(req);
    endtask

    task body();
    endtask
endclass

// ============================================================
// NGÀY 1 — i2c_write_sequence
// Directed writes: boundary + random
// ============================================================
class i2c_write_sequence extends i2c_base_sequence;
    `uvm_object_utils(i2c_write_sequence)
    int unsigned num_transactions = 10;

    function new(string name = "i2c_write_sequence");
        super.new(name);
    endfunction

    task body();
        i2c_seq_item req;
        `uvm_info("I2C_SEQ", "*** WRITE SEQUENCE ***", UVM_LOW)
        // Directed boundary
        send_directed(1'b0, 8'h00);   // data = 0x00
        send_directed(1'b0, 8'hFF);   // data = 0xFF
        send_directed(1'b0, 8'hAA);   // walking pattern
        send_directed(1'b0, 8'h55);   // walking pattern
        // Random writes
        repeat (num_transactions) begin
            req = i2c_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { rw == 1'b0; })
                `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass

// ============================================================
// NGÀY 1 — i2c_read_sequence
// ============================================================
class i2c_read_sequence extends i2c_base_sequence;
    `uvm_object_utils(i2c_read_sequence)
    int unsigned num_transactions = 10;

    function new(string name = "i2c_read_sequence");
        super.new(name);
    endfunction

    task body();
        i2c_seq_item req;
        `uvm_info("I2C_SEQ", "*** READ SEQUENCE ***", UVM_LOW)
        // Directed
        send_directed(1'b1, 8'h00);
        send_directed(1'b1, 8'hFF);
        // Random reads
        repeat (num_transactions) begin
            req = i2c_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { rw == 1'b1; })
                `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass

// ============================================================
// NGÀY 1 — i2c_boundary_sequence
// Tất cả corner cases: địa chỉ biên × data biên × rw
// ============================================================
class i2c_boundary_sequence extends i2c_base_sequence;
    `uvm_object_utils(i2c_boundary_sequence)

    function new(string name = "i2c_boundary_sequence");
        super.new(name);
    endfunction

    task body();
        `uvm_info("I2C_SEQ", "*** BOUNDARY SEQUENCE ***", UVM_LOW)
        // Địa chỉ min × data biên × cả 2 hướng
        send_directed(1'b0, 8'h00, 7'h08);  // Write 0x00 to addr_min
        send_directed(1'b0, 8'hFF, 7'h08);  // Write 0xFF to addr_min
        send_directed(1'b1, 8'h00, 7'h08);  // Read  from addr_min
        // Địa chỉ max × data biên × cả 2 hướng
        send_directed(1'b0, 8'h00, 7'h77);  // Write 0x00 to addr_max
        send_directed(1'b0, 8'hFF, 7'h77);  // Write 0xFF to addr_max
        send_directed(1'b1, 8'hFF, 7'h77);  // Read  from addr_max
        // Data patterns
        send_directed(1'b0, 8'hAA, 7'h49);  // 10101010 — walking 1
        send_directed(1'b0, 8'h55, 7'h49);  // 01010101 — walking 0
    endtask
endclass

// ============================================================
// NGÀY 1 — i2c_alternating_sequence
// ============================================================
class i2c_alternating_sequence extends i2c_base_sequence;
    `uvm_object_utils(i2c_alternating_sequence)
    int unsigned num_pairs = 10;

    function new(string name = "i2c_alternating_sequence");
        super.new(name);
    endfunction

    task body();
        i2c_seq_item req;
        `uvm_info("I2C_SEQ", "*** ALTERNATING W/R SEQUENCE ***", UVM_LOW)
        // Boundary pairs trước
        send_directed(1'b0, 8'h00); send_directed(1'b1, 8'h00);
        send_directed(1'b0, 8'hFF); send_directed(1'b1, 8'hFF);
        // Random pairs
        repeat (num_pairs) begin
            req = i2c_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { rw == 1'b0; })
                `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
            req = i2c_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with { rw == 1'b1; })
                `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass

// ============================================================
// NGÀY 2 — i2c_random_sequence
// Constrained random với boundary embedded
// ============================================================
class i2c_random_sequence extends i2c_base_sequence;
    `uvm_object_utils(i2c_random_sequence)
    int unsigned num_transactions = 50;

    function new(string name = "i2c_random_sequence");
        super.new(name);
    endfunction

    task body();
        i2c_seq_item req;
        `uvm_info("I2C_SEQ", $sformatf(
            "*** RANDOM: 4 directed + %0d random ***", num_transactions), UVM_LOW)

        // Boundary trước (đảm bảo ZERO+MAX bins luôn covered)
        send_directed(1'b0, 8'h00); send_directed(1'b1, 8'h00);
        send_directed(1'b0, 8'hFF); send_directed(1'b1, 8'hFF);

        // Constrained random với addr/data distribution
        repeat (num_transactions) begin
            req = i2c_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize()) `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass

// ============================================================
// NGÀY 2 — i2c_stress_sequence
// Nhiều transactions liên tiếp để test stability
// ============================================================
class i2c_stress_sequence extends i2c_base_sequence;
    `uvm_object_utils(i2c_stress_sequence)
    int unsigned num_transactions = 100;

    function new(string name = "i2c_stress_sequence");
        super.new(name);
    endfunction

    task body();
        i2c_seq_item req;
        `uvm_info("I2C_SEQ", $sformatf(
            "*** STRESS: %0d rapid transactions ***", num_transactions), UVM_LOW)
        repeat (num_transactions) begin
            req = i2c_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize()) `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass

// ============================================================
// NGÀY 2 — i2c_addr_sweep_sequence
// Quét toàn bộ 112 địa chỉ hợp lệ (0x08–0x77)
// ============================================================
class i2c_addr_sweep_sequence extends i2c_base_sequence;
    `uvm_object_utils(i2c_addr_sweep_sequence)

    function new(string name = "i2c_addr_sweep_sequence");
        super.new(name);
    endfunction

    task body();
        i2c_seq_item req;
        `uvm_info("I2C_SEQ", "*** ADDR SWEEP: 0x08 to 0x77 ***", UVM_LOW)
        // Write sweep
        for (int addr = 7'h08; addr <= 7'h77; addr++) begin
            req = i2c_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize() with {
                slave_addr == addr[6:0];
                rw         == 1'b0;
            }) `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
        // Read sweep (subset — địa chỉ biên)
        send_directed(1'b1, 8'h00, 7'h08);
        send_directed(1'b1, 8'h00, 7'h40);
        send_directed(1'b1, 8'h00, 7'h77);
    endtask
endclass

// ============================================================
// NGÀY 3 — i2c_back2back_sequence
// Transactions liên tiếp không có gap (stress slave model)
// ============================================================
class i2c_back2back_sequence extends i2c_base_sequence;
    `uvm_object_utils(i2c_back2back_sequence)
    int unsigned num_transactions = 50;

    function new(string name = "i2c_back2back_sequence");
        super.new(name);
    endfunction

    task body();
        i2c_seq_item req;
        `uvm_info("I2C_SEQ", $sformatf(
            "*** BACK2BACK: %0d transactions ***", num_transactions), UVM_LOW)
        send_directed(1'b0, 8'h00); send_directed(1'b1, 8'h00);
        send_directed(1'b0, 8'hFF); send_directed(1'b1, 8'hFF);
        repeat (num_transactions) begin
            req = i2c_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize()) `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass

// ============================================================
// NGÀY 3 — i2c_data_pattern_sequence
// Walking-1, Walking-0, Checkerboard
// ============================================================
class i2c_data_pattern_sequence extends i2c_base_sequence;
    `uvm_object_utils(i2c_data_pattern_sequence)

    function new(string name = "i2c_data_pattern_sequence");
        super.new(name);
    endfunction

    task body();
        `uvm_info("I2C_SEQ", "*** DATA PATTERNS: walking-1, walking-0, checker ***", UVM_LOW)
        // Walking-1: 00000001, 00000010, 00000100 ...
        for (int i = 0; i < 8; i++)
            send_directed(1'b0, (8'h01 << i));
        // Walking-0: 11111110, 11111101, 11111011 ...
        for (int i = 0; i < 8; i++)
            send_directed(1'b0, ~(8'h01 << i));
        // Checkerboard
        send_directed(1'b0, 8'hAA); send_directed(1'b0, 8'h55);
        // Read các pattern trên
        send_directed(1'b1, 8'h00, 7'h08);
        send_directed(1'b1, 8'h00, 7'h77);
    endtask
endclass

// ============================================================
// NGÀY 4/5 — i2c_full_coverage_sequence
// Guaranteed 100% coverage: directed + heavy random
// ============================================================
class i2c_full_coverage_sequence extends i2c_base_sequence;
    `uvm_object_utils(i2c_full_coverage_sequence)
    int unsigned num_random = 50;

    function new(string name = "i2c_full_coverage_sequence");
        super.new(name);
    endfunction

    task body();
        i2c_seq_item req;
        `uvm_info("I2C_SEQ", "*** FULL COVERAGE SEQUENCE ***", UVM_LOW)

        // --- Địa chỉ biên × hướng --- cover CX_RW_ADDR
        send_directed(1'b0, 8'h12, 7'h08);  // Write addr_min
        send_directed(1'b1, 8'h12, 7'h08);  // Read  addr_min
        send_directed(1'b0, 8'h12, 7'h77);  // Write addr_max
        send_directed(1'b1, 8'h12, 7'h77);  // Read  addr_max

        // --- Data biên × hướng --- cover CP_DATA + CX_RW_DATA
        send_directed(1'b0, 8'h00);   // Write ZERO
        send_directed(1'b1, 8'h00);   // Read  ZERO
        send_directed(1'b0, 8'hFF);   // Write MAX
        send_directed(1'b1, 8'hFF);   // Read  MAX
        send_directed(1'b0, 8'h55);   // Write MID_LOW
        send_directed(1'b1, 8'h55);   // Read  MID_LOW
        send_directed(1'b0, 8'hAA);   // Write MID_HIGH
        send_directed(1'b1, 8'hAA);   // Read  MID_HIGH

        // --- Random để fill CP_ADDR auto-bins ---
        repeat (num_random) begin
            req = i2c_seq_item::type_id::create("req");
            start_item(req);
            if (!req.randomize()) `uvm_fatal("SEQ", "randomize failed")
            finish_item(req);
        end
    endtask
endclass
