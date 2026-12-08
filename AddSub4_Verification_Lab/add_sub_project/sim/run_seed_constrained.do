# run_seed_constrained.do  --  Seed-based constrained random (change +SEED to get a new, repeatable sequence)
# Run from the sim folder:  Questa > File > Change Directory > sim,  then   do run_seed_constrained.do
# Add the bug to the DUT:   do run_seed_constrained.do BUG

if {![file exists work]} { vlib work }
set DEF ""
if {$argc >= 1} { if {$1 == "BUG"} { set DEF "+define+BUG" } }
eval vlog $DEF ../rtl/add_sub_4.v ../tb/tb_add_sub_seed_constrained.v
vsim -onfinish stop work.tb_add_sub_seed_constrained +SEED=305419896
run -all
quit -sim
