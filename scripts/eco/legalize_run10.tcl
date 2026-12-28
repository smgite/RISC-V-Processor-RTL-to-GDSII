read_db eco_run10/after_diode.odb

puts "===== STARTING DETAILED PLACEMENT ====="

detailed_placement

puts "===== CHECKING PLACEMENT ====="

check_placement -verbose

puts "===== FINAL DIODE LOCATIONS ====="

set block [ord::get_db_block]

for {set i 1} {$i <= 3} {incr i} {
    set name "ECO_ANTENNA_DIODE_$i"
    set inst [$block findInst $name]

    puts "$name"
    puts "Location: [$inst getLocation]"
    puts "Orientation: [$inst getOrient]"
    puts "Status: [$inst getPlacementStatus]"
}

write_db eco_run10/after_legalization.odb

puts "LEGALIZED DATABASE SAVED"

exit
