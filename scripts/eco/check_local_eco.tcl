
foreach cmd {
    remove_fillers
    filler_placement
    repair_antennas
    global_route
    detailed_route
    check_antennas
    check_placement
    set_routing_layers
    set_nets_to_route
    pin_access
    repair_design
    check_drc
    set_wire_rc
} {
    puts "\n===== $cmd ====="

    if {[llength [info commands $cmd]] > 0} {
        help $cmd
    } else {
        puts "COMMAND NOT AVAILABLE"
    }
}

exit
