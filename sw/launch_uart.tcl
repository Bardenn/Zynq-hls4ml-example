# Program the bitstream exported alongside the platform PS initialization script.
set hw_dir Projects/vitis_uart/zybo_uart_platform/export/zybo_uart_platform/hw
set platforms [glob -nocomplain -directory $hw_dir *.xsa]
if {[llength $platforms] != 1} {
    error "Expected one exported XSA in $hw_dir. Rebuild the UART Vitis platform."
}
set sdt_dir [file join $hw_dir sdt]
set bitstream [file join $sdt_dir "[file rootname [file tail [lindex $platforms 0]]].bit"]
set init_script [file join $sdt_dir ps7_init.tcl]
foreach required [list $bitstream $init_script $elf] {
    if {![file isfile $required]} { error "Missing launch input: $required" }
}
puts "Programming $bitstream"
connect
targets -set -filter {name =~ "APU"}
rst -system
after 1000

targets -set -filter {name =~ "xc7z010*"}
fpga -file $bitstream

targets -set -filter {name =~ "ARM Cortex-A9 MPCore #0"}
source $init_script
ps7_init
ps7_post_config
rst -processor
dow $elf
con
