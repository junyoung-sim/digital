//==========================================================
// Serializer_test
//==========================================================

`include "Serializer.v"
`include "TestUtils.v"

//==========================================================
// Parameterized Test Suite
//==========================================================

module Serializer_TestSuite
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

  logic [SIZE-1:0][NBITS-1:0] dut_recv_data;
  logic                       dut_recv_val;
  logic                       dut_recv_rdy;

  logic [NBITS-1:0]           dut_send_data;
  logic                       dut_send_val;
  logic                       dut_send_rdy;

  Serializer #(SIZE, NBITS) Serializer_dut
  (
    .clk       (clk),
    .rst       (rst),

    .recv_data (dut_recv_data),
    .recv_val  (dut_recv_val),
    .recv_rdy  (dut_recv_rdy),

    .send_data (dut_send_data),
    .send_val  (dut_send_val),
    .send_rdy  (dut_send_rdy)
  );

  //----------------------------------------------------------
  // Verification
  //----------------------------------------------------------

  task check
  (
    
  );

    if(!t.failed) begin

      

      #8;
  
      if(t.n != 0) begin
      end

      
      
      #2;

    end

  endtask

  //----------------------------------------------------------
  // Test Cases
  //----------------------------------------------------------

  

  task test_case_1_simple();
    t.test_case_begin( "test_case_1_simple" );

    

  endtask

  //----------------------------------------------------------
  // Test Suite
  //----------------------------------------------------------

  string test_suite_name;

  task run_test_suite( input int test_suite, input int test_case );
    if (( test_suite <= 0 ) || ( test_suite == TEST_SUITE )) begin
      $sformat( test_suite_name, "Serializer(.SIZE(%0d).NBITS(%0d))", SIZE, NBITS );
      t.test_suite_begin( test_suite_name );

      if ((test_case <= 0) || (test_case == 1)) test_case_1_simple();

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

  Serializer_TestSuite
  #(
    .TEST_SUITE(1),
    .SIZE(4),
    .NBITS(8)
  )
  Serializer_4x8b_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    Serializer_4x8b_TestSuite.run_test_suite  (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule