source [file join $globalSettings::repo_path bd zybo_uart.tcl]

set bd_file [get_files zybo_uart_system.bd]
set wrapper_files [make_wrapper -files $bd_file -top]
add_files -norecurse -fileset sources_1 $wrapper_files

set_property top zybo_uart_system_wrapper [get_filesets sources_1]
update_compile_order -fileset sources_1
