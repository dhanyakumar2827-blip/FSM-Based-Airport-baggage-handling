
# Clock constraint
create_clock -name sys_clk -period 10.000 [get_ports clk]

# Input pin assignments
set_property PACKAGE_PIN F14 [get_ports clk]
set_property PACKAGE_PIN J2  [get_ports rst]
set_property PACKAGE_PIN K1  [get_ports baggage_detect]
set_property PACKAGE_PIN K2  [get_ports conveyor_done]
set_property PACKAGE_PIN K3  [get_ports scan_done]
set_property PACKAGE_PIN K4  [get_ports destination]

# Output pin assignments
set_property PACKAGE_PIN G1 [get_ports conveyor_run]
set_property PACKAGE_PIN G2 [get_ports scanner_enable]
set_property PACKAGE_PIN F1 [get_ports belt_a]
set_property PACKAGE_PIN F2 [get_ports belt_b]
set_property PACKAGE_PIN E1 [get_ports complete]

# I/O standard
set_property IOSTANDARD LVCMOS33 [get_ports *]
