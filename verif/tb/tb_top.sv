// ============================================================
// File : tb_top.sv
// Pattern TDPRAM: top.sv — tạo interface, DUT, set config_db, run_test
// ============================================================
`timescale 1ns/1ps

module tb_top;
    `include "uvm_macros.svh"
    import uvm_pkg::*;
    import i2c_pkg::*;

    // ---- Interface instance ----
    i2c_interface tif();

    // ---- Pullup resistors (I2C open-drain) ----
    pullup(tif.scl);
    pullup(tif.sda);

    // ---- DUT ----
    i2c_master DUT (
        .clk        (tif.clk),
        .rst_n      (tif.rst_n),
        .slave_addr (tif.slave_addr),
        .data_wr    (tif.data_wr),
        .rw         (tif.rw),
        .start_sig  (tif.start_sig),
        .data_rd    (tif.data_rd),
        .busy       (tif.busy),
        .done       (tif.done),
        .ack_err    (tif.ack_err),
        .scl        (tif.scl),
        .sda        (tif.sda)
    );

    // ---- I2C Slave Model ----
    i2c_slave_model #(
        .SLAVE_ADDR (7'h49),
        .READ_DATA  (8'hAB),
        .ANY_ADDR   (1)
    ) slave_model (
        .scl (tif.scl),
        .sda (tif.sda)
    );

    // ---- UVM kickoff ----
    initial begin
        uvm_config_db #(virtual i2c_interface)::set(null, "*", "vif", tif);
        run_test();
    end

    // ---- Waveform dump ----
    initial begin
        $dumpfile("i2c_tb.vcd");
        $dumpvars(0, tb_top);
    end
endmodule
