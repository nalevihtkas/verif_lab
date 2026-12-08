// ============================================================================
// tb_add_sub_seed_constrained.v  --  SEED-BASED CONSTRAINED RANDOM TESTCASE
//   Constraints (written as arithmetic, since plain Verilog has no
//   'constraint' keyword):
//     a in 4..15, b in 0..a   (for SUB the result is never negative)
//   Fixed seed (+SEED=n) makes every run repeatable.
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_seed_constrained;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  reg  [4:0] expected;
  integer    i, seed, errors;

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  initial begin
    if (!$value$plusargs("SEED=%d", seed)) seed = 305419896;   // 0x12345678
    errors = 0;
    $display("=========================================================");
    $display("TB: tb_add_sub_seed_constrained  --  SEED-BASED CONSTRAINED RANDOM");
    $display("=========================================================");
    $display("Using random seed = %0d", seed);
    for (i = 0; i < 20; i = i + 1) begin
      a    = 4 + {$random(seed)} % 12;          // 4 .. 15
      b    = {$random(seed)} % (a + 1);         // 0 .. a
      mode = {$random(seed)} % 2;
      #5;
      expected = mode ? ({1'b0, a} - {1'b0, b}) : ({1'b0, a} + {1'b0, b});
      $display("i=%0d : a=%b b=%b mode=%b -> y=%b", i, a, b, mode, y);
      if (y !== expected) begin
        errors = errors + 1;
        $display("ERROR: expected=%b", expected);
      end
      if (mode && y[4]) begin errors = errors + 1; $display("CONSTRAINT VIOLATION: negative result"); end
    end
    $display("[TB tb_add_sub_seed_constrained] RESULT: %s (errors=%0d)", (errors == 0) ? "TEST PASSED" : "TEST FAILED", errors);
    $display("[TB tb_add_sub_seed_constrained] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
