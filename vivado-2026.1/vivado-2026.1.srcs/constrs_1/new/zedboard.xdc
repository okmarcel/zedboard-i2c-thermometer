set_property -dict {PACKAGE_PIN Y9 IOSTANDARD LVCMOS33} [get_ports clk]
create_clock -period 10 [get_ports clk]

set_property -dict {PACKAGE_PIN R16 IOSTANDARD LVCMOS18} [get_ports rst]

set_property -dict {PACKAGE_PIN T22 IOSTANDARD LVCMOS33} [get_ports led]