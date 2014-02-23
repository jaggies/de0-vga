create_clock -period 20.000 -name CLOCK_50 [get_ports {CLOCK_50}]

#**************************************************************
# Create Generated Clock
#**************************************************************

derive_pll_clocks


#**************************************************************
# Set Clock Uncertainty
#**************************************************************

derive_clock_uncertainty;

#**************************************************************
# Set Input Delay
#**************************************************************

#set_input_delay -clock sdclk_pin -max 6.4 [get_ports SDRAM_DQ*]
#set_input_delay -clock sdclk_pin -min 3.2 [get_ports SDRAM_DQ*]

#**************************************************************
# Set Output Delay
#**************************************************************

#set_output_delay -clock sdclk_pin -max 1.5 [get_ports SDRAM_*]
#set_output_delay -clock sdclk_pin -min -0.8 [get_ports SDRAM_*]
set_output_delay -clock CLOCK_50 -max 1.5 [get_ports VGA_RED*]
set_output_delay -clock CLOCK_50 -max 1.5 [get_ports VGA_GRN*]
set_output_delay -clock CLOCK_50 -max 1.5 [get_ports VGA_BLU*]
set_output_delay -clock CLOCK_50 -max 1.5 [get_ports VGA_HSYNC]
set_output_delay -clock CLOCK_50 -max 1.5 [get_ports VGA_VSYNC]
set_output_delay -clock CLOCK_50 -min -0.8 [get_ports VGA_RED*]
set_output_delay -clock CLOCK_50 -min -0.8 [get_ports VGA_GRN*]
set_output_delay -clock CLOCK_50 -min -0.8 [get_ports VGA_BLU*]
set_output_delay -clock CLOCK_50 -min -0.8 [get_ports VGA_HSYNC]
set_output_delay -clock CLOCK_50 -min -0.8 [get_ports VGA_VSYNC]

