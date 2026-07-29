set zybo_part digilentinc.com:zybo:part0:1.0
if {[llength [get_board_parts -quiet $zybo_part]] == 0} {
    set board_store [file normalize ~/.Xilinx/Vivado/2026.1/xhub/board_store/xilinx_board_store/XilinxBoardStore/Vivado/2026.1/boards]
    set_param board.repoPaths [linsert [get_param board.repoPaths] 0 $board_store]
}
if {[llength [get_board_parts -quiet $zybo_part]] == 0} {
    error "Vivado could not find $zybo_part in [get_param board.repoPaths]"
}
puts "Found Zybo board preset: $zybo_part"
