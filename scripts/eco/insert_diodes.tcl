read_db eco_run9/before_eco.odb

set block [ord::get_db_block]
set db [ord::get_db]
set master "NULL"

foreach lib [$db getLibs] {
    foreach m [$lib getMasters] {
        if {[$m getName] eq "sky130_fd_sc_hd__diode_2"} {
            set master $m
        }
    }
}

if {$master eq "NULL"} {
    error "Antenna diode master not found"
}

set count 0

foreach target {
    {net1630 wire871 A}
    {net3060 _07771_ A}
    {net1900 _11738_ A}
} {
    lassign $target netname instname pinname

    set net [$block findNet $netname]
    set sink [$block findInst $instname]

    if {$net eq "NULL" || $sink eq "NULL"} {
        error "Missing target: $target"
    }

    set sinkpin [$sink findITerm $pinname]

    if {$sinkpin eq "NULL"} {
        error "Missing sink pin: $target"
    }

    if {[$sinkpin getNet] ne $net} {
        error "Sink connectivity mismatch: $target"
    }

    incr count
    set name "ECO_ANTENNA_DIODE_$count"

    if {[$block findInst $name] ne "NULL"} {
        error "Instance already exists: $name"
    }

    set diode [odb::dbInst_create $block $master $name]

    lassign [$sink getLocation] x y

    $diode setOrient [$sink getOrient]
    $diode setLocation $x $y
    $diode setPlacementStatus PLACED

    set dpin [$diode findITerm DIODE]
    $dpin connect $net

    foreach p {VGND VNB VPB VPWR} {
        set source [$sink findITerm $p]
        set dest [$diode findITerm $p]

        if {$source eq "NULL" || $dest eq "NULL"} {
            error "Missing power pin: $p"
        }

        set supply [$source getNet]

        if {$supply eq "NULL"} {
            error "Unconnected supply: $p"
        }

        $dest connect $supply
        puts "Connected $name/$p to [$supply getName]"
    }

    puts "INSERTED: $name on $netname"
}

puts "TOTAL ECO DIODES INSERTED: $count"

write_db eco_run9/after_diodes.odb

puts "ECO DATABASE SAVED"

exit
