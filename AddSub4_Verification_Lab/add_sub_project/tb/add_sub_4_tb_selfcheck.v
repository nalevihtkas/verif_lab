// ============================================================================
// add_sub_4_tb_selfcheck.v  --  COUNTER-STYLE SELF-CHECK
//   A 9-bit counter supplies every input combination: {mode, a, b} = count.
//   The counter steps on the rising clock edge; the result is checked on the
//   falling edge, after the DUT output has settled (no race).
//   512 clock cycles cover all ADD and SUB combinations.
// ============================================================================
`timescale 1ns/1ps
module add_sub_4_tb_selfcheck;
  reg        clk;
  reg  [9:0] count;                    // 10 bits so that 512 can be detected
  wire [3:0] a, b;
  wire       mode;
  wire [4:0] y;
  reg  [4:0] expected;
  integer    pass_cnt, fail_cnt;

  assign {mode, a, b} = count[8:0];    // counter drives the inputs

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  initial clk = 1;                     // first falling edge at 5 ns checks count 0
  always #5 clk = ~clk;

  always @(posedge clk)
    count <= count + 1;                // next combination

  always @(negedge clk) begin          // check half a clock later
    if (count < 512) begin
      expected = mode ? ({1'b0, a} - {1'b0, b}) : ({1'b0, a} + {1'b0, b});
      if (y === expected) pass_cnt = pass_cnt + 1;
      else begin
        fail_cnt = fail_cnt + 1;
        $display("DUT Error at time %0t: a=%b b=%b mode=%b expected=%b got=%b",
                 $time, a, b, mode, expected, y);
      end
    end
    else begin
      $display("Counter reached %0d: PASS=%0d FAIL=%0d", count, pass_cnt, fail_cnt);
      $display("[TB add_sub_4_tb_selfcheck] RESULT: %s (errors=%0d)", (fail_cnt == 0) ? "TEST PASSED" : "TEST FAILED", fail_cnt);
      $display("[TB add_sub_4_tb_selfcheck] TESTCASE COMPLETED at time %0t", $time);
      $finish;
    end
  end

  initial begin
    count = 0;  pass_cnt = 0;  fail_cnt = 0;
    $display("=========================================================");
    $display("TB: add_sub_4_tb_selfcheck  --  COUNTER-STYLE SELF-CHECK");
    $display("=========================================================");
  end
endmodule
