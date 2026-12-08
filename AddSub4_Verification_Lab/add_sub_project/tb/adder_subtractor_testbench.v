// ============================================================================
// adder_subtractor_testbench.v  --  BFM + SCOREBOARD + COVERAGE
//   Transactions are sent through the BFM; a scoreboard compares each result
//   with a reference model; simple coverage counters record which operand
//   values, operations and result types (carry, negative, zero) were seen.
// ============================================================================
`timescale 1ns/1ps
module adder_subtractor_testbench;
  wire [3:0] a, b;
  wire       mode;
  wire [4:0] y;
  reg  [4:0] result;
  integer    i, j, k, errors, items_hit;
  integer    a_hit [0:15];
  integer    b_hit [0:15];
  integer    add_cnt, sub_cnt, carry_cnt, neg_cnt, zero_cnt;

  add_sub_4            dut (.a(a), .b(b), .mode(mode), .y(y));
  adder_subtractor_bfm bfm (.a(a), .b(b), .mode(mode), .y(y));

  function [4:0] reference_model;
    input [3:0] fa, fb;
    input       fm;
    begin
      reference_model = fm ? ({1'b0, fa} - {1'b0, fb}) : ({1'b0, fa} + {1'b0, fb});
    end
  endfunction

  // scoreboard: compare and record coverage
  task scoreboard;
    input [3:0] sa, sb_;
    input       sm;
    input [4:0] actual;
    begin
      if (actual !== reference_model(sa, sb_, sm)) begin
        errors = errors + 1;
        $display("SCOREBOARD ERROR: a=%0d b=%0d mode=%b DUT=%b REF=%b",
                 sa, sb_, sm, actual, reference_model(sa, sb_, sm));
      end
      a_hit[sa]  = a_hit[sa]  + 1;
      b_hit[sb_] = b_hit[sb_] + 1;
      if (sm == 0) begin add_cnt = add_cnt + 1; if (actual[4]) carry_cnt = carry_cnt + 1; end
      else         begin sub_cnt = sub_cnt + 1; if (actual[4]) neg_cnt   = neg_cnt   + 1; end
      if (actual == 0) zero_cnt = zero_cnt + 1;
    end
  endtask

  initial begin
    errors = 0;  add_cnt = 0;  sub_cnt = 0;  carry_cnt = 0;  neg_cnt = 0;  zero_cnt = 0;
    for (k = 0; k < 16; k = k + 1) begin a_hit[k] = 0; b_hit[k] = 0; end
    $display("=========================================================");
    $display("TB : adder_subtractor_testbench  --  BFM + SCOREBOARD + COVERAGE");
    $display("=========================================================");

    for (i = 0; i < 16; i = i + 1)
      for (j = 0; j < 16; j = j + 1) begin
        bfm.do_add(i, j, result);   scoreboard(i, j, 1'b0, result);
        bfm.do_sub(i, j, result);   scoreboard(i, j, 1'b1, result);
      end

    // coverage: 16 a values + 16 b values + ADD + SUB + carry + negative + zero = 37 items
    items_hit = 0;
    for (k = 0; k < 16; k = k + 1) begin
      if (a_hit[k] > 0) items_hit = items_hit + 1;
      if (b_hit[k] > 0) items_hit = items_hit + 1;
    end
    items_hit = items_hit + (add_cnt > 0) + (sub_cnt > 0) + (carry_cnt > 0) + (neg_cnt > 0) + (zero_cnt > 0);

    $display("Transactions: ADD=%0d SUB=%0d  carry=%0d negative=%0d zero=%0d",
             add_cnt, sub_cnt, carry_cnt, neg_cnt, zero_cnt);
    $display("Coverage items hit: %0d of 37 (%0d %%)", items_hit, (items_hit * 100) / 37);
    $display("Scoreboard errors : %0d", errors);
    $display("[TB adder_subtractor_testbench] RESULT: %s (errors=%0d)", (errors == 0 && items_hit == 37) ? "TEST PASSED" : "TEST FAILED", errors);
    $display("[TB adder_subtractor_testbench] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
