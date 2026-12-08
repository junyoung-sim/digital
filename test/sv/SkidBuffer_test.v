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

  task test_case_5_claude();
    t.test_case_begin( "test_case_5_claude" );

    // --- Fill, then stream at full throughput ---
    //    recv_data   recv_val recv_rdy send_data   send_val send_rdy
    check('h11111111, 1,       1,       'h00000000, 0,       0);  //  0 accept into empty main
    check('h22222222, 1,       1,       'h11111111, 1,       1);  //  1 consume + accept
    check('h33333333, 1,       1,       'h22222222, 1,       1);  //  2
    check('h44444444, 1,       1,       'h33333333, 1,       1);  //  3

    // --- Skid capture, stall, and drain ---
    //    recv_data   recv_val recv_rdy send_data   send_val send_rdy
    check('h55555555, 1,       1,       'h44444444, 1,       0);  //  4 accept into skid
    check('h66666666, 1,       0,       'h44444444, 1,       0);  //  5 full, rdy low
    check('h66666666, 1,       0,       'h44444444, 1,       0);  //  6 stall holds
    check('h66666666, 1,       0,       'h44444444, 1,       1);  //  7 consume, rdy still low (registered)
    check('h66666666, 1,       1,       'h55555555, 1,       0);  //  8 skid moved to main, accept into skid
    check('h77777777, 0,       0,       'h55555555, 1,       0);  //  9 full, input invalid
    check('h77777777, 1,       0,       'h55555555, 1,       1);  // 10 consume, 7777 not accepted
    check('h77777777, 1,       1,       'h66666666, 1,       1);  // 11 consume + accept
    check('h00000000, 0,       1,       'h77777777, 1,       1);  // 12 consume, no new input -> empty

    // --- Idle, then single-entry hold ---
    //    recv_data   recv_val recv_rdy send_data   send_val send_rdy
    check('h00000000, 0,       1,       'h77777777, 0,       1);  // 13 empty, stale data
    check('h88888888, 1,       1,       'h77777777, 0,       0);  // 14 accept into empty main
    check('h00000000, 0,       1,       'h88888888, 1,       0);  // 15 hold, input invalid
    check('h00000000, 0,       1,       'h88888888, 1,       0);  // 16 hold
    check('h99999999, 1,       1,       'h88888888, 1,       0);  // 17 accept into skid
    check('haaaaaaaa, 1,       0,       'h88888888, 1,       0);  // 18 full, rdy low
    check('haaaaaaaa, 0,       0,       'h88888888, 1,       1);  // 19 consume, input invalid
    check('h00000000, 0,       1,       'h99999999, 1,       1);  // 20 consume last word -> empty

    // --- Empty buffer with send_rdy high ---
    //    recv_data   recv_val recv_rdy send_data   send_val send_rdy
    check('hbbbbbbbb, 1,       1,       'h99999999, 0,       1);  // 21 accept into empty main
    check('hcccccccc, 1,       1,       'hbbbbbbbb, 1,       1);  // 22 consume + accept
    check('hdddddddd, 1,       1,       'hcccccccc, 1,       0);  // 23 accept into skid
    check('heeeeeeee, 1,       0,       'hcccccccc, 1,       1);  // 24 consume, eeee not accepted
    check('heeeeeeee, 1,       1,       'hdddddddd, 1,       0);  // 25 accept into skid
    check('hffffffff, 1,       0,       'hdddddddd, 1,       1);  // 26 consume, ffff not accepted
    check('hffffffff, 1,       1,       'heeeeeeee, 1,       1);  // 27 consume + accept
    check('h00000000, 0,       1,       'hffffffff, 1,       0);  // 28 hold
    check('h00000000, 0,       1,       'hffffffff, 1,       1);  // 29 consume -> empty
    check('h00000000, 0,       1,       'hffffffff, 0,       0);  // 30 idle

    // --- Second stall/drain sequence ---
    //    recv_data   recv_val recv_rdy send_data   send_val send_rdy
    check('ha1a1a1a1, 1,       1,       'hffffffff, 0,       0);  // 31 accept into main
    check('ha2a2a2a2, 1,       1,       'ha1a1a1a1, 1,       0);  // 32 accept into skid
    check('ha3a3a3a3, 1,       0,       'ha1a1a1a1, 1,       0);  // 33 full
    check('ha3a3a3a3, 1,       0,       'ha1a1a1a1, 1,       1);  // 34 consume
    check('ha3a3a3a3, 1,       1,       'ha2a2a2a2, 1,       1);  // 35 consume + accept
    check('ha4a4a4a4, 1,       1,       'ha3a3a3a3, 1,       1);  // 36 streaming
    check('ha5a5a5a5, 1,       1,       'ha4a4a4a4, 1,       1);  // 37 streaming
    check('h00000000, 0,       1,       'ha5a5a5a5, 1,       1);  // 38 consume -> empty
    check('h00000000, 0,       1,       'ha5a5a5a5, 0,       1);  // 39 idle

    // --- Long stall in the full state ---
    //    recv_data   recv_val recv_rdy send_data   send_val send_rdy
    check('hb1b1b1b1, 1,       1,       'ha5a5a5a5, 0,       1);  // 40 accept into empty main (send_rdy=1, no consume)
    check('hb2b2b2b2, 1,       1,       'hb1b1b1b1, 1,       0);  // 41 accept into skid
    check('hb3b3b3b3, 1,       0,       'hb1b1b1b1, 1,       0);  // 42 full
    check('hb3b3b3b3, 1,       0,       'hb1b1b1b1, 1,       0);  // 43 stall
    check('hb3b3b3b3, 1,       0,       'hb1b1b1b1, 1,       0);  // 44 stall
    check('hb3b3b3b3, 1,       0,       'hb1b1b1b1, 1,       1);  // 45 consume
    check('hb3b3b3b3, 1,       1,       'hb2b2b2b2, 1,       0);  // 46 accept into skid
    check('hb4b4b4b4, 1,       0,       'hb2b2b2b2, 1,       1);  // 47 consume, b4 not accepted
    check('hb4b4b4b4, 1,       1,       'hb3b3b3b3, 1,       1);  // 48 consume + accept
    check('hc1c1c1c1, 1,       1,       'hb4b4b4b4, 1,       1);  // 49 streaming
    check('h00000000, 0,       1,       'hc1c1c1c1, 1,       1);  // 50 consume -> empty

    // --- Drain to idle ---
    //    recv_data   recv_val recv_rdy send_data   send_val send_rdy
    check('h00000000, 0,       1,       'hc1c1c1c1, 0,       1);  // 51
    check('h00000000, 0,       1,       'hc1c1c1c1, 0,       0);  // 52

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
      if ((test_case <= 0) || (test_case == 5)) test_case_5_claude();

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