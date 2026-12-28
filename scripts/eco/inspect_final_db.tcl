
read_db runs/RISCV_CORE_RUN9_ECO_FINAL/final/odb/riscv_core.odb

set block [ord::get_db_block]
set net [$block findNet net1423]

if {$net eq "NULL"} {
    error "Target net not found"
}

puts "===== TARGET NET ====="
puts "Name: [$net getName]"

foreach iterm [$net getITerms] {
    set inst [$iterm getInst]
    set pin [$iterm getMTerm]

    puts "[$inst getName]/[$pin getName]"
    puts "Master: [[$inst getMaster] getName]"
    puts "Location: [$inst getLocation]"
}

puts "===== ROUTED WIRE ====="
puts [$net getWire]

exit
