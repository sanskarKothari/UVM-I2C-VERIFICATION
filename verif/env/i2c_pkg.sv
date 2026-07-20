// ============================================================
// File : verif/env/i2c_pkg.sv
// QUAN TRỌNG: include theo đúng dependency order
//   1. Config (không depend vào gì)
//   2. seq_item (được dùng bởi driver, monitor, scoreboard, coverage)
//   3. sequencer
//   4. driver, monitors (dùng seq_item)
//   5. coverage, scoreboard (dùng seq_item)
//   6. agent, env
//   7. sequences (dùng seq_item)
//   8. tests
// ============================================================
package i2c_pkg;
    `include "uvm_macros.svh"
    import uvm_pkg::*;

    // 1. Config
    `include "i2c_agent_config.svh"

    // 2. Seq item — PHẢI trước tất cả file dùng nó
    `include "i2c_seq_item.svh"

    // 3. Sequencer
    `include "i2c_sequencer.svh"

    // 4. Driver + Monitors
    `include "i2c_driver.svh"
    `include "i2c_input_monitor.svh"
    `include "i2c_output_monitor.svh"

    // 5. Coverage + Scoreboard
    `include "i2c_coverage.svh"
    `include "i2c_scoreboard.svh"

    // 6. Agent + Env
    `include "i2c_agent.svh"
    `include "i2c_env.svh"

    // 7. Sequences
    `include "i2c_sequence.svh"

    // 8. Tests
    `include "i2c_test.svh"

endpackage
