# ==============================================================================
# Base Clocks
# ==============================================================================

create_clock -name "FPGA_CLK1_50" -period 20.000ns [get_ports {FPGA_CLK1_50}]
create_clock -name "FPGA_CLK2_50" -period 20.000ns [get_ports {FPGA_CLK2_50}]
create_clock -name "FPGA_CLK3_50" -period 20.000ns [get_ports {FPGA_CLK3_50}]

# ==============================================================================
# PLL Clocks & Uncertainty
# ==============================================================================

derive_pll_clocks


derive_clock_uncertainty

# ==============================================================================
# Output Delays (Timing chip ADV7513)
# ==============================================================================

set_output_delay -clock {hdmi_tx_clk} -max 2.0 [get_ports {HDMI_TX_D* HDMI_TX_DE HDMI_TX_HS HDMI_TX_VS}]
set_output_delay -clock {hdmi_tx_clk} -min -1.0 [get_ports {HDMI_TX_D* HDMI_TX_DE HDMI_TX_HS HDMI_TX_VS}]

# ==============================================================================
# False Paths 
# ==============================================================================

set_false_path -from [get_ports {KEY* SW*}] -to *
set_false_path -from * -to [get_ports {LED*}]

# I2C chạy ở tần số rất thấp (100kHz - 400kHz), asynchronous so với clk 49MHz.
set_false_path -from [get_ports {HDMI_TX_INT}] -to *
set_false_path -from * -to [get_ports {HDMI_I2C_SCL}]
set_false_path -from * -to [get_ports {HDMI_I2C_SDA}]
set_false_path -from [get_ports {HDMI_I2C_SDA}] -to *
