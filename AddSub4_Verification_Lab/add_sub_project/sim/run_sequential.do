# run_sequential.do  --  Sequential testcase
# Run from the sim folder:  Questa > File > Change Directory > sim,  then   do run_sequential.do
# Add the bug to the DUT:   do run_sequential.do BUG

if {![file exists work]} { vlib work }
set DEF ""
if {$argc >= 1} { if {$1 == "BUG"} { set DEF "+define+BUG" } }
eval vlog $DEF ../rtl/add_sub_4.v ../tb/tb_add_sub_sequential.v
vsim -onfinish stop work.tb_add_sub_sequential
run -all
quit -sim
