// ============================================================================
// tb_add_sub_self_check.v  --  SELF-CHECKING TESTCASE
//   The testbench computes the expected value and compares automatically.
//   All 512 combinations (16 x 16 x 2 modes) are checked.
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_self_check;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  reg  [4:0] expected;
  integer    i, j, m, errors;

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  initial begin
    $display("=========================================================");
    $display("TB: tb_add_sub_self_check  --  SELF-CHECKING TESTCASE");
    $display("=========================================================");
    errors = 0;
    for (m = 0; m < 2; m = m + 1)
      for (i = 0; i < 16; i = i + 1)
        for (j = 0; j < 16; j = j + 1) begin
          a = i;  b = j;  mode = m;
          #1;
          expected = mode ? ({1'b0, a} - {1'b0, b}) : ({1'b0, a} + {1'b0, b});
          if (y !== expected) begin
            errors = errors + 1;
            $display("ERROR: a=%b b=%b mode=%b expected=%b actual=%b", a, b, mode, expected, y);
          end
        end
    if (errors == 0) $display("[TB tb_add_sub_self_check] SELF-CHECK PASSED: no mismatches");
    else             $display("[TB tb_add_sub_self_check] SELF-CHECK FAILED: %0d mismatches", errors);
    $display("[TB tb_add_sub_self_check] RESULT: %s (errors=%0d)", (errors == 0) ? "TEST PASSED" : "TEST FAILED", errors);
    $display("[TB tb_add_sub_self_check] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
