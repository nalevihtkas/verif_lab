# run_file_io.do  --  File I/O testcase ($readmemb, writes add_sub_results.log)
# Run from the sim folder:  Questa > File > Change Directory > sim,  then   do run_file_io.do
# Add the bug to the DUT:   do run_file_io.do BUG

if {![file exists work]} { vlib work }
set DEF ""
if {$argc >= 1} { if {$1 == "BUG"} { set DEF "+define+BUG" } }
eval vlog $DEF ../rtl/add_sub_4.v ../tb/tb_add_sub_file_io.v
vsim -onfinish stop work.tb_add_sub_file_io
run -all
quit -sim
