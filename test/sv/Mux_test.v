//==========================================================
// Mux_test
//==========================================================

`include "Mux.v"
`include "TestUtils.v"

//==========================================================
// Parameterized Test Suite
//==========================================================

module Mux_TestSuite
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

  logic [SIZE-1:0][NBITS-1:0] dut_in;
  logic [$clog2(SIZE)-1:0]    dut_sel;
  logic [NBITS-1:0]           dut_out;

  Mux #(SIZE, NBITS) mux_dut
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
    logic [SIZE-1:0][NBITS-1:0] in,
    logic [$clog2(SIZE)-1:0]    sel,
    logic [NBITS-1:0]           out
  );

    if(!t.failed) begin

      dut_in  = in;
      dut_sel = sel;

      #8;
  
      if(t.n != 0) begin
        $write("%3d : { ", t.cycles);
        for(int i = 0; i < SIZE; i++) begin
          $write("%h ", dut_in[i]);
        end
        $write("} sel=%h out=%h (%h)\n", 
          dut_sel, dut_out, out);
      end

      `CHECK_EQ_HEX(dut_out, out);
      
      #2;

    end

  endtask

  //----------------------------------------------------------
  // Test Cases
  //----------------------------------------------------------

  logic [SIZE-1:0][NBITS-1:0] in;
  logic [$clog2(SIZE)-1:0]    sel;

  task test_case_1_random();
    t.test_case_begin( "test_case_1_random" );

    for(int i = 0; i < 10000; i++) begin
      
      for(int k = 0; k < SIZE; k++) begin
        in[k] = NBITS'($urandom(t.seed));
      end
      sel = ($clog2(SIZE))'($urandom(t.seed));

      check(in, sel, in[sel]);

    end

  endtask

  //----------------------------------------------------------
  // Test Suite
  //----------------------------------------------------------

  string test_suite_name;

  task run_test_suite( input int test_suite, input int test_case );
    if (( test_suite <= 0 ) || ( test_suite == TEST_SUITE )) begin
      $sformat( test_suite_name, "Mux(.SIZE(%0d).NBITS(%0d))", SIZE, NBITS );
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

  Mux_TestSuite
  #(
    .TEST_SUITE(1),
    .SIZE(2),
    .NBITS(8)
  )
  Mux2_8b_TestSuite();

  Mux_TestSuite
  #(
    .TEST_SUITE(2),
    .SIZE(4),
    .NBITS(8)
  )
  Mux4_8b_TestSuite();

  Mux_TestSuite
  #(
    .TEST_SUITE(3),
    .SIZE(8),
    .NBITS(8)
  )
  Mux8_8b_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    Mux2_8b_TestSuite.run_test_suite  (t.test_suite, t.test_case);
    Mux4_8b_TestSuite.run_test_suite  (t.test_suite, t.test_case);
    Mux8_8b_TestSuite.run_test_suite  (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule