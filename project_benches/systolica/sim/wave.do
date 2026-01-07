onerror {resume}
quietly WaveActivateNextPane {} 0
add wave -noupdate -divider {ALL SIGNALS}
log -r /*
add wave -r /top/vif/a_din[0]
add wave -r /top/vif/a_din[1]
add wave -r /top/vif/a_din[2]
add wave -r /top/vif/a_din[3]
add wave -r /top/vif/b_din[0]
add wave -r /top/vif/b_din[1]
add wave -r /top/vif/b_din[2]
add wave -r /top/vif/b_din[3]
add wave -r /top/vif/c_din[0]
add wave -r /top/vif/c_din[1]
add wave -r /top/vif/c_din[2]
add wave -r /top/vif/c_din[3]
add wave -r /top/vif/c_dout[0]
add wave -r /top/vif/c_dout[1]
add wave -r /top/vif/c_dout[2]
add wave -r /top/vif/c_dout[3]
add wave -noupdate -r /top/vif/clk
add wave -noupdate -r /top/vif/rst_n
add wave -noupdate -r /top/vif/in_valid
add wave -noupdate -r /top/vif/out_valid
add wave -noupdate -r /top/vif/tb_cin_start
add wave -noupdate -r /top/vif/tb_ain_start
add wave -noupdate -r /top/vif/tb_bin_start
add wave -noupdate -r /top/vif/tb_cout_start
add wave -noupdate -r /top/vif/tb_cout_end
//add wave -noupdate -r /*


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



