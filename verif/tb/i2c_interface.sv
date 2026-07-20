// ============================================================
// File : i2c_interface.sv
// Pattern TDPRAM:
//   - Interface lưu handle của monitor (input + output)
//   - always block gọi callback vào monitor
//   - Tasks reset_dut() và send_req() cho driver
// ============================================================
`timescale 1ns/1ps

interface i2c_interface;
    `include "uvm_macros.svh"
    import uvm_pkg::*;
    import i2c_pkg::*;

    // ---- DUT Signals ----
    logic        clk;
    logic        rst_n;
    logic [6:0]  slave_addr;
    logic [7:0]  data_wr;
    logic        rw;
    logic        start_sig;
    logic [7:0]  data_rd;
    logic        busy;
    logic        done;
    logic        ack_err;
    wire         scl;
    wire         sda;

    // ---- Clock generator ----
    initial begin
        clk = 1'b0;
        forever #18.52 clk = ~clk; // ~27 MHz
    end

    // ============================================================
    // Pattern TDPRAM: Monitor handles
    // Interface giữ reference tới monitor objects
    // Monitor.connect_phase() sẽ set các handle này
    // ============================================================
    i2c_input_monitor  i2c_input_monitor_h;
    i2c_output_monitor i2c_output_monitor_h;

    // ---- Snapshot registers (capture tại start_sig, dùng khi done) ----
    logic [6:0] snap_addr;
    logic       snap_rw;
    logic [7:0] snap_data_wr;

    // ============================================================
    // Pattern TDPRAM: always block gọi callback vào monitor
    // Input monitor: capture stimulus khi start_sig rising
    // ============================================================
    initial begin
        forever begin
            @(posedge start_sig);
            snap_addr    = slave_addr;
            snap_rw      = rw;
            snap_data_wr = data_wr;
            if (i2c_input_monitor_h != null)
                i2c_input_monitor_h.write_to_monitor(snap_addr, snap_rw, snap_data_wr);
        end
    end

    // ============================================================
    // Output monitor: capture result khi done rising
    // ============================================================
    initial begin
        forever begin
            @(posedge done);
            @(posedge clk); // 1 clk để data_rd ổn định
            if (i2c_output_monitor_h != null)
                i2c_output_monitor_h.write_to_monitor(
                    snap_addr, snap_rw, snap_data_wr,
                    data_rd, ack_err
                );
        end
    end

    // ============================================================
    // Task: reset_dut — pattern TDPRAM: reset_tdpram()
    // ============================================================
    task reset_dut();
        rst_n     = 1'b0;
        start_sig = 1'b0;
        slave_addr = 7'h00;
        data_wr   = 8'h00;
        rw        = 1'b0;
        repeat(5) @(posedge clk);
        rst_n = 1'b1;
        repeat(2) @(posedge clk);
        `uvm_info("I2C_IF", "DUT Reset done", UVM_MEDIUM)
    endtask

    // ============================================================
    // Task: send_req — pattern TDPRAM: write_and_read_port_A()
    // Driver gọi task này để drive 1 transaction
    // ============================================================
    task send_req(
        input logic [6:0] addr,
        input logic       rw_i,
        input logic [7:0] wr_data
    );
        // Setup
        slave_addr = addr;
        rw         = rw_i;
        data_wr    = wr_data;

        // Pulse start_sig đủ dài để DUT sample được (> 1 i2c_tick = 68 clk)
        start_sig = 1'b1;
        repeat(80) @(posedge clk);
        start_sig = 1'b0;

        // Chờ busy lên (DUT đã nhận start)
        fork
            begin : wait_busy_high
                if (busy !== 1'b1) wait(busy === 1'b1);
            end
            begin : timeout_start
                repeat(300) @(posedge clk);
                if (busy !== 1'b1)
                    `uvm_error("I2C_IF", "TIMEOUT: busy never went HIGH after start_sig!")
            end
        join_any
        disable fork;

        // Chờ transaction kết thúc (busy xuống)
        fork
            begin : wait_busy_low
                if (busy !== 1'b0) wait(busy === 1'b0);
            end
            begin : timeout_done
                repeat(12000) @(posedge clk);
                if (busy !== 1'b0)
                    `uvm_error("I2C_IF", "TIMEOUT: busy never went LOW (transaction stuck?)")
            end
        join_any
        disable fork;

        // Bug A fix: gap 200 clk để slave reset về IDLE trước transaction tiếp theo
        repeat(200) @(posedge clk);
    endtask

endinterface


// ============================================================
// I2C Slave Model v4
// Tất cả bugs đã được fix (xem comment chi tiết bên dưới)
// ============================================================
module i2c_slave_model #(
    parameter [6:0] SLAVE_ADDR = 7'h49,
    parameter [7:0] READ_DATA  = 8'hAB,
    parameter       ANY_ADDR   = 1
)(
    input  wire scl,
    inout  wire sda
);
    reg sda_drive;
    reg sda_active;
    assign sda = (sda_active && sda_drive) ? 1'b0 : 1'bz;

    localparam [2:0]
        S_IDLE     = 3'd0,
        S_ADDR     = 3'd1,
        S_ADDR_ACK = 3'd2,
        S_DATA_WR  = 3'd3,
        S_DATA_ACK = 3'd4,
        S_DATA_RD  = 3'd5,
        S_RD_ACK   = 3'd6;

    reg [2:0] s_state;
    reg [7:0] s_shift;
    reg       s_rw;
    integer   i;

    task release_sda;
        sda_drive  = 1'b0;
        sda_active = 1'b0;
    endtask

    task go_idle;
        release_sda();
        s_state = S_IDLE;
        s_shift = 8'd0;
    endtask

    // ---- Bug C fix: Parallel STOP detector ----
    // STOP = SDA rising khi SCL HIGH → reset slave ngay lập tức
    initial begin
        forever begin
            @(posedge sda iff (scl === 1'b1));
            if (s_state !== S_IDLE) go_idle();
        end
    end

    // ---- Main FSM ----
    initial begin
        go_idle();
        forever begin
            case (s_state)

                S_IDLE: begin
                    @(negedge sda iff (scl === 1'b1)); // START condition
                    s_shift = 8'd0;
                    s_state = S_ADDR;
                end

                S_ADDR: begin
                    for (i = 7; i >= 0; i--) begin
                        @(posedge scl); #1;
                        s_shift[i] = sda;
                        if (s_state == S_IDLE) break;
                    end
                    if (s_state == S_IDLE) continue;
                    s_rw    = s_shift[0];
                    s_state = S_ADDR_ACK;
                end

                S_ADDR_ACK: begin
                    @(negedge scl); #2;
                    if (ANY_ADDR || (s_shift[7:1] == SLAVE_ADDR)) begin
                        sda_active = 1'b1;
                        sda_drive  = 1'b1;
                        @(posedge scl);
                        @(negedge scl); #2;
                        release_sda();
                        s_state = (s_rw == 1'b0) ? S_DATA_WR : S_DATA_RD;
                        s_shift = 8'd0;
                    end else begin
                        go_idle();
                    end
                end

                S_DATA_WR: begin
                    for (i = 7; i >= 0; i--) begin
                        @(posedge scl); #1;
                        s_shift[i] = sda;
                        if (s_state == S_IDLE) break;
                    end
                    if (s_state == S_IDLE) continue;
                    s_state = S_DATA_ACK;
                end

                S_DATA_ACK: begin
                    @(negedge scl); #2;
                    sda_active = 1'b1;
                    sda_drive  = 1'b1;
                    @(posedge scl);
                    @(negedge scl); #2;
                    release_sda();
                    go_idle();
                end

                // ---- Bug B fix: DATA_RD không dùng negedge để chuyển bit ----
                // Dùng level check + 1 full SCL cycle per bit
                S_DATA_RD: begin
                    sda_active = 1'b1;
                    for (i = 7; i >= 0; i--) begin
                        if (scl !== 1'b0) @(negedge scl);
                        #2;
                        // Bit=1 → thả SDA (pullup HIGH); Bit=0 → kéo SDA xuống
                        sda_drive = (READ_DATA[i] == 1'b1) ? 1'b0 : 1'b1;
                        @(posedge scl); #1;
                        @(negedge scl); #1;
                        if (s_state == S_IDLE) break;
                    end
                    release_sda();
                    if (s_state == S_IDLE) continue;
                    s_state = S_RD_ACK;
                end

                S_RD_ACK: begin
                    @(posedge scl);
                    @(negedge scl);
                    go_idle();
                end

                default: go_idle();
            endcase
        end
    end
endmodule
