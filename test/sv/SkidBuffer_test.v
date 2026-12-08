//==========================================================
// SkidBuffer_test
//==========================================================

`include "SkidBuffer.v"
`include "TestUtils.v"

//==========================================================
// Parameterized Test Suite
//==========================================================

module SkidBuffer_TestSuite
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

  logic [NBITS-1:0] dut_recv_data;
  logic             dut_recv_val;
  logic             dut_recv_rdy;

  logic [NBITS-1:0] dut_send_data;
  logic             dut_send_val;
  logic             dut_send_rdy;

  SkidBuffer #(NBITS) SkidBuffer_dut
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
    logic [NBITS-1:0] recv_data,
    logic             recv_val,
    logic             recv_rdy,

    logic [NBITS-1:0] send_data,
    logic             send_val,
    logic             send_rdy
  );

    if(!t.failed) begin

      dut_recv_data = recv_data;
      dut_recv_val  = recv_val;

      dut_send_rdy  = send_rdy;

      #8;
  
      if(t.n != 0) begin
        $display( "%3d : ",                        t.cycles                 );
        $display( "  recv_data = %h",              dut_recv_data            );
        $display( "  recv_val  = %b",              dut_recv_val             );
        $display( "  recv_rdy  = %b        (%b)",  dut_recv_rdy, recv_rdy   );
        $display( "  send_data = %h (%h)",         dut_send_data, send_data );
        $display( "  send_val  = %b        (%b)",  dut_send_val, send_val   );
        $display( "  send_rdy  = %b\n",            dut_send_rdy             );
      end

      `CHECK_EQ(dut_recv_rdy, recv_rdy);
      `CHECK_EQ(dut_send_val, send_val);

      `CHECK_EQ_HEX(dut_send_data, send_data);
      
      #2;

    end

  endtask

  //----------------------------------------------------------
  // Test Cases
  //----------------------------------------------------------

  task test_case_1_reset();
    t.test_case_begin( "test_case_1_reset" );

    //    recv_data   recv_val recv_rdy send_data   send_val send_rdy
    check('hffffffff, 0,       1,       'h00000000, 0,       1);

  endtask

  task test_case_2_simple();
    t.test_case_begin( "test_case_2_simple" );

    //    recv_data   recv_val recv_rdy send_data   send_val send_rdy
    check('hffffffff, 1,       1,       'h00000000, 0,       1);
    check('h00000000, 0,       1,       'hffffffff, 1,       1);
    check('h00000000, 0,       1,       'hffffffff, 0,       1);

  endtask

  task test_case_3_hold();
    t.test_case_begin( "test_case_3_hold" );

    //    recv_data   recv_val recv_rdy send_data   send_val send_rdy
    check('hffffffff, 1,       1,       'h00000000, 0,       1);
    check('h00000000, 0,       1,       'hffffffff, 1,       0);
    check('h00000000, 0,       1,       'hffffffff, 1,       0);
    check('h00000000, 0,       1,       'hffffffff, 1,       1);
    check('h00000000, 0,       1,       'hffffffff, 0,       0);

  endtask

  task test_case_4_buffer();
    t.test_case_begin( "test_case_4_buffer" );

    //    recv_data   recv_val recv_rdy send_data   send_val send_rdy
    check('haaaaaaaa, 1,       1,       'h00000000, 0,       0);
    check('hbbbbbbbb, 1,       1,       'haaaaaaaa, 1,       0);
    check('hcccccccc, 1,       0,       'haaaaaaaa, 1,       0);
    check('hcccccccc, 1,       0,       'haaaaaaaa, 1,       1);
    check('hcccccccc, 1,       1,       'hbbbbbbbb, 1,       1);
    check('h00000000, 0,       1,       'hcccccccc, 1,       1);
    check('h00000000, 0,       1,       'hcccccccc, 0,       1);

  endtask

  //----------------------------------------------------------
  // Test Suite
  //----------------------------------------------------------

  string test_suite_name;

  task run_test_suite( input int test_suite, input int test_case );
    if (( test_suite <= 0 ) || ( test_suite == TEST_SUITE )) begin
      $sformat( test_suite_name, "SkidBuffer(.NBITS(%0d))", NBITS );
      t.test_suite_begin( test_suite_name );

      if ((test_case <= 0) || (test_case == 1)) test_case_1_reset();
      if ((test_case <= 0) || (test_case == 2)) test_case_2_simple();
      if ((test_case <= 0) || (test_case == 3)) test_case_3_hold();
      if ((test_case <= 0) || (test_case == 4)) test_case_4_buffer();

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

  SkidBuffer_TestSuite
  #(
    .TEST_SUITE(1),
    .NBITS(32)
  )
  SkidBuffer_32b_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    SkidBuffer_32b_TestSuite.run_test_suite  (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule