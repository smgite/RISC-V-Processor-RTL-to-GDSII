
read_db runs/RISCV_CORE_RUN11_FINAL/final/odb/riscv_core.odb

puts "===== FINAL ANTENNA SIGNOFF ====="

check_antennas -verbose \
    -report_file eco_run11/final_antenna_signoff.rpt

puts "===== FINAL ANTENNA CHECK COMPLETE ====="

exit
