create_clock -period 20.000 -name CLOCK_50 [get_ports {CLOCK_50}]

# Get rid of, "x was determined to be a clock but was found without an associated clock assignment." 
# warning...
derive_clocks -period 10 -waveform {0 5}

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
set_input_delay -clock CLOCK_50 -max 6.4 [get_ports sd_data*]
set_input_delay -clock CLOCK_50 -min 3.2 [get_ports sd_data*]

#**************************************************************
# Set Output Delay
#**************************************************************
set_output_delay -clock CLOCK_50 -max 1.5 [get_ports sd_*]
set_output_delay -clock CLOCK_50 -min -0.8 [get_ports sd_*]

set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -max 1.5 [get_ports VGA_RED*]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -max 1.5 [get_ports VGA_GRN*]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -max 1.5 [get_ports VGA_BLU*]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -max 1.5 [get_ports VGA_HSYNC]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -max 1.5 [get_ports VGA_VSYNC]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -max 1.5 [get_ports VGA_BLANK_N]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -max 1.5 [get_ports VGA_SYNC_N]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -max 1.5 [get_ports VGA_DOTCLK]

set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -min -0.8 [get_ports VGA_RED*]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -min -0.8 [get_ports VGA_GRN*]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -min -0.8 [get_ports VGA_BLU*]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -min -0.8 [get_ports VGA_HSYNC]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -min -0.8 [get_ports VGA_VSYNC]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -min -0.8 [get_ports VGA_BLANK_N]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -min -0.8 [get_ports VGA_SYNC_N]
set_output_delay -clock [get_clocks {inst|altpll_component|auto_generated|pll1|clk[0]}] -min -0.8 [get_ports VGA_DOTCLK]

