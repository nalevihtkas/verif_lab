// ============================================================================
// tb_add_sub_file_scan.v  --  FILE-SCAN TESTCASE ($fscanf)
//   Reads ../vectors/test_inputs.txt line by line (+SCAN=<file> to change).
//   File format: one header line, then  a,b,mode,expected_y  in binary,
//   e.g.  0010,0100,1,11110
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_file_scan;
  reg  [3:0] a, b;
  reg        mode;
  wire [4:0] y;
  reg  [3:0] fa, fb;
  reg        fm;
  reg  [4:0] fexp;
  reg  [8*128:1] scan_file;
  reg  [8*80:1]  header;
  integer    fd, rv, line, errors;

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  initial begin
    errors = 0;  line = 0;
    $display("=========================================================");
    $display("TB: tb_add_sub_file_scan  --  FILE-SCAN TESTCASE ($fscanf)");
    $display("=========================================================");
    if (!$value$plusargs("SCAN=%s", scan_file)) scan_file = "../vectors/test_inputs.txt";
    fd = $fopen(scan_file, "r");
    if (fd == 0) begin
      $display("ERROR: cannot open %0s", scan_file);
      $display("[TB tb_add_sub_file_scan] RESULT: TEST FAILED (errors=1)");
      $finish;
    end
    rv = $fgets(header, fd);                       // skip the header line

    while (!$feof(fd)) begin
      rv = $fscanf(fd, "%b,%b,%b,%b\n", fa, fb, fm, fexp);
      if (rv == 4) begin
        line = line + 1;
        a = fa;  b = fb;  mode = fm;
        #5;
        if (y === fexp)
          $display("PASS  line %0d: a=%b b=%b mode=%b -> y=%b", line, a, b, mode, y);
        else begin
          errors = errors + 1;
          $display("ERROR line %0d: a=%b b=%b mode=%b -> y=%b expected=%b", line, a, b, mode, y, fexp);
        end
      end
    end
    $fclose(fd);
    if (line == 0) begin errors = 1; $display("ERROR: no vectors read"); end
    $display("Vectors read = %0d, mismatches = %0d", line, errors);
    $display("[TB tb_add_sub_file_scan] RESULT: %s (errors=%0d)", (errors == 0) ? "TEST PASSED" : "TEST FAILED", errors);
    $display("[TB tb_add_sub_file_scan] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
