
set root [file normalize riscv_core_final]

set libdir [file normalize \
    [file join $::env(SKY130_SIM) .. lib]]

read_liberty \
    $libdir/sky130_fd_sc_hd__ss_100C_1v60.lib

read_verilog $root/nl/riscv_core.nl.v

link_design riscv_core

read_sdc $root/riscv_core_run9.sdc

read_spef \
    runs/RISCV_CORE_RUN11_FINAL/02-openroad-rcx/max/riscv_core.max.spef

set_propagated_clock [all_clocks]

puts "===== CLOCK VERIFICATION ====="

report_clock_properties [all_clocks]

puts "===== TIMING COVERAGE ====="

check_setup -verbose

puts "===== REGISTER OUTPUT PINS ====="

set qpins [all_registers -output_pins]
puts "Count: [llength $qpins]"

puts "===== REGISTER DATA PINS ====="

set dpins [all_registers -data_pins]
puts "Count: [llength $dpins]"

puts "===== REGISTER TO REGISTER SETUP ====="

report_checks \
    -from $qpins \
    -to $dpins \
    -path_delay max \
    -group_path_count 5

puts "===== REGISTER TO REGISTER HOLD ====="

report_checks \
    -from $qpins \
    -to $dpins \
    -path_delay min \
    -group_path_count 5

puts "===== R2R AUDIT COMPLETE ====="

exit
