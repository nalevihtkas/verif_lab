// ============================================================================
// adder_subtractor_bfm.v  --  BUS FUNCTIONAL MODEL for add_sub_4
//   The BFM owns the DUT input pins and offers transaction-level tasks.
//   The testbench calls bfm.do_add(...) / bfm.do_sub(...) instead of
//   toggling individual signals.
// ============================================================================
`timescale 1ns/1ps
module adder_subtractor_bfm (
  output reg [3:0] a,
  output reg [3:0] b,
  output reg       mode,
  input      [4:0] y
);
  initial begin a = 0; b = 0; mode = 0; end

  // generic transaction: apply operands, wait, return the DUT result
  task do_op;
    input  [3:0] op_a, op_b;
    input        op_mode;
    output [4:0] result;
    begin
      a = op_a;  b = op_b;  mode = op_mode;
      #5;
      result = y;
    end
  endtask

  task do_add;                          // ADD transaction
    input  [3:0] op_a, op_b;
    output [4:0] result;
    begin
      do_op(op_a, op_b, 1'b0, result);
    end
  endtask

  task do_sub;                          // SUB transaction
    input  [3:0] op_a, op_b;
    output [4:0] result;
    begin
      do_op(op_a, op_b, 1'b1, result);
    end
  endtask
endmodule
