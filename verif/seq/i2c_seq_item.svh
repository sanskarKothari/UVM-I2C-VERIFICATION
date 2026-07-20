// ============================================================
// File : i2c_seq_item.svh  — Industry Standard
// Thêm: nhiều constraint modes, weight distribution
// ============================================================
class i2c_seq_item extends uvm_sequence_item;
    `uvm_object_utils(i2c_seq_item)

    // ---- Stimulus (rand) ----
    rand bit [6:0] slave_addr;
    rand bit       rw;
    rand bit [7:0] data_wr;

    // ---- Response (driven by monitor) ----
    bit [7:0] data_rd;
    bit       done;
    bit       ack_err;

    // ---- Constraint: địa chỉ hợp lệ theo I2C spec ----
    // 0x00–0x07 và 0x78–0x7F là reserved
    constraint c_valid_addr {
        slave_addr inside {[7'h08 : 7'h77]};
    }

    // ---- Constraint: phân phối địa chỉ có trọng số ----
    // Ưu tiên test địa chỉ biên (0x08, 0x77) nhiều hơn
    constraint c_addr_dist {
        slave_addr dist {
            7'h08            := 15,   // địa chỉ min — biên quan trọng
            7'h77            := 15,   // địa chỉ max — biên quan trọng
            [7'h09 : 7'h76]  := 70    // địa chỉ giữa — random bình thường
        };
    }

    // ---- Constraint: phân phối data có trọng số ----
    // Ưu tiên các giá trị biên (0x00, 0xFF) để cover nhanh hơn
    constraint c_data_dist {
        data_wr dist {
            8'h00            := 10,   // all zeros — corner case
            8'hFF            := 10,   // all ones  — corner case
            8'hAA            := 5,    // alternating 10101010
            8'h55            := 5,    // alternating 01010101
            [8'h01 : 8'hFE]  := 70    // random giữa
        };
    }

    // ---- Constraint: phân phối rw 50/50 ----
    constraint c_rw_balanced {
        rw dist { 1'b0 := 50, 1'b1 := 50 };
    }

    function new(string name = "i2c_seq_item");
        super.new(name);
    endfunction

    function void do_copy(uvm_object rhs);
        i2c_seq_item RHS;
        if (rhs == null)
            `uvm_fatal("I2C_SEQ_ITEM", "do_copy: null pointer")
        super.do_copy(rhs);
        if (!$cast(RHS, rhs))
            `uvm_fatal("I2C_SEQ_ITEM", "do_copy: wrong type")
        RHS.slave_addr = slave_addr;
        RHS.rw         = rw;
        RHS.data_wr    = data_wr;
        RHS.data_rd    = data_rd;
        RHS.done       = done;
        RHS.ack_err    = ack_err;
    endfunction

    function bit do_compare(uvm_object rhs, uvm_comparer comparer);
        i2c_seq_item RHS;
        if (rhs == null)
            `uvm_fatal("I2C_SEQ_ITEM", "do_compare: null pointer")
        if (!$cast(RHS, rhs)) return 0;
        return super.do_compare(rhs, comparer) &&
               (RHS.slave_addr == slave_addr)  &&
               (RHS.rw         == rw)          &&
               (RHS.data_wr    == data_wr);
    endfunction

    function string convert2string();
        return $sformatf(
            "addr=0x%02h | rw=%0b(%s) | wr=0x%02h | rd=0x%02h | ack_err=%0b",
            slave_addr, rw, rw ? "RD" : "WR", data_wr, data_rd, ack_err
        );
    endfunction
endclass
