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
    logic [SIZE-1:0][NBITS-1:0] recv_data,
    logic                       recv_val,
    logic                       recv_rdy,

    logic [NBITS-1:0]           send_data,
    logic                       send_val,
    logic                       send_rdy
  );

    if(!t.failed) begin

      dut_recv_data = recv_data;
      dut_recv_val  = recv_val;

      dut_send_rdy = send_rdy;

      #8;
  
      if(t.n != 0) begin
        $write("%3d : recv_data={ ", t.cycles);
        for(int i = SIZE-1; i >= 0; i--) begin
          $write("%h ", recv_data[i]);
        end
        $write("} recv_val=%b recv_rdy=%b (%b) | ",
          dut_recv_val, dut_recv_rdy, recv_rdy);
        $write("send_data=%h (%h) send_val=%b (%b) send_rdy=%b\n",
          dut_send_data, send_data, dut_send_val, send_val, dut_send_rdy);
      end

      `CHECK_EQ( dut_recv_rdy,  recv_rdy  );
      `CHECK_EQ( dut_send_data, send_data );
      `CHECK_EQ( dut_send_val,  send_val  );
      
      #2;

    end

  endtask

  //----------------------------------------------------------
  // Test Cases
  //----------------------------------------------------------

  logic [SIZE-1:0][NBITS-1:0] recv_data;
  logic                       recv_val;
  logic                       recv_rdy;

  logic [NBITS-1:0]           send_data;
  logic                       send_val;
  logic                       send_rdy;

  task test_case_1_simple();
    t.test_case_begin( "test_case_1_simple" );

    for(int i = 0; i < SIZE; i++) begin
      recv_data[i] = NBITS'(i);
    end

    //     recv_data recv_val recv_rdy send_data send_val send_rdy
    check( recv_data,   1,       1,       '0,       0,       1     );
    
    for(int i = 0; i < SIZE; i++) begin
      //     recv_data recv_val recv_rdy send_data send_val send_rdy
      check(    '0,       0,       0,    NBITS'(i),   1,       1     );
    end

    //     recv_data recv_val recv_rdy send_data send_val send_rdy
    check(    '0,       0,       1,       '0,       0,       1     );

  endtask

  int c = 0;
  task test_case_2_random();
    t.test_case_begin( "test_case_2_random" );

    for(int T = 0; T < 1000; T++) begin

      c = 0;

      for(int i = 0; i < SIZE; i++) begin
        recv_data[i] = NBITS'($urandom(t.seed));
      end

      recv_val = '0;
      while(!recv_val) begin
        recv_val = 1'($urandom(t.seed));
        //     recv_data  recv_val recv_rdy send_data send_val send_rdy
        check( recv_data, recv_val,   1,       'x,       0,       'x    );
      end

      send_rdy = '0;
      while(c < SIZE) begin
        send_rdy  = 1'($urandom(t.seed));
        send_data = recv_data[c];
        //     recv_data  recv_val recv_rdy send_data send_val send_rdy
        check(    'x,        0,       0,    send_data,   1,    send_rdy );
        c += send_rdy;
      end

      //     recv_data recv_val recv_rdy send_data send_val send_rdy
      check(    'x,       0,       1,       'x,       0,       'x    );
      check(    'x,       0,       1,       'x,       0,       'x    );
      check(    'x,       0,       1,       'x,       0,       'x    );

    end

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

  Serializer_TestSuite
  #(
    .TEST_SUITE(1),
    .SIZE(4),
    .NBITS(8)
  )
  Serializer_4x8b_TestSuite();

  Serializer_TestSuite
  #(
    .TEST_SUITE(2),
    .SIZE(8),
    .NBITS(8)
  )
  Serializer_8x8b_TestSuite();

  Serializer_TestSuite
  #(
    .TEST_SUITE(3),
    .SIZE(4),
    .NBITS(16)
  )
  Serializer_4x16b_TestSuite();

  Serializer_TestSuite
  #(
    .TEST_SUITE(4),
    .SIZE(8),
    .NBITS(16)
  )
  Serializer_8x16b_TestSuite();

  Serializer_TestSuite
  #(
    .TEST_SUITE(5),
    .SIZE(4),
    .NBITS(32)
  )
  Serializer_4x32b_TestSuite();

  Serializer_TestSuite
  #(
    .TEST_SUITE(6),
    .SIZE(8),
    .NBITS(32)
  )
  Serializer_8x32b_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    Serializer_4x8b_TestSuite.run_test_suite  (t.test_suite, t.test_case);
    Serializer_8x8b_TestSuite.run_test_suite  (t.test_suite, t.test_case);
    Serializer_4x16b_TestSuite.run_test_suite (t.test_suite, t.test_case);
    Serializer_8x16b_TestSuite.run_test_suite (t.test_suite, t.test_case);
    Serializer_4x32b_TestSuite.run_test_suite (t.test_suite, t.test_case);
    Serializer_8x32b_TestSuite.run_test_suite (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule