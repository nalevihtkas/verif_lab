// ============================================================================
// tb_add_sub_random.v  --  RANDOM TESTCASE
//   20 random input combinations using $random (simulator's default seed).
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_random;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  reg  [4:0] expected;
  integer    i, errors;

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  initial begin
    errors = 0;
    $display("=========================================================");
    $display("TB: tb_add_sub_random  --  RANDOM TESTCASE");
    $display("=========================================================");
    for (i = 0; i < 20; i = i + 1) begin
      a    = $random;
      b    = $random;
      mode = $random;
      #5;
      expected = mode ? ({1'b0, a} - {1'b0, b}) : ({1'b0, a} + {1'b0, b});
      if (y === expected)
        $display("i=%0d : a=%b b=%b mode=%b -> y=%b  PASS", i, a, b, mode, y);
      else begin
        errors = errors + 1;
        $display("i=%0d : a=%b b=%b mode=%b -> y=%b  FAIL (expected %b)", i, a, b, mode, y, expected);
      end
    end
    $display("[TB tb_add_sub_random] RESULT: %s (errors=%0d)", (errors == 0) ? "TEST PASSED" : "TEST FAILED", errors);
    $display("[TB tb_add_sub_random] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
