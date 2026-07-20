// ============================================================
// File : i2c_coverage.svh  — Industry Standard
// Thêm: CP_ADDR_EDGE, CX_RW_ADDR cross coverage
// ============================================================
class i2c_coverage extends uvm_subscriber #(i2c_seq_item);
    `uvm_component_utils(i2c_coverage)

    // Sampling variables
    bit [6:0] slave_addr;
    bit       rw;
    bit [7:0] data_wr;

    covergroup i2c_cov;

        // ---- Coverpoint: địa chỉ slave (8 auto bins) ----
        CP_ADDR: coverpoint slave_addr {
            option.auto_bin_max = 8;
        }

        // ---- Coverpoint: địa chỉ biên (quan trọng nhất) ----
        CP_ADDR_EDGE: coverpoint slave_addr {
            bins ADDR_MIN    = {7'h08};            // địa chỉ nhỏ nhất hợp lệ
            bins ADDR_MAX    = {7'h77};            // địa chỉ lớn nhất hợp lệ
            bins ADDR_RANDOM = {[7'h09 : 7'h76]}; // khoảng giữa
        }

        // ---- Coverpoint: hướng transaction ----
        CP_RW: coverpoint rw {
            bins WRITE = {1'b0};
            bins READ  = {1'b1};
        }

        // ---- Coverpoint: giá trị data write ----
        CP_DATA: coverpoint data_wr {
            bins ZERO     = {8'h00};           // all zeros
            bins MAX      = {8'hFF};           // all ones
            bins MID_LOW  = {[8'h01 : 8'h7F]}; // lower half
            bins MID_HIGH = {[8'h80 : 8'hFE]}; // upper half
        }

        // ---- Cross: hướng × data (8 bins) ----
        CX_RW_DATA: cross CP_RW, CP_DATA;

        // ---- Cross: hướng × địa chỉ biên (6 bins) ----
        CX_RW_ADDR: cross CP_RW, CP_ADDR_EDGE;

    endgroup

    // Thống kê coverage real-time
    int total_samples;

    function new(string name, uvm_component parent);
        super.new(name, parent);
        i2c_cov     = new();
        total_samples = 0;
    endfunction

    function void write(i2c_seq_item t);
        slave_addr = t.slave_addr;
        rw         = t.rw;
        data_wr    = t.data_wr;
        i2c_cov.sample();
        total_samples++;
    endfunction

    function void report_phase(uvm_phase phase);
        `uvm_info("I2C_COV", "============ COVERAGE REPORT ============", UVM_NONE)
        `uvm_info("I2C_COV", $sformatf("  Total samples : %0d", total_samples), UVM_NONE)
        `uvm_info("I2C_COV", $sformatf("  i2c_cov       : %.2f%%",
            i2c_cov.get_coverage()), UVM_NONE)
        `uvm_info("I2C_COV", "=========================================", UVM_NONE)
    endfunction
endclass
