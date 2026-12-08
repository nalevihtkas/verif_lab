// ============================================================================
// tb_add_sub_file_io.v  --  FILE I/O TESTCASE
//   Input : ../vectors/add_sub_vectors.txt loaded with $readmemb (+VEC=<file> to change).
//           Each 14-bit word = {mode, a[3:0], b[3:0], expected[4:0]}
//   Output: add_sub_results.log written with $fopen / $fdisplay
// ============================================================================
`timescale 1ns/1ps
module tb_add_sub_file_io;
  reg  [3:0]  a, b;
  reg         mode;
  wire [4:0]  y;
  reg  [13:0] vec_mem [0:31];          // up to 32 vectors
  reg  [4:0]  expected;
  integer     i, n, out_fd, errors;
  reg [8*128:1] vec_file;

  add_sub_4 dut (.a(a), .b(b), .mode(mode), .y(y));

  initial begin
    errors = 0;  n = 0;
    $display("=========================================================");
    $display("TB: tb_add_sub_file_io  --  FILE I/O TESTCASE ($readmemb)");
    $display("=========================================================");
    for (i = 0; i < 32; i = i + 1) vec_mem[i] = 14'bx;
    if (!$value$plusargs("VEC=%s", vec_file)) vec_file = "../vectors/add_sub_vectors.txt";
    $readmemb(vec_file, vec_mem);
    out_fd = $fopen("add_sub_results.log", "w");
    $fdisplay(out_fd, "mode a    b    expected actual result");

    for (i = 0; i < 32; i = i + 1) begin
      if (vec_mem[i][0] !== 1'bx) begin            // stop at unused entries
        {mode, a, b, expected} = vec_mem[i];
        #5;
        n = n + 1;
        if (y !== expected) errors = errors + 1;
        $fdisplay(out_fd, "%b    %b %b %b    %b  %s",
                  mode, a, b, expected, y, (y === expected) ? "PASS" : "FAIL");
        $display("Vector %0d: mode=%b a=%b b=%b expected=%b actual=%b %s",
                 i, mode, a, b, expected, y, (y === expected) ? "PASS" : "FAIL");
      end
    end
    $fclose(out_fd);
    $display("Vectors applied = %0d, mismatches = %0d, results written to add_sub_results.log", n, errors);
    if (n == 0) begin errors = 1; $display("ERROR: no vectors loaded - check the vector file path"); end
    $display("[TB tb_add_sub_file_io] RESULT: %s (errors=%0d)", (errors == 0) ? "TEST PASSED" : "TEST FAILED", errors);
    $display("[TB tb_add_sub_file_io] TESTCASE COMPLETED at time %0t", $time);
    $finish;
  end
endmodule
