# ============================================================
# run.do — ModelSim/Questa
# ============================================================
set NoQuitOnFinish 1
onbreak {resume}

log /* -r
run -all

# Lưu coverage vào file cố định (Makefile sẽ rename sau)
coverage save i2c_latest.ucdb

quit
