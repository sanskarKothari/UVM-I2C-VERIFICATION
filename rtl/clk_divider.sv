// ============================================================
// File : i2c_master.v
// Board: Sipeed Tang Nano 20K (27MHz)
// I2C  : Standard Mode 100kHz
// ============================================================
module clk_divider #(
    parameter DIVIDER = 68   // 27MHz / 68 / 4phase = ~99kHz
)(
    input      clk,
    input      rst_n,
    output reg tick
);
    reg [7:0] count;
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            count <= 8'd0;
            tick  <= 1'b0;
        end else if (count == DIVIDER - 1) begin
            count <= 8'd0;
            tick  <= 1'b1;
        end else begin
            count <= count + 8'd1;
            tick  <= 1'b0;
        end
    end
endmodule