//==========================================================
// Register_test
//==========================================================

`include "Register.v"
`include "TestUtils.v"

//==========================================================
// Parameterized Test Suite
//==========================================================

module Register_TestSuite
#(
  parameter TEST_SUITE,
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

  logic             dut_rst;
  logic             dut_en;
  logic [NBITS-1:0] dut_d;
  logic [NBITS-1:0] dut_q;

  Register #(NBITS) Register_dut
  (
    .clk (clk),
    .rst (rst | dut_rst),
    .en  (dut_en),
    .d   (dut_d),
    .q   (dut_q)
  );

  //----------------------------------------------------------
  // Verification
  //----------------------------------------------------------

  task check
  (
    input logic             reset,
    input logic             en,
    input logic [NBITS-1:0] d,
    input logic [NBITS-1:0] q
  );

    if(!t.failed) begin

      dut_rst = reset;
      dut_en  = en;
      dut_d   = d;

      #8;
  
      if(t.n != 0) begin
        $display("%3d : rst=%b en=%b d=%h q=%h (%h)\n",
          t.cycles, dut_rst, dut_en, dut_d, dut_q, q);
      end

      `CHECK_EQ_HEX(dut_q, q);
      
      #2;

    end

  endtask

  //----------------------------------------------------------
  // Test Cases
  //----------------------------------------------------------

  logic             reset;
  logic             en;
  logic [NBITS-1:0] d;
  logic [NBITS-1:0] q;

  task test_case_1_simple();
    t.test_case_begin( "test_case_1_simple" );

    //    rst en d  q
    check( 0, 1, 1, 0 );
    check( 0, 1, 0, 1 );
    check( 0, 0, 1, 0 );
    check( 0, 0, 0, 0 );

  endtask

  task test_case_2_random();
    t.test_case_begin( "test_case_2_random" );

    q = 0;

    for(int i = 0; i < 10000; i++) begin

      reset = 1'($urandom(t.seed));
      en    = 1'($urandom(t.seed));
      d     = NBITS'($urandom(t.seed));

      check(reset, en, d, q);

      q = (reset ? 0 : (en ? d : q));

    end

  endtask

  //----------------------------------------------------------
  // Test Suite
  //----------------------------------------------------------

  string test_suite_name;

  task run_test_suite( input int test_suite, input int test_case );
    if (( test_suite <= 0 ) || ( test_suite == TEST_SUITE )) begin
      $sformat( test_suite_name, "Register(.NBITS(%0d))", NBITS );
      t.test_suite_begin( test_suite_name );

      if ((test_case <= 0) || (test_case == 1)) test_case_1_simple();
      if ((test_case <= 0) || (test_case == 2)) test_case_2_random();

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

  Register_TestSuite
  #(
    .TEST_SUITE(1),
    .NBITS(8)
  )
  Register_8b_TestSuite();

  Register_TestSuite
  #(
    .TEST_SUITE(2),
    .NBITS(16)
  )
  Register_16b_TestSuite();

  Register_TestSuite
  #(
    .TEST_SUITE(3),
    .NBITS(32)
  )
  Register_32b_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    Register_8b_TestSuite.run_test_suite  (t.test_suite, t.test_case);
    Register_16b_TestSuite.run_test_suite (t.test_suite, t.test_case);
    Register_32b_TestSuite.run_test_suite (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule