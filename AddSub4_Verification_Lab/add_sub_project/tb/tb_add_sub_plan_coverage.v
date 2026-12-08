// ============================================================================
// tb_add_sub_plan_coverage.v  --  PLAN-BASED COVERAGE TESTBENCH
//   A verification plan with 6 categories, 100 planned tests in total.
//   Every test is applied, checked and counted ("hit"). At the end the
//   testbench reports, per category, tests executed / planned and errors,
//   and the overall plan coverage. (Counters only - no covergroups.)
//
//   Cat 1 : ADD, no carry       (a + b <= 15)   tests  1 - 20
//   Cat 2 : ADD with carry      (a + b >= 16)   tests 21 - 35
//   Cat 3 : SUB, positive       (a > b)         tests 36 - 50
//   Cat 4 : SUB, zero result    (a == b)        tests 51 - 60
//   Cat 5 : SUB, negative       (a < b)         tests 61 - 80
//   Cat 6 : corner values 0/15, both modes      tests 81 - 100
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_plan_coverage;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  reg  [4:0] expected;
  integer    t, cat, k, errors;
  integer    test_hit  [1:100];
  integer    planned   [1:6];
  integer    executed  [1:6];
  integer    cat_err   [1:6];
  integer    cats_done;

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  // pick operands that belong to the given category
  task pick;
    input integer c;
    input integer tn;
    begin
      case (c)
        1: begin mode = 0; a = $random; b = $random;
                 while ({1'b0,a} + {1'b0,b} > 15) begin a = $random; b = $random; end end
        2: begin mode = 0; a = $random; b = $random;
                 while ({1'b0,a} + {1'b0,b} < 16) begin a = $random; b = $random; end end
        3: begin mode = 1; a = $random; b = $random;
                 while (a <= b) begin a = $random; b = $random; end end
        4: begin mode = 1; a = $random; b = a; end
        5: begin mode = 1; a = $random; b = $random;
                 while (a >= b) begin a = $random; b = $random; end end
        6: begin                                   // 8 corner combinations, repeated
                 k    = (tn - 81) % 8;
                 a    = (k & 1) ? 4'd15 : 4'd0;
                 b    = (k & 2) ? 4'd15 : 4'd0;
                 mode = (k & 4) ? 1'b1  : 1'b0;
           end
      endcase
    end
  endtask

  function integer category_of;
    input integer tn;
    begin
      if      (tn <= 20) category_of = 1;
      else if (tn <= 35) category_of = 2;
      else if (tn <= 50) category_of = 3;
      else if (tn <= 60) category_of = 4;
      else if (tn <= 80) category_of = 5;
      else               category_of = 6;
    end
  endfunction

  initial begin
    errors = 0;  cats_done = 0;
    for (k = 1; k <= 6; k = k + 1) begin planned[k] = 0; executed[k] = 0; cat_err[k] = 0; end
    for (t = 1; t <= 100; t = t + 1) begin test_hit[t] = 0; planned[category_of(t)] = planned[category_of(t)] + 1; end

    $display("=========================================================");
    $display("TB: tb_add_sub_plan_coverage  --  PLAN-BASED COVERAGE TESTBENCH");
    $display("=========================================================");

    for (t = 1; t <= 100; t = t + 1) begin
      cat = category_of(t);
      pick(cat, t);
      #1;
      expected = mode ? ({1'b0, a} - {1'b0, b}) : ({1'b0, a} + {1'b0, b});
      test_hit[t]   = test_hit[t] + 1;
      executed[cat] = executed[cat] + 1;
      if (y === expected)
        $display("PASS (Cat %0d, Test %0d): a=%b b=%b mode=%b -> y=%b", cat, t, a, b, mode, y);
      else begin
        errors = errors + 1;
        cat_err[cat] = cat_err[cat] + 1;
        $display("FAIL (Cat %0d, Test %0d): a=%b b=%b mode=%b expected=%b actual=%b",
                 cat, t, a, b, mode, expected, y);
      end
    end

    $display("\n------------------ PLAN COVERAGE REPORT ------------------");
    for (k = 1; k <= 6; k = k + 1) begin
      $display("Category %0d : executed %0d / %0d planned (%0d %%), errors %0d",
               k, executed[k], planned[k], (executed[k] * 100) / planned[k], cat_err[k]);
      if (executed[k] == planned[k]) cats_done = cats_done + 1;
    end
    for (t = 1; t <= 100; t = t + 1)
      $display("Test ID %0d: %0d hits", t, test_hit[t]);
    $display("Plan coverage: %0d of 6 categories complete (%0d %%)", cats_done, (cats_done * 100) / 6);
    if (errors == 0 && cats_done == 6) $display("OVERALL RESULT: ALL PLAN TESTS PASSED");
    else                               $display("OVERALL RESULT: %0d ERRORS", errors);
    $display("[TB tb_add_sub_plan_coverage] RESULT: %s (errors=%0d)", (errors == 0) ? "TEST PASSED" : "TEST FAILED", errors);
    $display("[TB tb_add_sub_plan_coverage] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
