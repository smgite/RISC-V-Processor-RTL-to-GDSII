
read_db eco_run11/placement_verified.odb

set block [ord::get_db_block]

foreach target {
    {ECO11_ANTENNA_DIODE_1 DIODE}
    {_09831_ A1}
} {
    lassign $target inst_name pin_name

    set inst [$block findInst $inst_name]
    set iterm [$inst findITerm $pin_name]
    set mterm [$iterm getMTerm]

    puts "\n===== $inst_name/$pin_name ====="
    puts "Location: [$inst getLocation]"
    puts "Orientation: [$inst getOrient]"

    foreach mpin [$mterm getMPins] {
        foreach box [$mpin getGeometry] {
            set layer [$box getTechLayer]

            puts "Layer: [$layer getName]"
            puts "Master-local rectangle:"
            puts "[$box xMin] [$box yMin] [$box xMax] [$box yMax]"
        }
    }
}

exit
