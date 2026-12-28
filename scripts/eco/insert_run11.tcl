
read_db eco_run11/without_fillers.odb

set db [ord::get_db]
set block [ord::get_db_block]

set net [$block findNet net1423]
set sink [$block findInst _09831_]

set master "NULL"

foreach lib [$db getLibs] {
    foreach m [$lib getMasters] {
        if {[$m getName] eq "sky130_fd_sc_hd__diode_2"} {
            set master $m
        }
    }
}

if {$master eq "NULL"} {
    error "Diode master not found"
}

if {$net eq "NULL" || $sink eq "NULL"} {
    error "Target net or sink missing"
}

set name ECO11_ANTENNA_DIODE_1

set diode [odb::dbInst_create $block $master $name]

$diode setOrient MX
$diode setLocation 206540 573920
$diode setPlacementStatus PLACED

set dpin [$diode findITerm DIODE]
$dpin connect $net

foreach pin {VGND VNB VPB VPWR} {
    set source [$sink findITerm $pin]
    set target [$diode findITerm $pin]

    if {$source eq "NULL" || $target eq "NULL"} {
        error "Missing supply pin $pin"
    }

    set supply [$source getNet]

    if {$supply eq "NULL"} {
        error "Missing supply net for $pin"
    }

    $target connect $supply

    puts "$pin connected to [$supply getName]"
}

puts "===== INSERTED DIODE ====="
puts "Name: [$diode getName]"
puts "Location: [$diode getLocation]"
puts "Orientation: [$diode getOrient]"
puts "Signal net: [[$dpin getNet] getName]"

puts "===== CHECKING PLACEMENT ====="

check_placement -verbose

write_db eco_run11/after_diode.odb
write_def eco_run11/after_diode.def

puts "LOCAL DIODE INSERTION COMPLETE"

exit
