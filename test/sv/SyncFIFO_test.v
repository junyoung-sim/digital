//==========================================================
// SyncFIFO_test
//==========================================================

`include "SyncFIFO.v"
`include "TestUtils.v"

//==========================================================
// Parameterized Test Suite
//==========================================================

module SyncFIFO_TestSuite
#(
  parameter TEST_SUITE,
  parameter DEPTH,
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

  logic             dut_wen;
  logic             dut_ren;
  logic [NBITS-1:0] dut_d;
  logic [NBITS-1:0] dut_q;
  logic             dut_full;
  logic             dut_empty;

  SyncFIFO #(NBITS) SyncFIFO_dut
  (
    .clk   (clk),
    .rst   (rst),
    .wen   (dut_wen),
    .ren   (dut_ren),
    .d     (dut_d),
    .q     (dut_q),
    .full  (dut_full),
    .empty (dut_empty)
  );

  //----------------------------------------------------------
  // Verification
  //----------------------------------------------------------

  task check
  (
    logic             wen,
    logic             ren,
    logic [NBITS-1:0] d,
    logic [NBITS-1:0] q,
    logic             full,
    logic             empty
  );

    if(!t.failed) begin

      dut_wen = wen;
      dut_ren = ren;
      dut_d   = d;

      #8;
  
      if(t.n != 0) begin
        $write("%3d : wen=%b ren=%b d=%h |",
          t.cycles, dut_wen, dut_ren, dut_d);
        $write("q=%h (%h) full=%b (%b) empty=%b (%b)\n",
          dut_q, q, dut_full, full, dut_empty, empty);
      end

      `CHECK_EQ(dut_q, q);
      
      `CHECK_EQ(dut_full, full);
      
      `CHECK_EQ(dut_empty, empty);
      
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
      $sformat( test_suite_name, "SyncFIFO(.DEPTH(%0d).NBITS(%0d))", DEPTH, NBITS );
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

  SyncFIFO_TestSuite
  #(
    .TEST_SUITE(1),
    .DEPTH(16),
    .NBITS(16)
  )
  SyncFIFO_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    SyncFIFO_TestSuite.run_test_suite (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule