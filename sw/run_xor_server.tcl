connect
targets -set -filter {name =~ "APU"}
rst -system
after 1000

targets -set -filter {name =~ "xc7z010*"}
fpga -file bin/zybo_uart-v0.0.3-7597593/zybo_uart-v0.0.3-7597593.bit

targets -set -filter {name =~ "ARM Cortex-A9 MPCore #0"}
source Projects/vitis_uart/zybo_uart_platform/hw/sdt/ps7_init.tcl
ps7_init
ps7_post_config
rst -processor
dow Projects/vitis_uart/xor_server/build/xor_server.elf
con
