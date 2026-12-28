
read_db eco_run11/without_fillers.odb

set block [ord::get_db_block]
set sink [$block findInst _09831_]
set bbox [$sink getBBox]

puts "===== TARGET CELL ====="
puts "Name: [$sink getName]"
puts "Location: [$sink getLocation]"
puts "Orientation: [$sink getOrient]"
puts "DBU per micron: [$block getDbUnitsPerMicron]"

set x [$bbox xMin]
set y [$bbox yMin]
set radius [expr {5 * [$block getDbUnitsPerMicron]}]

puts "===== NEARBY CELLS ====="

foreach inst [$block getInsts] {
    set b [$inst getBBox]

    if {
        [$b xMax] >= $x-$radius &&
        [$b xMin] <= $x+$radius &&
        [$b yMax] >= $y-$radius &&
        [$b yMin] <= $y+$radius
    } {
        puts "[$inst getName] [[$inst getMaster] getName] \
        [$b xMin] [$b yMin] [$b xMax] [$b yMax]"
    }
}

puts "===== DIODE DIMENSIONS ====="

set db [ord::get_db]

foreach lib [$db getLibs] {
    foreach master [$lib getMasters] {
        if {[$master getName] eq "sky130_fd_sc_hd__diode_2"} {
            puts "Width: [$master getWidth]"
            puts "Height: [$master getHeight]"
        }
    }
}

exit
