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

// ============================================================
module i2c_master (
    input            clk,
    input            rst_n,
    input      [6:0] slave_addr,
    input      [7:0] data_wr,
    input            rw,          // 0=Write, 1=Read
    input            start_sig,

    output reg [7:0] data_rd,
    output reg       busy,
    output reg       done,
    output reg       ack_err,

    output reg       scl,
    inout            sda
);
    wire i2c_tick;
    clk_divider #(.DIVIDER(68)) u_clk (
        .clk(clk), .rst_n(rst_n), .tick(i2c_tick)
    );

    reg sda_out;
    reg sda_oe;
    assign sda = sda_oe ? sda_out : 1'bz;

    localparam [2:0]
        IDLE  = 3'd0,
        START = 3'd1,
        ADDR  = 3'd2,
        ACK1  = 3'd3,
        DATA  = 3'd4,
        ACK2  = 3'd5,
        STOP  = 3'd6;

    reg [2:0] state;
    reg [1:0] phase;
    reg [3:0] bit_cnt;
    reg [7:0] shift_reg;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            state     <= IDLE;
            phase     <= 2'd0;
            bit_cnt   <= 4'd0;
            scl       <= 1'b1;
            sda_out   <= 1'b1;
            sda_oe    <= 1'b1;
            busy      <= 1'b0;
            done      <= 1'b0;
            ack_err   <= 1'b0;
            data_rd   <= 8'd0;
            shift_reg <= 8'd0;
        end else if (i2c_tick) begin
            case (state)

                IDLE: begin
                    scl     <= 1'b1;
                    sda_out <= 1'b1;
                    sda_oe  <= 1'b1;
                    done    <= 1'b0;
                    ack_err <= 1'b0;
                    if (start_sig) begin
                        busy      <= 1'b1;
                        state     <= START;
                        phase     <= 2'd0;
                        shift_reg <= {slave_addr, rw};
                    end else
                        busy <= 1'b0;
                end

                START: begin
                    case (phase)
                        2'd0: begin sda_oe<=1; sda_out<=1; scl<=1; phase<=2'd1; end
                        2'd1: begin sda_out<=0; phase<=2'd2; end
                        2'd2: begin scl<=0; phase<=2'd0; state<=ADDR; bit_cnt<=4'd7; end
                        default: phase<=2'd0;
                    endcase
                end

                ADDR: begin
                    sda_oe <= 1'b1;
                    case (phase)
                        2'd0: begin sda_out<=shift_reg[bit_cnt]; scl<=0; phase<=2'd1; end
                        2'd1: begin scl<=1; phase<=2'd2; end
                        2'd2: begin scl<=1; phase<=2'd3; end
                        2'd3: begin
                            scl<=0; phase<=2'd0;
                            if (bit_cnt==4'd0) state<=ACK1;
                            else bit_cnt<=bit_cnt-4'd1;
                        end
                        default: phase<=2'd0;
                    endcase
                end

                ACK1: begin
                    case (phase)
                        2'd0: begin sda_oe<=0; scl<=0; phase<=2'd1; end
                        2'd1: begin scl<=1; phase<=2'd2; end
                        2'd2: begin ack_err<=sda; scl<=1; phase<=2'd3; end
                        2'd3: begin scl<=0; phase<=2'd0; bit_cnt<=4'd7; state<=DATA; end
                        default: phase<=2'd0;
                    endcase
                end

                DATA: begin
                    if (rw == 1'b0) begin  // Write
                        sda_oe <= 1'b1;
                        case (phase)
                            2'd0: begin sda_out<=data_wr[bit_cnt]; scl<=0; phase<=2'd1; end
                            2'd1: begin scl<=1; phase<=2'd2; end
                            2'd2: begin scl<=1; phase<=2'd3; end
                            2'd3: begin
                                scl<=0; phase<=2'd0;
                                if (bit_cnt==4'd0) state<=ACK2;
                                else bit_cnt<=bit_cnt-4'd1;
                            end
                            default: phase<=2'd0;
                        endcase
                    end else begin  // Read
                        sda_oe <= 1'b0;
                        case (phase)
                            2'd0: begin scl<=0; phase<=2'd1; end
                            2'd1: begin scl<=1; phase<=2'd2; end
                            2'd2: begin shift_reg[bit_cnt]<=sda; scl<=1; phase<=2'd3; end
                            2'd3: begin
                                scl<=0; phase<=2'd0;
                                if (bit_cnt==4'd0) begin
                                    data_rd<=shift_reg; state<=ACK2;
                                end else
                                    bit_cnt<=bit_cnt-4'd1;
                            end
                            default: phase<=2'd0;
                        endcase
                    end
                end

                ACK2: begin
                    case (phase)
                        2'd0: begin
                            sda_oe<=1;
                            sda_out<=(rw==1'b1) ? 1'b1 : 1'b0;
                            scl<=0; phase<=2'd1;
                        end
                        2'd1: begin scl<=1; phase<=2'd2; end
                        2'd2: begin scl<=1; phase<=2'd3; end
                        2'd3: begin scl<=0; phase<=2'd0; state<=STOP; end
                        default: phase<=2'd0;
                    endcase
                end

                STOP: begin
                    case (phase)
                        2'd0: begin sda_oe<=1; sda_out<=0; scl<=0; phase<=2'd1; end
                        2'd1: begin scl<=1; phase<=2'd2; end
                        2'd2: begin sda_out<=1; phase<=2'd3; end
                        2'd3: begin busy<=0; done<=1; state<=IDLE; phase<=2'd0; end
                        default: phase<=2'd0;
                    endcase
                end

                default: state <= IDLE;
            endcase
        end
    end
endmodule
