read_db eco_run9/before_eco.odb

set block [ord::get_db_block]
set db [ord::get_db]

foreach target {
    {net1630 wire871 A}
    {net3060 _07771_ A}
    {net1900 _11738_ A}
} {
    lassign $target netname instname pinname

    puts "\n===== $netname ====="

    set net [$block findNet $netname]
    set inst [$block findInst $instname]

    if {$net eq "NULL" || $inst eq "NULL"} {
        puts "ERROR: Net or instance not found"
        continue
    }

    puts "Instance: [$inst getName]"
    puts "Master: [[$inst getMaster] getName]"
    puts "Location: [$inst getLocation]"

    foreach iterm [$net getITerms] {
        puts "Connected: [[$iterm getInst] getName]/[[$iterm getMTerm] getName]"
    }
}

puts "\n===== DIODE MASTER ====="

foreach lib [$db getLibs] {
    foreach master [$lib getMasters] {
        if {[$master getName] eq "sky130_fd_sc_hd__diode_2"} {
            puts "Found: [$master getName]"
            foreach mterm [$master getMTerms] {
                puts "Pin: [$mterm getName] Type: [$mterm getSigType]"
            }
        }
    }
}

exit
