//==========================================================
// Demux_test
//==========================================================

`include "Demux.v"
`include "TestUtils.v"

//==========================================================
// Parameterized Test Suite
//==========================================================

module Demux_TestSuite
#(
  parameter TEST_SUITE,
  parameter SIZE,
  parameter NBITS
)();

  // verilator lint_off UNUSED
  logic clk;
  logic rst;
  // verilator lint_on UNUSED

  TestUtils t(.*);

  //----------------------------------------------------------
  // DUT
  //----------------------------------------------------------

  logic [NBITS-1:0]           dut_in;
  logic [$clog2(SIZE)-1:0]    dut_sel;
  logic [SIZE-1:0][NBITS-1:0] dut_out;

  Demux #(SIZE, NBITS) Demux_dut
  (
    .in  (dut_in),
    .sel (dut_sel),
    .out (dut_out)
  );

  //----------------------------------------------------------
  // Verification
  //----------------------------------------------------------

  task check
  (
    logic [NBITS-1:0]           in,
    logic [$clog2(SIZE)-1:0]    sel,
    logic [SIZE-1:0][NBITS-1:0] out
  );

    if(!t.failed) begin

      dut_in  = in;
      dut_sel = sel;

      #8;
  
      if(t.n != 0) begin
        $write("%3d : in=%h sel=%h out={ ",
          t.cycles, dut_in, dut_sel);
        for(int i = 0; i < SIZE; i++) begin
          $write("%h ", dut_out[i]);
        end
        $write("} ({ ");
        for(int i = 0; i < SIZE; i++) begin
          $write("%h ", out[i]);
        end
        $write("})\n");
      end

      for(int i = 0; i < SIZE; i++)
        `CHECK_EQ(dut_out[i], out[i]);
      
      #2;

    end

  endtask

  //----------------------------------------------------------
  // Test Cases
  //----------------------------------------------------------

  logic [NBITS-1:0]           in;
  logic [$clog2(SIZE)-1:0]    sel;
  logic [SIZE-1:0][NBITS-1:0] out;

  task test_case_1_random();
    t.test_case_begin( "test_case_1_random" );

    for(int n = 0; n < 10000; n++) begin
      in  = NBITS'($urandom(t.seed));
      sel = $clog2(SIZE)'($urandom(t.seed));

      for(int i = 0; i < SIZE; i++) begin
        out[i] = ((sel == $clog2(SIZE)'(i)) ? in : '0);
      end

      check(in, sel, out);
    end

  endtask

  //----------------------------------------------------------
  // Test Suite
  //----------------------------------------------------------

  string test_suite_name;

  task run_test_suite( input int test_suite, input int test_case );
    if (( test_suite <= 0 ) || ( test_suite == TEST_SUITE )) begin
      $sformat( test_suite_name, "Demux(.SIZE(%0d).NBITS(%0d))", SIZE, NBITS );
      t.test_suite_begin( test_suite_name );

      if ((test_case <= 0) || (test_case == 1)) test_case_1_random();

      t.test_suite_end();
    end
  endtask

endmodule

//==========================================================
// Top
//==========================================================

module Top();

  //----------------------------------------------------------
  // Setup
  //----------------------------------------------------------

  // verilator lint_off UNUSED
  logic clk;
  logic rst;
  // verilator lint_on UNUSED

  TestUtils t(.*);

  //----------------------------------------------------------
  // Parameterized Test Suites
  //----------------------------------------------------------

  Demux_TestSuite
  #(
    .TEST_SUITE(1),
    .SIZE(2),
    .NBITS(8)
  )
  Demux2_8b_TestSuite();

  Demux_TestSuite
  #(
    .TEST_SUITE(2),
    .SIZE(4),
    .NBITS(8)
  )
  Demux4_8b_TestSuite();

  Demux_TestSuite
  #(
    .TEST_SUITE(3),
    .SIZE(8),
    .NBITS(8)
  )
  Demux8_8b_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    Demux2_8b_TestSuite.run_test_suite  (t.test_suite, t.test_case);
    Demux4_8b_TestSuite.run_test_suite  (t.test_suite, t.test_case);
    Demux8_8b_TestSuite.run_test_suite  (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule