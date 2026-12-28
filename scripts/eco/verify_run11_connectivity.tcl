
read_db eco_run11/local_via_candidate.odb

set block [ord::get_db_block]
set diode [$block findInst ECO11_ANTENNA_DIODE_1]

puts "===== DIODE VERIFICATION ====="

puts "Instance: [$diode getName]"
puts "Master: [[$diode getMaster] getName]"
puts "Location: [$diode getLocation]"
puts "Orientation: [$diode getOrient]"

foreach iterm [$diode getITerms] {

    set pin [[$iterm getMTerm] getName]
    set net [$iterm getNet]

    if {$net eq "NULL"} {
        error "Disconnected diode pin: $pin"
    }

    puts "$pin --> [$net getName]"
}

puts "===== TARGET NET CONNECTIONS ====="

set net [$block findNet net1423]

foreach iterm [$net getITerms] {

    puts "[[$iterm getInst] getName]/[[$iterm getMTerm] getName]"
}

puts "===== ROUTE STATUS ====="

puts "Wire: [$net getWire]"

puts "===== PLACEMENT CHECK ====="

check_placement -verbose

puts "CONNECTIVITY AUDIT COMPLETE"

exit
