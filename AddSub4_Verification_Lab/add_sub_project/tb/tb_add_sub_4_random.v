// ============================================================================
// tb_add_sub_4_random.v  --  RANDOM TASK-BASED SELF-CHECK
//   One task generates random stimulus, a second task checks the result.
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_4_random;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  integer    pass_cnt, fail_cnt, k;

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  // reference calculation
  function [4:0] model;
    input [3:0] fa, fb;
    input       fm;
    begin
      model = fm ? ({1'b0, fa} - {1'b0, fb}) : ({1'b0, fa} + {1'b0, fb});
    end
  endfunction

  // task 1: random stimulus
  task gen_random;
    begin
      a    = $random;
      b    = $random;
      mode = $random;
      #1000;
      $display("time=%0t a=%b b=%b mode=%b -> y=%b", $time, a, b, mode, y);
    end
  endtask

  // task 2: self-check
  task check;
    begin
      if (y === model(a, b, mode)) begin
        pass_cnt = pass_cnt + 1;
        $display("PASS : a=%b b=%b mode=%b -> y=%b", a, b, mode, y);
      end
      else begin
        fail_cnt = fail_cnt + 1;
        $display("FAIL : a=%b b=%b mode=%b expected=%b actual=%b",
                 a, b, mode, model(a, b, mode), y);
      end
    end
  endtask

  initial begin
    pass_cnt = 0;  fail_cnt = 0;
    $display("=========================================================");
    $display("TB: tb_add_sub_4_random  --  RANDOM TASK-BASED SELF-CHECK");
    $display("=========================================================");
    for (k = 0; k < 10; k = k + 1) begin
      gen_random;
      check;
    end
    $display("PASS=%0d FAIL=%0d", pass_cnt, fail_cnt);
    $display("[TB tb_add_sub_4_random] RESULT: %s (errors=%0d)", (fail_cnt == 0) ? "TEST PASSED" : "TEST FAILED", fail_cnt);
    $display("[TB tb_add_sub_4_random] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
