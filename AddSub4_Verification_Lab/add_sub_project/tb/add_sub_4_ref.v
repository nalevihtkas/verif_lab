// ============================================================================
// add_sub_4_ref.v  --  GOLDEN REFERENCE MODEL (written in a different style)
//   Subtraction as a + (~b) + 1 in 5 bits (two's complement), so the model
//   does not simply copy the DUT's code.
// ============================================================================
module add_sub_4_ref (
  input      [3:0] a,
  input      [3:0] b,
  input            mode,
  output reg [4:0] y
);
  reg [4:0] bx;
  always @(*) begin
    bx = mode ? ~{1'b0, b} : {1'b0, b};   // invert b for subtraction
    y  = {1'b0, a} + bx + mode;           // + 1 completes two's complement
  end
endmodule
