
set dbfile [lindex $::env(ECO_DB) 0]
read_db $dbfile

set block [ord::get_db_block]
set net [$block findNet net1423]

if {$net eq "NULL"} {
    error "net1423 not found"
}

puts "========================================"
puts "NET INSPECTION: net1423"
puts "========================================"

set diode_count 0

foreach iterm [$net getITerms] {
    set inst [$iterm getInst]
    set master [$inst getMaster]
    set mterm [$iterm getMTerm]

    set instname [$inst getName]
    set cellname [$master getName]
    set pinname [$mterm getName]
    set direction [$mterm getIoType]

    lassign [$inst getLocation] x y

    puts "Instance: $instname"
    puts "Cell: $cellname"
    puts "Pin: $pinname"
    puts "Direction: $direction"
    puts "Location: $x $y"
    puts "----------------------------------------"

    if {[string match "*diode*" $cellname]} {
        incr diode_count
    }
}

foreach bterm [$net getBTerms] {
    puts "Block terminal: [$bterm getName]"
}

puts "EXISTING DIODES ON NET1423: $diode_count"

puts "========================================"
puts "TARGETED ANTENNA CHECK"
puts "========================================"

check_antennas -net net1423 -verbose \
    -report_file eco_run10/net1423_before.rpt

exit
