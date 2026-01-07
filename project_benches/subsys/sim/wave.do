onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider {ALL SIGNALS}
log -r /*

add wave -noupdate -r /top/vif/M_minus_one
add wave -noupdate -r /top/vif/din
add wave -noupdate -r /top/vif/wr_fifo
add wave -noupdate -r /top/vif/rd_fifo
add wave -noupdate -r /top/vif/in_fifo_full
add wave -noupdate -r /top/vif/dout
add wave -noupdate -r /top/vif/out_fifo_empty
add wave -noupdate -r /top/vif/sys_clk
add wave -noupdate -r /top/vif/sr_clk
add wave -noupdate -r /top/vif/rst_n



TreeUpdate [SetDefaultTree]
WaveRestoreCursors {{Cursor 1} {0 ns} 0}
quietly wave cursor active 0
configure wave -namecolwidth 263
configure wave -valuecolwidth 100
configure wave -justifyvalue left
configure wave -signalnamewidth 0
configure wave -snapdistance 10
configure wave -datasetprefix 0
configure wave -rowmargin 4
configure wave -childrowmargin 2
configure wave -gridoffset 0
configure wave -gridperiod 1
configure wave -griddelta 40
configure wave -timeline 0
configure wave -timelineunits ns
update
WaveRestoreZoom {0 ns} {1000 ns}



