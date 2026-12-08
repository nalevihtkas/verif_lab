// ============================================================================
// tb_add_sub_assertion_based.v  --  ASSERTION-STYLE TESTCASE (plain Verilog)
//   Properties of the design are written once and checked on every one of
//   the 512 input combinations. Each failing property is reported by name.
//     P1 : no X or Z on y
//     P2 : ADD value   : mode = 0 -> y == a + b
//     P3 : ADD carry   : mode = 0 -> y[4] == (a + b > 15)
//     P4 : SUB value   : mode = 1 -> y == a - b (5-bit two's complement)
//     P5 : SUB sign    : mode = 1 -> y[4] == (a < b)
//     P6 : SUB zero    : mode = 1 and a == b -> y == 0
//   (SystemVerilog 'assert property' does the same job with less code.)
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_assertion_based;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  integer    i, j, m, k, fails;
  integer    checked [1:6];            // how often each property was evaluated
  integer    failed  [1:6];            // how often each property failed

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  // evaluate one property: id, enable (antecedent), condition (consequent)
  task assert_prop;
    input integer id;
    input         enable;
    input         cond;
    begin
      if (enable) begin
        checked[id] = checked[id] + 1;
        if (cond !== 1'b1) begin
          failed[id] = failed[id] + 1;
          fails = fails + 1;
          $display("ASSERTION P%0d FAILED: a=%0d b=%0d mode=%b y=%b", id, a, b, mode, y);
        end
      end
    end
  endtask

  initial begin
    fails = 0;
    for (k = 1; k <= 6; k = k + 1) begin checked[k] = 0; failed[k] = 0; end
    $display("=========================================================");
    $display("TB: tb_add_sub_assertion_based  --  ASSERTION STYLE TESTCASE");
    $display("=========================================================");
    for (m = 0; m < 2; m = m + 1)
      for (i = 0; i < 16; i = i + 1)
        for (j = 0; j < 16; j = j + 1) begin
          a = i;  b = j;  mode = m;
          #1;
          assert_prop(1, 1'b1,               (^y !== 1'bx));
          assert_prop(2, mode == 0,          y == ({1'b0, a} + {1'b0, b}));
          assert_prop(3, mode == 0,          y[4] == ({1'b0, a} + {1'b0, b} > 15));
          assert_prop(4, mode == 1,          y == ({1'b0, a} - {1'b0, b}));
          assert_prop(5, mode == 1,          y[4] == (a < b));
          assert_prop(6, mode == 1 && a == b, y == 5'd0);
        end

    $display("\n--------------- ASSERTION SUMMARY ---------------");
    $display("P1 no X/Z   : checked %0d, failed %0d", checked[1], failed[1]);
    $display("P2 ADD value: checked %0d, failed %0d", checked[2], failed[2]);
    $display("P3 ADD carry: checked %0d, failed %0d", checked[3], failed[3]);
    $display("P4 SUB value: checked %0d, failed %0d", checked[4], failed[4]);
    $display("P5 SUB sign : checked %0d, failed %0d", checked[5], failed[5]);
    $display("P6 SUB zero : checked %0d, failed %0d", checked[6], failed[6]);
    if (fails == 0) $display("All assertions passed");
    $display("[TB tb_add_sub_assertion_based] RESULT: %s (errors=%0d)", (fails == 0) ? "TEST PASSED" : "TEST FAILED", fails);
    $display("[TB tb_add_sub_assertion_based] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
