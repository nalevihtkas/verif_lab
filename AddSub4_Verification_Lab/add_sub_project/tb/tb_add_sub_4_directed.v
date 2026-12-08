// ============================================================================
// tb_add_sub_4_directed.v  --  DIRECTED DRIVER / MONITOR / SCOREBOARD
//   driver     : task that applies inputs, then triggers the monitor
//   monitor    : always block that captures inputs and output
//   scoreboard : task that compares actual with expected and counts
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_4_directed;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  event      sample_ev;                 // driver -> monitor handshake
  reg  [3:0] mon_a, mon_b;
  reg        mon_mode;
  reg  [4:0] mon_y;
  integer    sb_pass, sb_fail;

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  // ---------------- driver ----------------
  task driver;
    input [3:0] da, db;
    input       dm;
    begin
      a = da;  b = db;  mode = dm;
      #5;
      -> sample_ev;                     // tell the monitor to sample
      #5;
    end
  endtask

  // ---------------- scoreboard ----------------
  task scoreboard;
    input [3:0] sa, sb_;
    input       sm;
    input [4:0] actual;
    reg   [4:0] expected;
    begin
      expected = sm ? ({1'b0, sa} - {1'b0, sb_}) : ({1'b0, sa} + {1'b0, sb_});
      if (actual === expected) begin
        sb_pass = sb_pass + 1;
        $display("SCOREBOARD PASS: a=%b b=%b mode=%b -> y=%b", sa, sb_, sm, actual);
      end
      else begin
        sb_fail = sb_fail + 1;
        $display("SCOREBOARD FAIL: a=%b b=%b mode=%b expected=%b actual=%b",
                 sa, sb_, sm, expected, actual);
      end
    end
  endtask

  // ---------------- monitor ----------------
  always @(sample_ev) begin
    mon_a = a;  mon_b = b;  mon_mode = mode;  mon_y = y;
    $display("MONITOR: time=%0t a=%b b=%b mode=%b y=%b", $time, mon_a, mon_b, mon_mode, mon_y);
    scoreboard(mon_a, mon_b, mon_mode, mon_y);
  end

  // ---------------- directed test ----------------
  initial begin
    sb_pass = 0;  sb_fail = 0;
    $display("=========================================================");
    $display("TB: tb_add_sub_4_directed  --  DIRECTED DRIVER/MONITOR/SCOREBOARD");
    $display("=========================================================");
    driver(4'd3,  4'd4,  1'b0);   // 7
    driver(4'd15, 4'd15, 1'b0);   // 30
    driver(4'd8,  4'd8,  1'b0);   // 16
    driver(4'd9,  4'd2,  1'b1);   // 7
    driver(4'd5,  4'd5,  1'b1);   // 0
    driver(4'd2,  4'd9,  1'b1);   // -7 -> 11001
    driver(4'd0,  4'd15, 1'b1);   // -15 -> 10001
    $display("SCOREBOARD: PASS=%0d FAIL=%0d", sb_pass, sb_fail);
    $display("[TB tb_add_sub_4_directed] RESULT: %s (errors=%0d)", (sb_fail == 0) ? "TEST PASSED" : "TEST FAILED", sb_fail);
    $display("[TB tb_add_sub_4_directed] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
