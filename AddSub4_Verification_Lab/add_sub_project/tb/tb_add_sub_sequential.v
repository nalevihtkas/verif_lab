// ============================================================================
// tb_add_sub_sequential.v  --  SEQUENTIAL TESTCASE
//   Inputs are applied in order over a continuous range:
//   ADD: a = 0..15 with b = 3,   SUB: a = 10 with b = 0..15
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_sequential;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  integer    i, errors;

  task check;
    begin
      if (y !== (mode ? ({1'b0, a} - {1'b0, b}) : ({1'b0, a} + {1'b0, b}))) begin
        errors = errors + 1;
        $display("  ^ FAIL");
      end
    end
  endtask

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  initial begin
    errors = 0;
    $display("=========================================================");
    $display("TB: tb_add_sub_sequential  --  SEQUENTIAL TESTCASE");
    $display("=========================================================");
    mode = 1'b0;  b = 4'd3;
    for (i = 0; i < 16; i = i + 1) begin
      a = i;  #5;
      $display("ADD: a=%b b=%b -> y=%b", a, b, y);
      check;
    end
    mode = 1'b1;  a = 4'd10;
    for (i = 0; i < 16; i = i + 1) begin
      b = i;  #5;
      $display("SUB: a=%b b=%b -> y=%b", a, b, y);
      check;
    end
    $display("[TB tb_add_sub_sequential] RESULT: %s (errors=%0d)", (errors == 0) ? "TEST PASSED" : "TEST FAILED", errors);
    $display("[TB tb_add_sub_sequential] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
