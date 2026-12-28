
foreach cmd {
    detailed_route
    global_route
    repair_antennas
    check_antennas
    detailed_placement
    read_guides
    write_guides
} {
    puts "\n===== $cmd ====="

    if {[llength [info commands $cmd]] > 0} {
        help $cmd
    } else {
        puts "COMMAND NOT AVAILABLE"
    }
}

exit
