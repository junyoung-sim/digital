//==========================================================
// Deserializer_test
//==========================================================

`include "Deserializer.v"
`include "TestUtils.v"

//==========================================================
// Parameterized Test Suite
//==========================================================

module Deserializer_TestSuite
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

  logic [NBITS-1:0]           dut_recv_data;
  logic                       dut_recv_val;
  logic                       dut_recv_rdy;

  logic [SIZE-1:0][NBITS-1:0] dut_send_data;
  logic                       dut_send_val;
  logic                       dut_send_rdy;

  Deserializer #(SIZE, NBITS) Deserializer_dut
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
    logic [NBITS-1:0]           recv_data,
    logic                       recv_val,
    logic                       recv_rdy,

    logic [SIZE-1:0][NBITS-1:0] send_data,
    logic                       send_val,
    logic                       send_rdy
  );

    if(!t.failed) begin

      dut_recv_data = recv_data;
      dut_recv_val  = recv_val;

      dut_send_rdy = send_rdy;

      #8;
  
      if(t.n != 0) begin
        $write("%3d : recv_data=%h recv_val=%b recv_rdy=%b (%b) | ",
          t.cycles, dut_recv_data, dut_recv_val, dut_recv_rdy, recv_rdy);
        $write("send_data={ ");
        for(int i = SIZE-1; i >= 0; i--) begin
          $write("%h ", dut_send_data[i]);
        end
        $write("} ({ ");
        for(int i = SIZE-1; i >= 0; i--) begin
          $write("%h ", send_data[i]);
        end
        $write("}) send_val=%b (%b) send_rdy=%b\n",
          dut_send_val, send_val, dut_send_rdy);
      end

      `CHECK_EQ( dut_recv_rdy,  recv_rdy  );

      for(int i = 0; i < SIZE; i++)
        `CHECK_EQ( dut_send_data[i], send_data[i] );
      
      `CHECK_EQ( dut_send_val,  send_val  );
      
      #2;

    end

  endtask

  //----------------------------------------------------------
  // Test Cases
  //----------------------------------------------------------

  logic [NBITS-1:0]           recv_data;
  logic                       recv_val;
  logic                       recv_rdy;

  logic [SIZE-1:0][NBITS-1:0] send_data;
  logic                       send_val;
  logic                       send_rdy;

  task test_case_1_simple();
    t.test_case_begin( "test_case_1_simple" );

    for(int i = 0; i < SIZE; i++) begin
      send_data[i] = '0;
    end

    for(int i = 0; i < SIZE; i++) begin
      recv_data = NBITS'(i);
      
      //     recv_data recv_val recv_rdy send_data send_val send_rdy
      check( recv_data,   1,       1,    send_data,       0,       'x    );

      send_data[i] = NBITS'(i);
    end

    //     recv_data recv_val recv_rdy send_data send_val send_rdy
    check(    'x,       0,       0,    send_data,   1,       1    );
    check(    'x,       0,       1,    send_data,   0,      'x    );

  endtask

  task test_case_2_random();
    t.test_case_begin( "test_case_2_random" );

    for(int i = 0; i < SIZE; i++) begin
      send_data[i] = '0;
    end

    for(int T = 0; T < 1000; T++) begin

      for(int i = 0; i < SIZE; i++) begin
        recv_data = NBITS'($urandom(t.seed));
        recv_val  = '0;

        while(!recv_val) begin
          recv_val = 1'($urandom(t.seed));

          //     recv_data  recv_val recv_rdy send_data send_val send_rdy
          check( recv_data, recv_val,   1,    send_data,   0,       'x    );

          send_data[i] = (recv_val ? recv_data : send_data[i]);
        end
      end

      send_rdy = '0;

      while(!send_rdy) begin
        send_rdy = 1'($urandom(t.seed));
        //     recv_data recv_val recv_rdy send_data send_val send_rdy
        check(    'x,       0,       0,    send_data,   1,    send_rdy );
      end

      //     recv_data recv_val recv_rdy send_data send_val send_rdy
      check(    'x,       0,       1,    send_data,   0,       'x    );
      check(    'x,       0,       1,    send_data,   0,       'x    );
      check(    'x,       0,       1,    send_data,   0,       'x    );

    end

  endtask

  //----------------------------------------------------------
  // Test Suite
  //----------------------------------------------------------

  string test_suite_name;

  task run_test_suite( input int test_suite, input int test_case );
    if (( test_suite <= 0 ) || ( test_suite == TEST_SUITE )) begin
      $sformat( test_suite_name, "Deserializer(.SIZE(%0d).NBITS(%0d))", SIZE, NBITS );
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

  Deserializer_TestSuite
  #(
    .TEST_SUITE(1),
    .SIZE(4),
    .NBITS(8)
  )
  Deserializer_4x8b_TestSuite();

  Deserializer_TestSuite
  #(
    .TEST_SUITE(2),
    .SIZE(8),
    .NBITS(8)
  )
  Deserializer_8x8b_TestSuite();

  Deserializer_TestSuite
  #(
    .TEST_SUITE(3),
    .SIZE(4),
    .NBITS(16)
  )
  Deserializer_4x16b_TestSuite();

  Deserializer_TestSuite
  #(
    .TEST_SUITE(4),
    .SIZE(8),
    .NBITS(16)
  )
  Deserializer_8x16b_TestSuite();

  Deserializer_TestSuite
  #(
    .TEST_SUITE(5),
    .SIZE(4),
    .NBITS(32)
  )
  Deserializer_4x32b_TestSuite();

  Deserializer_TestSuite
  #(
    .TEST_SUITE(6),
    .SIZE(8),
    .NBITS(32)
  )
  Deserializer_8x32b_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    Deserializer_4x8b_TestSuite.run_test_suite  (t.test_suite, t.test_case);
    Deserializer_8x8b_TestSuite.run_test_suite  (t.test_suite, t.test_case);
    Deserializer_4x16b_TestSuite.run_test_suite (t.test_suite, t.test_case);
    Deserializer_8x16b_TestSuite.run_test_suite (t.test_suite, t.test_case);
    Deserializer_4x32b_TestSuite.run_test_suite (t.test_suite, t.test_case);
    Deserializer_8x32b_TestSuite.run_test_suite (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule