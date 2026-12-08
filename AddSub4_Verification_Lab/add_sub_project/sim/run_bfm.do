# run_bfm.do  --  Bus functional model + scoreboard + coverage
# Run from the sim folder:  Questa > File > Change Directory > sim,  then   do run_bfm.do
# Add the bug to the DUT:   do run_bfm.do BUG

if {![file exists work]} { vlib work }
set DEF ""
if {$argc >= 1} { if {$1 == "BUG"} { set DEF "+define+BUG" } }
eval vlog $DEF ../rtl/add_sub_4.v ../tb/adder_subtractor_bfm.v ../tb/adder_subtractor_testbench.v
vsim -onfinish stop work.adder_subtractor_testbench
run -all
quit -sim
