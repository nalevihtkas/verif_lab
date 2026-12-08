# run_all_bug.do  --  FULL REGRESSION: all 17 testbenches, design with BUG injected
# Run from the sim folder:  do run_all_bug.do
# Each testbench ends with one line:  [TB <name>] RESULT: TEST PASSED / TEST FAILED

if {[file exists work]} { vdel -lib work -all }
vlib work
vlog +define+BUG ../rtl/add_sub_4.v ../tb/*.v

echo ">>> Now running: tb_add_sub_direct  (Directed testcase)"
vsim -onfinish stop work.tb_add_sub_direct
run -all
quit -sim

echo ">>> Now running: tb_add_sub_4_directed  (Directed driver/monitor/scoreboard)"
vsim -onfinish stop work.tb_add_sub_4_directed
run -all
quit -sim

echo ">>> Now running: tb_add_sub_sequential  (Sequential testcase)"
vsim -onfinish stop work.tb_add_sub_sequential
run -all
quit -sim

echo ">>> Now running: add_sub_4_tb_selfcheck  (Counter-style self-check)"
vsim -onfinish stop work.add_sub_4_tb_selfcheck
run -all
quit -sim

echo ">>> Now running: tb_add_sub_random  (Random testcase)"
vsim -onfinish stop work.tb_add_sub_random
run -all
quit -sim

echo ">>> Now running: tb_add_sub_4_random  (Random task-based self-check)"
vsim -onfinish stop work.tb_add_sub_4_random
run -all
quit -sim

echo ">>> Now running: tb_add_sub_constrained_random  (Constrained random testcase)"
vsim -onfinish stop work.tb_add_sub_constrained_random
run -all
quit -sim

echo ">>> Now running: tb_add_sub_seed_constrained  (Seed-based constrained random)"
vsim -onfinish stop work.tb_add_sub_seed_constrained +SEED=305419896
run -all
quit -sim

echo ">>> Now running: tb_add_sub_task_based  (Task-based testbench)"
vsim -onfinish stop work.tb_add_sub_task_based
run -all
quit -sim

echo ">>> Now running: tb_add_sub_self_check  (Self-checking testcase)"
vsim -onfinish stop work.tb_add_sub_self_check
run -all
quit -sim

echo ">>> Now running: tb_add_sub_golden_model  (Golden reference model)"
vsim -onfinish stop work.tb_add_sub_golden_model
run -all
quit -sim

echo ">>> Now running: tb_add_sub_assertion_based  (Assertion-style testcase)"
vsim -onfinish stop work.tb_add_sub_assertion_based
run -all
quit -sim

echo ">>> Now running: tb_add_sub_file_io  (File I/O testcase)"
vsim -onfinish stop work.tb_add_sub_file_io
run -all
quit -sim

echo ">>> Now running: tb_add_sub_file_scan  (File-scan testcase)"
vsim -onfinish stop work.tb_add_sub_file_scan
run -all
quit -sim

echo ">>> Now running: tb_add_sub_fsm_based  (FSM-based testcase)"
vsim -onfinish stop work.tb_add_sub_fsm_based
run -all
quit -sim

echo ">>> Now running: tb_add_sub_plan_coverage  (Plan-based coverage testbench)"
vsim -onfinish stop work.tb_add_sub_plan_coverage
run -all
quit -sim

echo ">>> Now running: adder_subtractor_testbench  (Bus functional model + scoreboard + coverage)"
vsim -onfinish stop work.adder_subtractor_testbench
run -all
quit -sim

echo "============================================================"
echo "FULL REGRESSION COMPLETED (design with BUG injected): search the transcript for RESULT"
echo "============================================================"
