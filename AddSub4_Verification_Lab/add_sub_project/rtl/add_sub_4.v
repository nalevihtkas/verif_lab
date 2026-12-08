// ============================================================================
// add_sub_4.v  --  DUT: 4-bit adder-subtractor
//   mode = 0 : y = a + b           (0 .. 30, y[4] = carry)
//   mode = 1 : y = a - b           (5-bit two's complement, -15 .. 15)
//   Example  : 10 - 11 = -1  -> y = 5'b11111
// Bug version for checking the testbenches: compile with +define+BUG
//   (the 5th bit is lost: carry for ADD, sign for SUB)
// ============================================================================
module add_sub_4 (
  input  [3:0] a,
  input  [3:0] b,
  input        mode,
  output [4:0] y
);
`ifdef BUG
  assign y = mode ? {1'b0, a - b} : {1'b0, a + b};          // BUG: 4-bit result
`else
  assign y = mode ? ({1'b0, a} - {1'b0, b}) : ({1'b0, a} + {1'b0, b});
`endif
endmodule
