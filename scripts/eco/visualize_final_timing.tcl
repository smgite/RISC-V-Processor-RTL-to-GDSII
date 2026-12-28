
set root [file normalize riscv_core_final]

set libdir [file normalize \
    [file join $::env(SKY130_SIM) .. lib]]

read_liberty \
    $libdir/sky130_fd_sc_hd__ss_100C_1v60.lib

read_db $root/odb/riscv_core.odb

read_sdc $root/riscv_core_run9.sdc

read_spef $root/spef/max/riscv_core.max.spef

set_propagated_clock [all_clocks]

puts "===== CLOCK VERIFICATION ====="

report_clock_properties [all_clocks]

puts "===== WORST SETUP PATH ====="

report_checks -path_delay max

puts "===== TIMING LOADED SUCCESSFULLY ====="

