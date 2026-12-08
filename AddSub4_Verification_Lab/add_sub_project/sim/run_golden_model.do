# run_golden_model.do  --  Golden reference model
# Run from the sim folder:  Questa > File > Change Directory > sim,  then   do run_golden_model.do
# Add the bug to the DUT:   do run_golden_model.do BUG

if {![file exists work]} { vlib work }
set DEF ""
if {$argc >= 1} { if {$1 == "BUG"} { set DEF "+define+BUG" } }
eval vlog $DEF ../rtl/add_sub_4.v ../tb/add_sub_4_ref.v ../tb/tb_add_sub_golden_model.v
vsim -onfinish stop work.tb_add_sub_golden_model
run -all
quit -sim
