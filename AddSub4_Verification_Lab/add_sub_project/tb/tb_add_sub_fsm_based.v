// ============================================================================
// tb_add_sub_fsm_based.v  --  FSM-BASED TESTCASE
//   A state machine inside the testbench generates the stimulus. Each state
//   applies one kind of operation; the result is checked on the next clock.
//   States: IDLE -> ADD -> SUB_POS -> SUB_NEG -> ADD_CARRY -> ZERO -> DONE
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_fsm_based;
  reg        clk;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  reg  [2:0] state;
  integer    errors, n;

  localparam IDLE = 3'd0, ADD = 3'd1, SUB_POS = 3'd2, SUB_NEG = 3'd3,
             ADD_CARRY = 3'd4, ZERO = 3'd5, DONE = 3'd6;

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  initial clk = 0;
  always #8 clk = ~clk;

  // check the operation applied in the previous state
  task check_and_print;
    reg [4:0] expected;
    integer   yv;                       // y as a signed decimal value
    begin
      expected = mode ? ({1'b0, a} - {1'b0, b}) : ({1'b0, a} + {1'b0, b});
      yv = (mode && y[4]) ? (y - 32) : y;   // negative only for SUB with sign bit set
      n = n + 1;
      $display("FSM State %0d: %s %0d%s%0d -> y=%0d (binary %b) %s",
               n, mode ? "SUB" : "ADD", a, mode ? "-" : "+", b,
               yv, y, (y === expected) ? "PASS" : "FAIL");
      if (y !== expected) errors = errors + 1;
    end
  endtask

  // next-state and stimulus logic
  always @(posedge clk) begin
    case (state)
      IDLE:      begin a <= 4'd2;  b <= 4'd3;  mode <= 1'b0; state <= ADD;       end
      ADD:       begin check_and_print;
                       a <= 4'd9;  b <= 4'd6;  mode <= 1'b1; state <= SUB_POS;   end
      SUB_POS:   begin check_and_print;
                       a <= 4'd3;  b <= 4'd7;  mode <= 1'b1; state <= SUB_NEG;   end
      SUB_NEG:   begin check_and_print;
                       a <= 4'd12; b <= 4'd9;  mode <= 1'b0; state <= ADD_CARRY; end
      ADD_CARRY: begin check_and_print;
                       a <= 4'd0;  b <= 4'd0;  mode <= 1'b0; state <= ZERO;      end
      ZERO:      begin check_and_print;                      state <= DONE;      end
      DONE:      begin
                   $display("[TB tb_add_sub_fsm_based] RESULT: %s (errors=%0d)", (errors == 0) ? "TEST PASSED" : "TEST FAILED", errors);
                   $display("[TB tb_add_sub_fsm_based] TESTCASE COMPLETED at time %0t", $time);
                   $finish;
                 end
    endcase
  end

  initial begin
    errors = 0;  n = 0;  state = IDLE;
    $display("=========================================================");
    $display("TB: tb_add_sub_fsm_based  --  FSM-BASED TESTCASE");
    $display("=========================================================");
  end
endmodule
