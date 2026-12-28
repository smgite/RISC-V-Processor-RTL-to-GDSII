
read_db eco_run11/local_via_candidate.odb

puts "===== TARGET NET ANTENNA CHECK ====="

check_antennas -verbose \
    -net net1423 \
    -report_file eco_run11/local_via_antenna.rpt

puts "===== FULL DESIGN ANTENNA CHECK ====="

check_antennas \
    -report_file eco_run11/full_antenna.rpt

exit
