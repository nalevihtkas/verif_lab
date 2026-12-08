// ============================================================================
// tb_add_sub_direct.v  --  DIRECTED TESTCASE
//   Hand-chosen ADD and SUB cases; the expected result of each is written
//   in the testbench (worked out from the specification, not computed).
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_direct;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  integer    errors;

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  task directed;
    input [3:0] ta, tb_v;
    input       tm;
    input [4:0] exp_y;                 // expected value written by hand
    begin
      a = ta;  b = tb_v;  mode = tm;
      #10;
      if (y === exp_y)
        $display("%4t   %b  %b   %b   |  %b   PASS", $time, a, b, mode, y);
      else begin
        errors = errors + 1;
        $display("%4t   %b  %b   %b   |  %b   FAIL (expected %b)", $time, a, b, mode, y, exp_y);
      end
    end
  endtask

  initial begin
    errors = 0;
    $display("=========================================================");
    $display("TB: tb_add_sub_direct  --  DIRECTED TESTCASE");
    $display("=========================================================");
    $display(" time   a     b   mode  |  y");
    directed(4'd1,  4'd2,  1'b0, 5'b00011);   // 1 + 2   = 3
    directed(4'd4,  4'd2,  1'b1, 5'b00010);   // 4 - 2   = 2
    directed(4'd7,  4'd5,  1'b0, 5'b01100);   // 7 + 5   = 12
    directed(4'd9,  4'd3,  1'b1, 5'b00110);   // 9 - 3   = 6
    directed(4'd15, 4'd1,  1'b0, 5'b10000);   // 15 + 1  = 16 (carry)
    directed(4'd15, 4'd15, 1'b0, 5'b11110);   // 15 + 15 = 30 (maximum)
    directed(4'd0,  4'd0,  1'b0, 5'b00000);   // 0 + 0   = 0
    directed(4'd7,  4'd7,  1'b1, 5'b00000);   // 7 - 7   = 0
    directed(4'd2,  4'd4,  1'b1, 5'b11110);   // 2 - 4   = -2
    directed(4'd0,  4'd15, 1'b1, 5'b10001);   // 0 - 15  = -15 (minimum)
    $display("[TB tb_add_sub_direct] RESULT: %s (errors=%0d)", (errors == 0) ? "TEST PASSED" : "TEST FAILED", errors);
    $display("[TB tb_add_sub_direct] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
