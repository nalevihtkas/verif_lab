// ============================================================================
// tb_add_sub_golden_model.v  --  GOLDEN REFERENCE MODEL TESTCASE
//   The DUT and an independent golden model (add_sub_4_ref.v) get the same
//   inputs; their outputs are compared for all 512 combinations.
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_golden_model;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y_dut, y_ref;
  integer    i, j, m, errors;

  add_sub_4     dut    (.a(a), .b(b), .mode(mode), .y(y_dut));
  add_sub_4_ref golden (.a(a), .b(b), .mode(mode), .y(y_ref));

  initial begin
    errors = 0;
    $display("=========================================================");
    $display("TB: tb_add_sub_golden_model  --  GOLDEN REFERENCE MODEL TESTCASE");
    $display("=========================================================");
    for (m = 0; m < 2; m = m + 1)
      for (i = 0; i < 16; i = i + 1)
        for (j = 0; j < 16; j = j + 1) begin
          a = i;  b = j;  mode = m;
          #1;
          if (y_dut !== y_ref) begin
            errors = errors + 1;
            $display("MISMATCH: a=%b b=%b mode=%b DUT=%b GOLDEN=%b", a, b, mode, y_dut, y_ref);
          end
        end
    if (errors == 0) $display("[TB tb_add_sub_golden_model] GOLDEN MODEL CHECK PASSED");
    else             $display("[TB tb_add_sub_golden_model] GOLDEN MODEL CHECK FAILED: %0d mismatches", errors);
    $display("[TB tb_add_sub_golden_model] RESULT: %s (errors=%0d)", (errors == 0) ? "TEST PASSED" : "TEST FAILED", errors);
    $display("[TB tb_add_sub_golden_model] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
