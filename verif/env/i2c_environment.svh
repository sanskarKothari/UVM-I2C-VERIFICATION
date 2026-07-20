// ============================================================
// File : i2c_environment.svh
// Mô tả: Environment - kết nối Agent + Coverage + Scoreboard
//
// Sửa lỗi từ sfifo_environment:
//   - connect_phase: kết nối đúng output_port tới scoreboard
//   - Không kết nối nhầm input_port vào scoreboard.analysis_export
// ============================================================
class i2c_environment extends uvm_env;
    `uvm_component_utils(i2c_environment)

    i2c_agent      i2c_agent_h;
    i2c_coverage   i2c_coverage_h;
    i2c_scoreboard i2c_scoreboard_h;

    function new(string name, uvm_component parent);
        super.new(name, parent);
    endfunction

    function void build_phase(uvm_phase phase);
        i2c_agent_h      = i2c_agent::type_id::create("i2c_agent_h", this);
        i2c_coverage_h   = i2c_coverage::type_id::create("i2c_coverage_h", this);
        i2c_scoreboard_h = i2c_scoreboard::type_id::create("i2c_scoreboard_h", this);
    endfunction

    function void connect_phase(uvm_phase phase);
        // input_port (stimulus) → Coverage để sample coverpoints
        i2c_agent_h.i2c_monitor_h.input_port.connect(
            i2c_coverage_h.analysis_export
        );

        // input_port (stimulus) → Scoreboard input FIFO để giữ expected
        i2c_agent_h.i2c_monitor_h.input_port.connect(
            i2c_scoreboard_h.input_port.analysis_export
        );

        // output_port (result) → Scoreboard write() để so sánh
        // Sửa lỗi sfifo: dùng output_port, không dùng input_port
        i2c_agent_h.i2c_monitor_h.output_port.connect(
            i2c_scoreboard_h.analysis_export
        );
    endfunction
endclass
