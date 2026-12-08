# run_directed_dms.do  --  Directed driver/monitor/scoreboard
# Run from the sim folder:  Questa > File > Change Directory > sim,  then   do run_directed_dms.do
# Add the bug to the DUT:   do run_directed_dms.do BUG

if {![file exists work]} { vlib work }
set DEF ""
if {$argc >= 1} { if {$1 == "BUG"} { set DEF "+define+BUG" } }
eval vlog $DEF ../rtl/add_sub_4.v ../tb/tb_add_sub_4_directed.v
vsim -onfinish stop work.tb_add_sub_4_directed
run -all
quit -sim
