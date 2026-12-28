
read_db eco_run11/before_eco.odb

set block [ord::get_db_block]

puts "===== BEFORE FILLER REMOVAL ====="
puts "Instances: [llength [$block getInsts]]"

remove_fillers

puts "===== AFTER FILLER REMOVAL ====="
puts "Instances: [llength [$block getInsts]]"

set net [$block findNet net1423]

puts "===== TARGET NET ====="
puts "Name: [$net getName]"
puts "Wire: [$net getWire]"

write_db eco_run11/without_fillers.odb

puts "RUN 11 DATABASE PREPARED"

exit
