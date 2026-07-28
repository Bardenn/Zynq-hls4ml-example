create_bd_design zybo_uart_system

set ps [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:processing_system7:5.5 processing_system7_0]

apply_bd_automation -rule xilinx.com:bd_rule:processing_system7 \
    -config {apply_board_preset "1" make_external "FIXED_IO, DDR" Master "Disable" Slave "Disable"} \
    $ps

if {![get_property CONFIG.PCW_UART1_PERIPHERAL_ENABLE $ps]} {
    error "The Zybo board preset did not enable PS UART1"
}

save_bd_design

# Enable the ARM's master AXI port for access to peripherals in the FPGA.
set_property CONFIG.PCW_USE_M_AXI_GP0 {1} $ps

set gpio [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:axi_gpio:2.0 xor_gpio]

set_property -dict [list \
    CONFIG.C_IS_DUAL       {1} \
    CONFIG.C_GPIO_WIDTH    {3} \
    CONFIG.C_ALL_OUTPUTS   {1} \
    CONFIG.C_DOUT_DEFAULT  {0x00000000} \
    CONFIG.C_GPIO2_WIDTH   {2} \
    CONFIG.C_ALL_INPUTS_2  {1} \
] $gpio

create_bd_cell -type module -reference xor_gpio_bridge xor_bridge

connect_bd_net [get_bd_pins xor_gpio/gpio_io_o] \
               [get_bd_pins xor_bridge/command]
connect_bd_net [get_bd_pins xor_bridge/status] \
               [get_bd_pins xor_gpio/gpio2_io_i]

save_bd_design

# Connect the ARM's AXI master to the GPIO register interface.
set bus [create_bd_cell -type ip -vlnv xilinx.com:ip:smartconnect:1.0 xor_bus]
set_property -dict [list CONFIG.NUM_SI {1} CONFIG.NUM_MI {1}] $bus

connect_bd_intf_net [get_bd_intf_pins processing_system7_0/M_AXI_GP0] \
                    [get_bd_intf_pins xor_bus/S00_AXI]
connect_bd_intf_net [get_bd_intf_pins xor_bus/M00_AXI] \
                    [get_bd_intf_pins xor_gpio/S_AXI]

# Use the PS fabric clock for the entire peripheral.
set reset_ctrl [create_bd_cell -type ip \
    -vlnv xilinx.com:ip:proc_sys_reset:5.0 xor_reset]
set_property CONFIG.C_EXT_RESET_HIGH {0} $reset_ctrl

connect_bd_net [get_bd_pins processing_system7_0/FCLK_CLK0] \
               [get_bd_pins processing_system7_0/M_AXI_GP0_ACLK] \
               [get_bd_pins xor_bus/aclk] \
               [get_bd_pins xor_gpio/s_axi_aclk] \
               [get_bd_pins xor_bridge/clk] \
               [get_bd_pins xor_reset/slowest_sync_clk]

connect_bd_net [get_bd_pins processing_system7_0/FCLK_RESET0_N] \
               [get_bd_pins xor_reset/ext_reset_in]
connect_bd_net [get_bd_pins xor_reset/interconnect_aresetn] \
               [get_bd_pins xor_bus/aresetn]
connect_bd_net [get_bd_pins xor_reset/peripheral_aresetn] \
               [get_bd_pins xor_gpio/s_axi_aresetn]
connect_bd_net [get_bd_pins xor_reset/peripheral_reset] \
               [get_bd_pins xor_bridge/rst]

assign_bd_address
validate_bd_design
save_bd_design
