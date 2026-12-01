//==========================================================
// ClockDiv_test
//==========================================================

`include "ClockDiv.v"
`include "TestUtils.v"

//==========================================================
// Parameterized Test Suite
//==========================================================

module ClockDiv_TestSuite
#(
  parameter TEST_SUITE,
  parameter N
)();

  // verilator lint_off UNUSED
  logic clk;
  logic rst;
  // verilator lint_on UNUSED

  TestUtils t(.*);

  //----------------------------------------------------------
  // DUT
  //----------------------------------------------------------

  

  //----------------------------------------------------------
  // Verification
  //----------------------------------------------------------

  task check
  (
    
  );

    if(!t.failed) begin

      

      #8;
  
      if(t.n != 0) begin
        $display("%3d : \n",
          t.cycles);
      end

      `CHECK_EQ_HEX();
      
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
      $sformat( test_suite_name, "ClockDiv(.N(%0d))", N );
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

  ClockDiv_TestSuite
  #(
    .TEST_SUITE(1),
    .N(2)
  )
  ClockDiv2_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    ClockDiv2_TestSuite.run_test_suite  (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule