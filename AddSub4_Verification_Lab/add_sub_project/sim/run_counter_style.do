# run_counter_style.do  --  Counter-style self-check
# Run from the sim folder:  Questa > File > Change Directory > sim,  then   do run_counter_style.do
# Add the bug to the DUT:   do run_counter_style.do BUG

if {![file exists work]} { vlib work }
set DEF ""
if {$argc >= 1} { if {$1 == "BUG"} { set DEF "+define+BUG" } }
eval vlog $DEF ../rtl/add_sub_4.v ../tb/add_sub_4_tb_selfcheck.v
vsim -onfinish stop work.add_sub_4_tb_selfcheck
run -all
quit -sim
