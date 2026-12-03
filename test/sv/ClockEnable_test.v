//==========================================================
// ClockEnable_test
//==========================================================

`include "ClockEnable.v"
`include "TestUtils.v"

//==========================================================
// Parameterized Test Suite
//==========================================================

module ClockEnable_TestSuite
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

  logic dut_rst;
  logic dut_en;

  ClockEnable #(N) ClockEnable_dut
  (
    .clk (clk),
    .rst (rst | dut_rst),
    .en  (dut_en)
  );

  //----------------------------------------------------------
  // Verification
  //----------------------------------------------------------

  task check
  (
    input logic reset,
    input logic en
  );

    if(!t.failed) begin

      dut_rst = reset;

      #8;
  
      if(t.n != 0) begin
        $display("%3d : rst=%b en=%b (%b)\n",
          t.cycles, dut_rst, dut_en, en);
      end

      `CHECK_EQ(dut_en, en);
      
      #2;

    end

  endtask

  //----------------------------------------------------------
  // Test Cases
  //----------------------------------------------------------

  int cycles;
  int counter;

  logic reset;

  task test_case_1_simple();
    t.test_case_begin( "test_case_1_simple" );

    cycles  = 0;
    counter = 0;

    while(cycles++ < 10000) begin
      check(0, (counter++ == N-1));
      if(counter == N)
        counter = 0;
    end

  endtask

  task test_case_2_reset();
    t.test_case_begin( "test_case_2_reset" );

    cycles  = 0;
    counter = 0;

    while(cycles++ < 10000) begin
      reset = 1'($urandom(t.seed));
      check(reset, (counter++ == N-1));
      if(reset || (counter == N))
        counter = 0;
    end

  endtask

  //----------------------------------------------------------
  // Test Suite
  //----------------------------------------------------------

  string test_suite_name;

  task run_test_suite( input int test_suite, input int test_case );
    if (( test_suite <= 0 ) || ( test_suite == TEST_SUITE )) begin
      $sformat( test_suite_name, "ClockEnable(.N(%0d))", N );
      t.test_suite_begin( test_suite_name );

      if ((test_case <= 0) || (test_case == 1)) test_case_1_simple();
      if ((test_case <= 0) || (test_case == 2)) test_case_2_reset();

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

  ClockEnable_TestSuite
  #(
    .TEST_SUITE(1),
    .N(1)
  )
  ClockEnable1_TestSuite();

  ClockEnable_TestSuite
  #(
    .TEST_SUITE(2),
    .N(2)
  )
  ClockEnable2_TestSuite();

  ClockEnable_TestSuite
  #(
    .TEST_SUITE(3),
    .N(3)
  )
  ClockEnable3_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    ClockEnable1_TestSuite.run_test_suite (t.test_suite, t.test_case);
    ClockEnable2_TestSuite.run_test_suite (t.test_suite, t.test_case);
    ClockEnable3_TestSuite.run_test_suite (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule