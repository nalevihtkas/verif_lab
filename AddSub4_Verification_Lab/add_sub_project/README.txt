4-BIT ADDER-SUBTRACTOR  --  VERIFICATION LAB (plain Verilog, Questa)
=====================================================================
DUT  add_sub_4 : a[3:0], b[3:0], mode (0 = ADD, 1 = SUB), y[4:0]
     ADD: y = a + b (0..30, y[4] = carry)
     SUB: y = a - b as a 5-bit two's complement value (10 - 11 = 11111)

FOLDERS
  rtl/      add_sub_4.v            DUT (compile with +define+BUG for a buggy version)
  tb/       17 testbenches + add_sub_4_ref.v (golden model) + adder_subtractor_bfm.v
  vectors/  add_sub_vectors.txt    ($readmemb words {mode,a,b,expected})
            test_inputs.txt        (CSV for $fscanf: a,b,mode,expected_y)
  sim/      one do file per testbench + run_all.do + run_all_bug.do

HOW TO RUN (Questa)
  1. File > Change Directory > choose the  sim  folder
  2. Type in the Transcript:
        do run_all.do            full regression, correct design
        do run_all_bug.do        full regression, design with the bug
        do run_direct.do         one testbench (any run_*.do)
        do run_direct.do BUG     the same testbench on the buggy design
  Every testbench ends with:   [TB <name>] RESULT: TEST PASSED   (or TEST FAILED)
  Terminal:  cd sim ;  vsim -c -do "do run_all.do; quit -f"

TESTCASES  (numbers as in the lab report)
  No  Testcase                         Do file                    Testbench module
  1   Task-based testbench             run_task_based.do          tb_add_sub_task_based
  2   Sequential testcase              run_sequential.do          tb_add_sub_sequential
  3   Self-checking testcase           run_self_check.do          tb_add_sub_self_check
  4,6 Seed-based constrained random    run_seed_constrained.do    tb_add_sub_seed_constrained
  5   Random testcase                  run_random.do              tb_add_sub_random
  7   Random task-based self-check     run_random_tasks.do        tb_add_sub_4_random
  8   Plan-based coverage              run_plan_coverage.do       tb_add_sub_plan_coverage
  9   Golden reference model           run_golden_model.do        tb_add_sub_golden_model
  10  FSM-based testcase               run_fsm_based.do           tb_add_sub_fsm_based
  11  File-scan testcase ($fscanf)     run_file_scan.do           tb_add_sub_file_scan
  12  File I/O testcase ($readmemb)    run_file_io.do             tb_add_sub_file_io
  13  Directed driver/monitor/scoreb.  run_directed_dms.do        tb_add_sub_4_directed
  14  Directed testcase                run_direct.do              tb_add_sub_direct
  15  Self-check, counter style        run_counter_style.do       add_sub_4_tb_selfcheck
  16  Constrained random testcase      run_constrained_random.do  tb_add_sub_constrained_random
  17  Bus functional model + SB + cov  run_bfm.do                 adder_subtractor_testbench
  18  Full regression                  run_all.do / run_all_bug.do (all 17)
  19  Assertion-style testcase         run_assertion_based.do     tb_add_sub_assertion_based

EXPECTED RESULTS
  Correct design : all 17 print RESULT: TEST PASSED
  With BUG       : every testbench that applies a sum >= 16 or a negative
                   difference prints TEST FAILED (exhaustive ones: 120 ADD +
                   120 SUB failures = 240 for self-check, golden, counter, BFM)
  The random testbenches fail with the bug unless no random pair happens to
  carry or go negative, which is very unlikely.

WHAT WAS CORRECTED COMPARED WITH THE REFERENCE PROJECT
  - Golden model: 1-bit 'mode' used as a for-loop counter never ended
    (the run had to be stopped with Break); the golden model was also a
    copy of the DUT. Now an integer loop and an independent model
    (a + ~b + 1 in 5 bits).
  - FSM testcase: printed each result one state late with wrong labels
    (e.g. "SUB 3-7 -> y=3") and checked nothing. Now checked in the state
    that applied the operation.
  - File I/O and file-scan: vector paths did not exist when run from the
    do folder; file I/O had no expected values. Now ../vectors/... paths,
    expected value in every vector, results written to add_sub_results.log.
  - Directed, random, constrained, seed, sequential and task-based
    testbenches only printed values. All now compare with the expected
    value and print PASS/FAIL and a final RESULT line.
  - Assertion style: now six named properties checked on all 512 inputs.
  - Counter style: now a real 9-bit counter over all 512 combinations,
    checked on the opposite clock edge (no race).
  - Do files: no 'quit -f' (Questa stays open), -onfinish stop so $finish
    does not stop the regression, BUG option on every do file.
