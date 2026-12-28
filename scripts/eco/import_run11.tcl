read_lef {/home/smgpurple/.volare/volare/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A/libs.ref/sky130_fd_sc_hd/techlef/sky130_fd_sc_hd__nom.tlef}
read_lef {/home/smgpurple/.volare/volare/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A/libs.ref/sky130_fd_sc_hd/lef/sky130_fd_sc_hd.lef}
read_lef {/home/smgpurple/.volare/volare/sky130/versions/0fe599b2afb6708d281543108caf8310912f54af/sky130A/libs.ref/sky130_fd_sc_hd/lef/sky130_ef_sc_hd.lef}
read_def eco_run11/local_via_candidate.def
set block [ord::get_db_block]
puts "===== IMPORT VERIFICATION ====="
puts "Instances: [llength [$block getInsts]]"
puts "Nets: [llength [$block getNets]]"
set diode [$block findInst ECO11_ANTENNA_DIODE_1]
if {$diode eq "NULL"} {error "Diode missing"}
puts "Diode: [$diode getName]"
check_placement -verbose
write_db eco_run11/local_via_candidate.odb
write_def eco_run11/reimported.def
puts "DEF IMPORT COMPLETE"
exit
