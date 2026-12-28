read_db eco_run10/before_eco.odb

set block [ord::get_db_block]
set net [$block findNet net1423]

if {$net eq "NULL"} {
    error "Net not found"
}

set count 0

foreach iterm [$net getITerms] {
    set inst [$iterm getInst]
    set master [$inst getMaster]
    set pin [$iterm getMTerm]

    puts "INSTANCE: [$inst getName]"
    puts "CELL: [$master getName]"
    puts "PIN: [$pin getName]"
    puts "LOCATION: [$inst getLocation]"
    puts "-----------------------------"

    if {[string match "*diode*" [$master getName]]} {
        incr count
    }
}

puts "EXISTING DIODES: $count"

check_antennas -verbose \
    -report_file eco_run10/before_antenna.rpt

exit
