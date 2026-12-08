# run_direct.do  --  Directed testcase
# Run from the sim folder:  Questa > File > Change Directory > sim,  then   do run_direct.do
# Add the bug to the DUT:   do run_direct.do BUG

if {![file exists work]} { vlib work }
set DEF ""
if {$argc >= 1} { if {$1 == "BUG"} { set DEF "+define+BUG" } }
eval vlog $DEF ../rtl/add_sub_4.v ../tb/tb_add_sub_direct.v
vsim -onfinish stop work.tb_add_sub_direct
run -all
quit -sim
