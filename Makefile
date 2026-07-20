# ============================================================
# Makefile — I2C Master UVM Verification
# Tool    : ModelSim/Questa (Windows Git Bash)
# Chạy từ : thư mục gốc project (cùng cấp với Makefile)
# Output  : tất cả file sinh ra (ucdb, log...) vào sim/
# ============================================================
#
# Cấu trúc thư mục:
#   i2c_project/
#   ├── Makefile          ← chạy make ở đây
#   ├── VPLAN.md
#   ├── rtl/
#   │   └── i2c_master.sv
#   ├── verif/
#   │   ├── tb/           (tb_top.sv, i2c_interface.sv)
#   │   ├── env/          (i2c_pkg.sv, agent, monitor, ...)
#   │   ├── seq/          (i2c_seq_item.svh, i2c_sequence.svh)
#   │   └── test/         (i2c_test.svh)
#   └── sim/              ← tất cả output vào đây
#       ├── run.do
#       ├── work/
#       ├── *.ucdb
#       ├── transcript
#       └── coverage_report.txt
#
# ============================================================
# Cách dùng:
#   make compile
#   make simulate
#   make simulate TEST=i2c_write_test SEED=42
#   make regression_day1   (đến day5)
#   make coverage_report
#   make reproduce TEST=i2c_random_test SEED=4007
#   make clean
# ============================================================

TEST ?= i2c_random_test
SEED ?= 0

# Paths
RTL_DIR   = rtl
VERIF_DIR = verif
SIM_DIR   = sim

# Tất cả +incdir: env + seq + test (để `include tìm được .svh)
INCDIR = +incdir+../$(VERIF_DIR)/env \
         +incdir+../$(VERIF_DIR)/seq \
         +incdir+../$(VERIF_DIR)/test \
         +incdir+../$(VERIF_DIR)/tb

# ============================================================
# Compile — chạy 1 lần, output vào sim/work
# ============================================================
compile:
	cd $(SIM_DIR) && vlib work
	cd $(SIM_DIR) && vmap work work
	cd $(SIM_DIR) && vlog -sv ../$(RTL_DIR)/i2c_master.sv
	cd $(SIM_DIR) && vlog -sv $(INCDIR) ../$(VERIF_DIR)/env/i2c_pkg.sv
	cd $(SIM_DIR) && vlog -sv $(INCDIR) \
	    ../$(VERIF_DIR)/tb/i2c_interface.sv \
	    ../$(VERIF_DIR)/tb/tb_top.sv
	@echo === Compile OK ===

# ============================================================
# Simulate — 1 run, output ucdb vào sim/
# run.do save → sim/i2c_latest.ucdb
# Makefile copy thành sim/TEST_seedSEED.ucdb
# ============================================================
simulate:
	cd $(SIM_DIR) && vopt work.tb_top -o top_optimized +acc +cover=sbfec
	@echo set NoQuitOnFinish 1                              > $(SIM_DIR)/current_run.do
	@echo onbreak {resume}                                 >> $(SIM_DIR)/current_run.do
	@echo log /* -r                                        >> $(SIM_DIR)/current_run.do
	@echo run -all                                         >> $(SIM_DIR)/current_run.do
	@echo coverage save $(TEST)_seed$(SEED).ucdb           >> $(SIM_DIR)/current_run.do
	@echo quit                                             >> $(SIM_DIR)/current_run.do
	cd $(SIM_DIR) && vsim -c top_optimized \
	    +UVM_TESTNAME=$(TEST) \
	    +ntb_random_seed=$(SEED) \
	    -coverage \
	    -do "do $(CURDIR)/$(SIM_DIR)/current_run.do"
	@echo === Done: sim/$(TEST)_seed$(SEED).ucdb ===

# ============================================================
# Reproduce bug
# ============================================================
reproduce:
	@echo === REPRODUCING: TEST=$(TEST) SEED=$(SEED) ===
	$(MAKE) simulate TEST=$(TEST) SEED=$(SEED)

# ============================================================
# NGÀY 1 — Sanity Tests
# ============================================================
regression_day1:
	@echo ======== DAY 1 - SANITY ========
	$(MAKE) simulate TEST=i2c_write_test       SEED=1001
	$(MAKE) simulate TEST=i2c_read_test        SEED=1002
	$(MAKE) simulate TEST=i2c_boundary_test    SEED=1003
	$(MAKE) simulate TEST=i2c_alternating_test SEED=1004
	@echo === Day 1 done ===

# ============================================================
# NGÀY 2 — Constrained Random
# ============================================================
regression_day2:
	@echo ======== DAY 2 - RANDOM ========
	$(MAKE) simulate TEST=i2c_random_test     SEED=2001
	$(MAKE) simulate TEST=i2c_random_test     SEED=2002
	$(MAKE) simulate TEST=i2c_random_test     SEED=2003
	$(MAKE) simulate TEST=i2c_random_test     SEED=2004
	$(MAKE) simulate TEST=i2c_random_test     SEED=2005
	$(MAKE) simulate TEST=i2c_stress_test     SEED=2101
	$(MAKE) simulate TEST=i2c_stress_test     SEED=2102
	$(MAKE) simulate TEST=i2c_stress_test     SEED=2103
	$(MAKE) simulate TEST=i2c_addr_sweep_test SEED=2201
	$(MAKE) simulate TEST=i2c_addr_sweep_test SEED=2202
	@echo === Day 2 done ===

# ============================================================
# NGÀY 3 — Coverage Closure
# ============================================================
regression_day3:
	@echo ======== DAY 3 - COVERAGE CLOSURE ========
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=3001
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=3002
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=3003
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=3004
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=3005
	$(MAKE) simulate TEST=i2c_back2back_test     SEED=3101
	$(MAKE) simulate TEST=i2c_back2back_test     SEED=3102
	$(MAKE) simulate TEST=i2c_back2back_test     SEED=3103
	$(MAKE) simulate TEST=i2c_data_pattern_test  SEED=3201
	$(MAKE) simulate TEST=i2c_data_pattern_test  SEED=3202
	$(MAKE) coverage_report
	@echo === Day 3 done — check sim/coverage_report.txt ===

# ============================================================
# NGÀY 4 — Full Regression
# ============================================================
regression_day4:
	@echo ======== DAY 4 - FULL REGRESSION ========
	$(MAKE) simulate TEST=i2c_random_test        SEED=4001
	$(MAKE) simulate TEST=i2c_random_test        SEED=4002
	$(MAKE) simulate TEST=i2c_random_test        SEED=4003
	$(MAKE) simulate TEST=i2c_random_test        SEED=4004
	$(MAKE) simulate TEST=i2c_random_test        SEED=4005
	$(MAKE) simulate TEST=i2c_random_test        SEED=4006
	$(MAKE) simulate TEST=i2c_random_test        SEED=4007
	$(MAKE) simulate TEST=i2c_random_test        SEED=4008
	$(MAKE) simulate TEST=i2c_random_test        SEED=4009
	$(MAKE) simulate TEST=i2c_random_test        SEED=4010
	$(MAKE) simulate TEST=i2c_stress_test        SEED=4101
	$(MAKE) simulate TEST=i2c_stress_test        SEED=4102
	$(MAKE) simulate TEST=i2c_stress_test        SEED=4103
	$(MAKE) simulate TEST=i2c_stress_test        SEED=4104
	$(MAKE) simulate TEST=i2c_stress_test        SEED=4105
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=4201
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=4202
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=4203
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=4204
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=4205
	$(MAKE) simulate TEST=i2c_back2back_test     SEED=4301
	$(MAKE) simulate TEST=i2c_back2back_test     SEED=4302
	$(MAKE) simulate TEST=i2c_back2back_test     SEED=4303
	$(MAKE) simulate TEST=i2c_addr_sweep_test    SEED=4401
	$(MAKE) simulate TEST=i2c_addr_sweep_test    SEED=4402
	$(MAKE) coverage_report
	@echo === Day 4 done ===

# ============================================================
# NGÀY 5 — Sign-off
# ============================================================
regression_day5:
	@echo ======== DAY 5 - SIGN-OFF ========
	$(MAKE) simulate TEST=i2c_random_test        SEED=5001
	$(MAKE) simulate TEST=i2c_random_test        SEED=5002
	$(MAKE) simulate TEST=i2c_random_test        SEED=5003
	$(MAKE) simulate TEST=i2c_random_test        SEED=5004
	$(MAKE) simulate TEST=i2c_random_test        SEED=5005
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=5101
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=5102
	$(MAKE) simulate TEST=i2c_full_coverage_test SEED=5103
	$(MAKE) simulate TEST=i2c_boundary_test      SEED=5201
	$(MAKE) simulate TEST=i2c_data_pattern_test  SEED=5301
	$(MAKE) coverage_report
	@echo =========================================
	@echo  SIGN-OFF CHECKLIST
	@echo  1. Errors  : grep UVM_ERROR sim/transcript
	@echo  2. Coverage: cat sim/coverage_report.txt
	@echo  3. UCDBs   : ls sim/*.ucdb
	@echo =========================================

# ============================================================
# Full 5-day plan
# ============================================================
plan_5days: compile
	$(MAKE) regression_day1
	$(MAKE) regression_day2
	$(MAKE) regression_day3
	$(MAKE) regression_day4
	$(MAKE) regression_day5
	@echo === 5-DAY PLAN COMPLETE ===

# ============================================================
# Coverage merge + report (output vào sim/)
# ============================================================
coverage_merge:
	@echo === Building ucdb file list ===
	@cd $(SIM_DIR) && ls *.ucdb | grep -v "^merged.ucdb$$" > ucdb.list
	@echo === Contents of ucdb.list: ===
	@cat $(SIM_DIR)/ucdb.list
	@echo === Merging .ucdb files in sim/ ===
	cd $(SIM_DIR) && vcover merge -suppress 6854 -out merged.ucdb -inputs ucdb.list
	@echo === Merged: sim/merged.ucdb ===

coverage_report: coverage_merge
	@echo === Generating text report ===
	cd $(SIM_DIR) && vcover report merged.ucdb -cvg -details \
	    -output coverage_report.txt
	@echo === Saved: sim/coverage_report.txt ===
	cd $(SIM_DIR) && vcover report merged.ucdb -cvg -details

# ============================================================
# HTML Coverage Report — mở tự động trong browser
# ============================================================
coverage_html: coverage_merge
	@echo === Generating HTML report ===
	cd $(SIM_DIR) && vcover report merged.ucdb -html -details \
	    -output html_coverage
	@echo === Saved: sim/html_coverage/index.html ===
	cmd //c start "" "D:\Toturials\Ky 8\Seminar_Egg_Fresh\UVM_I2C_Verification\sim\html_coverage\index.html"

coverage_all: coverage_html coverage_report
	@echo === Text + HTML reports done ===

# ============================================================
# Clean — chỉ xóa output trong sim/, giữ nguyên source
# ============================================================
clean:
	cd $(SIM_DIR) && rm -rf work
	cd $(SIM_DIR) && rm -f *.ucdb *.txt vsim.wlf transcript modelsim.ini current_run.do ucdb.list
	cd $(SIM_DIR) && rm -rf html_coverage
	@echo === sim/ cleaned ===
