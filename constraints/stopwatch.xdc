#Clock (100 MHz)
set_property PACKAGE_PIN W5 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 [get_ports clk]

#【 Switches 】

#SW0...Start\Stop
set_property PACKAGE_PIN V17 [get_ports start_stop]
set_property IOSTANDARD LVCMOS33 [get_ports start_stop]

#SW1...Timer mode select
set_property PACKAGE_PIN V16 [get_ports clock_select]
set_property IOSTANDARD LVCMOS33 [get_ports clock_select]

#Center Button (BTNC)...Reset
set_property PACKAGE_PIN U18 [get_ports reset]
set_property IOSTANDARD LVCMOS33 [get_ports reset]

#7-Segment Display
set_property PACKAGE_PIN U7 [get_ports {seg[0]}]
set_property PACKAGE_PIN V5 [get_ports {seg[1]}]
set_property PACKAGE_PIN U5 [get_ports {seg[2]}]
set_property PACKAGE_PIN V8 [get_ports {seg[3]}]
set_property PACKAGE_PIN U8 [get_ports {seg[4]}]
set_property PACKAGE_PIN W6 [get_ports {seg[5]}]
set_property PACKAGE_PIN W7 [get_ports {seg[6]}]

set_property IOSTANDARD LVCMOS33 [get_ports {seg[*]}]

#Anode control

set_property PACKAGE_PIN U2 [get_ports {an[0]}]
set_property PACKAGE_PIN U4 [get_ports {an[1]}]
set_property PACKAGE_PIN V4 [get_ports {an[2]}]
set_property PACKAGE_PIN W4 [get_ports {an[3]}]

set_property IOSTANDARD LVCMOS33 [get_ports {an[*]}]

#Decimal point
set_property PACKAGE_PIN V7 [get_ports dp]
set_property IOSTANDARD LVCMOS33 [get_ports dp]  

#BTNU...Timer +1 minute
set_property PACKAGE_PIN T18 [get_ports timer_up]
set_property IOSTANDARD LVCMOS33 [get_ports timer_up]

#BTND...Timer -1 minute
set_property PACKAGE_PIN U17 [get_ports timer_down]
set_property IOSTANDARD LVCMOS33 [get_ports timer_down]

#LED0
set_property PACKAGE_PIN U16 [get_ports led]
set_property IOSTANDARD LVCMOS33 [get_ports led]
