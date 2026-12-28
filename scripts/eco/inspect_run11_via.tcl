
read_db eco_run11/placement_verified.odb

set db [ord::get_db]
set tech [$db getTech]
set block [ord::get_db_block]

puts "===== TECHNOLOGY VIA ====="

set via [$tech findVia L1M1_PR_MR]

if {$via ne "NULL"} {
    foreach box [$via getBoxes] {
        puts "Layer: [[$box getTechLayer] getName]"
        puts "Rectangle: [$box xMin] [$box yMin] [$box xMax] [$box yMax]"
    }
} else {
    puts "Technology via not found"
}

puts "===== BLOCK VIA ====="

set via [$block findVia L1M1_PR_MR]

if {$via ne "NULL"} {
    foreach box [$via getBoxes] {
        puts "Layer: [[$box getTechLayer] getName]"
        puts "Rectangle: [$box xMin] [$box yMin] [$box xMax] [$box yMax]"
    }
} else {
    puts "Block via not found"
}

exit
