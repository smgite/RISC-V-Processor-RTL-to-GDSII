# RISC-V Processor Timing Constraints - Run 2

create_clock -name core_clk -period 33.333 [get_ports clk]

set_clock_uncertainty 0.250 [get_clocks core_clk]

# Select only actual data input ports
set data_inputs [get_ports {rst instr[*] mem_rdata[*]}]

set_input_delay -clock core_clk -max 2.000 $data_inputs
set_input_delay -clock core_clk -min 0.000 $data_inputs

set_input_transition 0.150 $data_inputs

set_output_delay -clock core_clk -max 2.000 [all_outputs]
set_output_delay -clock core_clk -min 0.000 [all_outputs]

set_load 0.050 [all_outputs]
