// ============================================================================
// tb_add_sub_constrained_random.v  --  CONSTRAINED RANDOM TESTCASE
//   Constraints (plain Verilog, "generate and reject" method):
//     C1 : a and b in 0..9
//     C2 : for SUB, a >= b  (non-negative result)
//   A random candidate that breaks a rule is rejected and a new one drawn.
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_constrained_random;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  reg  [4:0] expected;
  integer    count, rejected, errors;

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  initial begin
    count = 0;  rejected = 0;  errors = 0;
    $display("=========================================================");
    $display("TB: tb_add_sub_constrained_random  --  CONSTRAINED RANDOM");
    $display("Constraints: a,b in [0..9];  SUB only when a >= b");
    $display("=========================================================");
    while (count < 30) begin
      a = $random;  b = $random;  mode = $random;
      if (a > 9 || b > 9 || (mode && a < b))
        rejected = rejected + 1;              // breaks a constraint: try again
      else begin
        #5;
        expected = mode ? ({1'b0, a} - {1'b0, b}) : ({1'b0, a} + {1'b0, b});
        if (y === expected)
          $display("Sample %0d : a=%0d b=%0d mode=%b -> y=%b  PASS", count, a, b, mode, y);
        else begin
          errors = errors + 1;
          $display("Sample %0d : a=%0d b=%0d mode=%b -> y=%b  FAIL (expected %b)", count, a, b, mode, y, expected);
        end
        count = count + 1;
      end
    end
    $display("Accepted = %0d, rejected candidates = %0d", count, rejected);
    $display("[TB tb_add_sub_constrained_random] RESULT: %s (errors=%0d)", (errors == 0) ? "TEST PASSED" : "TEST FAILED", errors);
    $display("[TB tb_add_sub_constrained_random] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
