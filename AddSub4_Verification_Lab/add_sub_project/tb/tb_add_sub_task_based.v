// ============================================================================
// tb_add_sub_task_based.v  --  TASK-BASED TESTBENCH
//   Stimulus is applied through a reusable task: apply(a, b, mode).
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_task_based;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  reg  [4:0] expected;
  integer    errors;

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  // task: drive one operation and print the result
  task apply;
    input [3:0] ta, tb_v;
    input       tm;
    begin
      a = ta;  b = tb_v;  mode = tm;
      #5;
      expected = tm ? ({1'b0, ta} - {1'b0, tb_v}) : ({1'b0, ta} + {1'b0, tb_v});
      if (y === expected)
        $display("time=%0t a=%b b=%b mode=%b -> y=%b  PASS", $time, a, b, mode, y);
      else begin
        errors = errors + 1;
        $display("time=%0t a=%b b=%b mode=%b -> y=%b  FAIL (expected %b)", $time, a, b, mode, y, expected);
      end
    end
  endtask

  initial begin
    errors = 0;
    $display("=========================================================");
    $display("TB: tb_add_sub_task_based  --  TASK-BASED TESTCASE");
    $display("=========================================================");
    apply(4'b0001, 4'b0010, 1'b0);   // 1 + 2  = 3
    apply(4'b1001, 4'b0100, 1'b1);   // 9 - 4  = 5
    apply(4'b1111, 4'b0001, 1'b0);   // 15 + 1 = 16 (carry)
    apply(4'b1010, 4'b1100, 1'b1);   // 10 - 12 = -2 -> 11110
    apply(4'b0111, 4'b0111, 1'b1);   // 7 - 7  = 0
    $display("[TB tb_add_sub_task_based] RESULT: %s (errors=%0d)", (errors == 0) ? "TEST PASSED" : "TEST FAILED", errors);
    $display("[TB tb_add_sub_task_based] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
