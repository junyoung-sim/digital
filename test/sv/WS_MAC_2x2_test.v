//==========================================================
// WS_MAC_2x2_test
//==========================================================

`include "WS_MAC_2x2.v"
`include "TestUtils.v"

//==========================================================
// Parameterized Test Suite
//==========================================================

module WS_MAC_2x2_TestSuite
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

  logic [3:0][NBITS-1:0] dut_x;
  logic [3:0][NBITS-1:0] dut_w;
  logic [3:0][NBITS-1:0] dut_xw;

  logic                  dut_x_recv_val;
  logic                  dut_x_recv_rdy;
  logic                  dut_w_recv_val;
  logic                  dut_w_recv_rdy;

  logic                  dut_xw_send_val;
  logic                  dut_xw_send_rdy;

  WS_MAC_2x2 #(NBITS) WS_MAC_2x2
  (
    .clk         (clk),
    .rst         (rst),
    .x           (dut_x),
    .w           (dut_w),
    .xw          (dut_xw),
    .x_recv_val  (dut_x_recv_val),
    .x_recv_rdy  (dut_x_recv_rdy),
    .w_recv_val  (dut_w_recv_val),
    .w_recv_rdy  (dut_w_recv_rdy),
    .xw_send_val (dut_xw_send_val),
    .xw_send_rdy (dut_xw_send_rdy)
  );

  //----------------------------------------------------------
  // Verification
  //----------------------------------------------------------

  task check
  (
    logic [3:0][NBITS-1:0] x,
    logic [3:0][NBITS-1:0] w,
    logic [3:0][NBITS-1:0] xw,

    logic                  x_recv_val,
    logic                  x_recv_rdy,
    logic                  w_recv_val,
    logic                  w_recv_rdy,

    logic                  xw_send_val,
    logic                  xw_send_rdy
  );

    if(!t.failed) begin

      dut_x = x;
      dut_w = w;

      dut_x_recv_val  = x_recv_val;
      dut_w_recv_val  = w_recv_val;
      dut_xw_send_rdy = xw_send_rdy;

      #8;
  
      if(t.n != 0) begin
        
        $write("%3d : x=[[%h %h]  w=[[%h %h]  xw=[[%h %h]  (%h %h)\n",
          t.cycles, dut_x[0], dut_x[1], dut_w[0], dut_w[1], dut_xw[0], dut_xw[1], xw[0], xw[1]);
        $write("         [%h %h]]    [%h %h]]     [%h %h]] (%h %h)\n\n",
                    dut_x[2], dut_x[3], dut_w[2], dut_w[3], dut_xw[2], dut_xw[3], xw[2], xw[3]);
        $write("      x_recv_val=%b x_recv_rdy=%b (%b) w_recv_val=%b w_recv_rdy=%b (%b) | ",
          dut_x_recv_val, dut_x_recv_rdy, x_recv_rdy, dut_w_recv_val, dut_w_recv_rdy, w_recv_rdy);
        $write(" xw_send_val=%b (%b) xw_send_rdy=%b\n\n",
          dut_xw_send_val, xw_send_val, dut_xw_send_rdy);

      end

      for(int i = 0; i <= 3; i++) begin
        `CHECK_EQ(dut_xw[i], xw[i]);
      end

      `CHECK_EQ(dut_x_recv_rdy,  x_recv_rdy);
      `CHECK_EQ(dut_w_recv_rdy,  w_recv_rdy);
      `CHECK_EQ(dut_xw_send_val, xw_send_val);

      #2;

    end

  endtask

  //----------------------------------------------------------
  // Test Cases
  //----------------------------------------------------------

  logic [3:0][NBITS-1:0] x;
  logic [3:0][NBITS-1:0] w;
  logic [3:0][NBITS-1:0] xw;

  logic                  x_recv_val;
  logic                  x_recv_rdy;
  logic                  w_recv_val;
  logic                  w_recv_rdy;

  logic                  xw_send_val;
  logic                  xw_send_rdy;

  task test_case_1_simple();
    t.test_case_begin( "test_case_1_simple" );

    check(
      //            x                             w                            xw
      {8'h01, 8'h01, 8'h01, 8'h01}, {8'h02, 8'h02, 8'h02, 8'h02}, {8'h00, 8'h00, 8'h00, 8'h00},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b1,      1'b1,      1'b1,      1'b1,      1'b0,       1'b0
    );
    check(
      //            x                             w                            xw
      {8'h00, 8'h00, 8'h00, 8'h00}, {8'h00, 8'h00, 8'h00, 8'h00}, {8'h00, 8'h00, 8'h00, 8'h00},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b0,      1'b0,      1'b0,      1'b0,      1'b0,       1'b0
    );
    check(
      //            x                             w                            xw
      {8'h00, 8'h00, 8'h00, 8'h00}, {8'h00, 8'h00, 8'h00, 8'h00}, {8'h04, 8'h00, 8'h00, 8'h04},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b0,      1'b0,      1'b0,      1'b0,      1'b0,       1'b0
    );
    check(
      //            x                             w                            xw
      {8'h00, 8'h00, 8'h00, 8'h00}, {8'h00, 8'h00, 8'h00, 8'h00}, {8'h04, 8'h04, 8'h04, 8'h04},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b0,      1'b1,      1'b0,      1'b1,      1'b1,       1'b1
    );

    check(
      //            x                             w                            xw
      {8'h00, 8'h00, 8'h00, 8'h00}, {8'h00, 8'h00, 8'h00, 8'h00}, {8'h04, 8'h04, 8'h04, 8'h04},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b0,      1'b1,      1'b0,      1'b1,      1'b0,       1'b0
    );

  endtask

  task test_case_2_back_to_back();
    t.test_case_begin( "test_case_2_back_to_back" );

    check(
      //            x                             w                            xw
      {8'h01, 8'h01, 8'h01, 8'h01}, {8'h02, 8'h02, 8'h02, 8'h02}, {8'h00, 8'h00, 8'h00, 8'h00},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b1,      1'b1,      1'b1,      1'b1,      1'b0,       1'b0
    );
    check(
      //            x                             w                            xw
      {8'h00, 8'h00, 8'h00, 8'h00}, {8'h00, 8'h00, 8'h00, 8'h00}, {8'h00, 8'h00, 8'h00, 8'h00},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b0,      1'b0,      1'b0,      1'b0,      1'b0,       1'b0
    );
    check(
      //            x                             w                            xw
      {8'h00, 8'h00, 8'h00, 8'h00}, {8'h00, 8'h00, 8'h00, 8'h00}, {8'h04, 8'h00, 8'h00, 8'h04},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b0,      1'b0,      1'b0,      1'b0,      1'b0,       1'b0
    );
    check(
      //            x                             w                            xw
      {8'h02, 8'h02, 8'h02, 8'h02}, {8'h00, 8'h00, 8'h00, 8'h00}, {8'h04, 8'h04, 8'h04, 8'h04},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b1,      1'b1,      1'b0,      1'b1,      1'b1,       1'b1
    );


    check(
      //            x                             w                            xw
      {8'h00, 8'h00, 8'h00, 8'h00}, {8'h00, 8'h00, 8'h00, 8'h00}, {8'h04, 8'h04, 8'h04, 8'h04},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b0,      1'b0,      1'b0,      1'b0,      1'b0,       1'b0
    );
    check(
      //            x                             w                            xw
      {8'h00, 8'h00, 8'h00, 8'h00}, {8'h00, 8'h00, 8'h00, 8'h00}, {8'h08, 8'h04, 8'h04, 8'h08},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b0,      1'b0,      1'b0,      1'b0,      1'b0,       1'b0
    );
    check(
      //            x                             w                            xw
      {8'h00, 8'h00, 8'h00, 8'h00}, {8'h00, 8'h00, 8'h00, 8'h00}, {8'h08, 8'h08, 8'h08, 8'h08},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b0,      1'b1,      1'b0,      1'b1,      1'b1,       1'b1
    );

    check(
      //            x                             w                            xw
      {8'h00, 8'h00, 8'h00, 8'h00}, {8'h00, 8'h00, 8'h00, 8'h00}, {8'h08, 8'h08, 8'h08, 8'h08},
      // x_recv_val x_recv_rdy w_recv_val w_recv_rdy xw_send_val xw_send_rdy
            1'b0,      1'b1,      1'b0,      1'b1,      1'b0,       1'b0
    );

  endtask

  //----------------------------------------------------------
  // Test Suite
  //----------------------------------------------------------

  string test_suite_name;

  task run_test_suite( input int test_suite, input int test_case );
    if (( test_suite <= 0 ) || ( test_suite == TEST_SUITE )) begin
      $sformat( test_suite_name, "WS_MAC_2x2(.NBITS(%0d))", NBITS );
      t.test_suite_begin( test_suite_name );

      if ((test_case <= 0) || (test_case == 1)) test_case_1_simple();
      if ((test_case <= 0) || (test_case == 2)) test_case_2_back_to_back();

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

  WS_MAC_2x2_TestSuite
  #(
    .TEST_SUITE(1),
    .NBITS(8)
  )
  WS_MAC_2x2_8b_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    WS_MAC_2x2_8b_TestSuite.run_test_suite (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule