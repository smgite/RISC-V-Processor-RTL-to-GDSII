
read_db runs/RISCV_CORE_RUN11_PREP/01-openroad-fillinsertion/riscv_core.odb

puts "===== PLACEMENT CHECK ====="

check_placement -verbose

puts "===== ANTENNA CHECK ====="

check_antennas \
    -report_file eco_run11/pre_signoff_antenna.rpt

puts "FINAL PREPARATION CHECK COMPLETE"

exit
