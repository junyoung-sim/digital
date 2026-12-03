//==========================================================
// ClockDivider_test
//==========================================================

`include "ClockDivider.v"
`include "TestUtils.v"

//==========================================================
// Parameterized Test Suite
//==========================================================

module ClockDivider_TestSuite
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
  logic dut_clk_out;

  ClockDivider #(N) ClockDivider_dut
  (
    .clk     (clk),
    .rst     (rst | dut_rst),
    .clk_out (dut_clk_out)
  );

  //----------------------------------------------------------
  // Verification
  //----------------------------------------------------------

  task check
  (
    input logic reset,
    input logic clk_out
  );

    if(!t.failed) begin

      dut_rst = reset;

      #8;
  
      if(t.n != 0) begin
        $display("%3d : rst=%b clk_out=%b (%b)\n",
          t.cycles, dut_rst, dut_clk_out, clk_out);
      end

      `CHECK_EQ(dut_clk_out, clk_out);
      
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
      check(0, (counter++ >= N/2));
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
      check(reset, (counter++ >= N/2));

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
      $sformat( test_suite_name, "ClockDivider(.N(%0d))", N );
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

  ClockDivider_TestSuite
  #(
    .TEST_SUITE(1),
    .N(2)
  )
  ClockDivider2_TestSuite();

  ClockDivider_TestSuite
  #(
    .TEST_SUITE(2),
    .N(4)
  )
  ClockDivider4_TestSuite();

  ClockDivider_TestSuite
  #(
    .TEST_SUITE(3),
    .N(8)
  )
  ClockDivider8_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    ClockDivider2_TestSuite.run_test_suite (t.test_suite, t.test_case);
    ClockDivider4_TestSuite.run_test_suite (t.test_suite, t.test_case);
    ClockDivider8_TestSuite.run_test_suite (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule