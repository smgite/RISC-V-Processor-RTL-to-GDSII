
read_db eco_run11/local_via_candidate.odb

set block [ord::get_db_block]

puts "===== BEFORE FILLER INSERTION ====="
puts "Instances: [llength [$block getInsts]]"

filler_placement -prefix FILLER_ \
    {sky130_fd_sc_hd__fill*}

puts "===== AFTER FILLER INSERTION ====="
puts "Instances: [llength [$block getInsts]]"

puts "===== PLACEMENT CHECK ====="

check_placement -verbose

puts "===== ANTENNA CHECK ====="

check_antennas \
    -report_file eco_run11/after_fill_antenna.rpt

write_db eco_run11/after_fillers.odb
write_def eco_run11/after_fillers.def

puts "FILLER RESTORATION COMPLETE"

exit
