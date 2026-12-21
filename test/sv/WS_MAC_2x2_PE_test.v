//==========================================================
// WS_MAC_2x2_PE_test
//==========================================================

`include "WS_MAC_2x2.v"
`include "TestUtils.v"

//==========================================================
// Parameterized Test Suite
//==========================================================

module WS_MAC_2x2_PE_TestSuite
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

  logic                  dut_x_op_sel;
  logic [1:0]            dut_x_reg_en;
  logic                  dut_w_reg_en;
  
  logic [1:0][NBITS-1:0] dut_x_in;
  logic [NBITS-1:0]      dut_w_in;
  
  logic [1:0][NBITS-1:0] dut_x_out;
  logic [NBITS-1:0]      dut_xw_out;

  WS_MAC_2x2_PE #(NBITS) WS_MAC_2x2_PE_dut
  (
    .clk      (clk),
    .rst      (rst),
    .x_op_sel (dut_x_op_sel),
    .x_reg_en (dut_x_reg_en),
    .w_reg_en (dut_w_reg_en),
    .x_in     (dut_x_in),
    .w_in     (dut_w_in),
    .x_out    (dut_x_out),
    .xw_out   (dut_xw_out)
  );

  //----------------------------------------------------------
  // Verification
  //----------------------------------------------------------

  task check
  (
    logic                  x_op_sel,
    logic [1:0]            x_reg_en,
    logic                  w_reg_en,
    
    logic [1:0][NBITS-1:0] x_in,
    logic [NBITS-1:0]      w_in,
    
    logic [1:0][NBITS-1:0] x_out,
    logic [NBITS-1:0]      xw_out
  );

    if(!t.failed) begin

      dut_x_op_sel = x_op_sel;
      dut_x_reg_en = x_reg_en;
      dut_w_reg_en = w_reg_en;

      dut_x_in = x_in;
      dut_w_in = w_in;

      #8;
  
      if(t.n != 0) begin
        
        $write("%3d : x_op=%b x_reg={%b %b} w_reg=%b | ",
          t.cycles, dut_x_op_sel, dut_x_reg_en[1], dut_x_reg_en[0], dut_w_reg_en);
        
        $write("x_in={%b %b} w_in=%b | ",
          dut_x_in[1], dut_x_in[0], dut_w_in);
        
        $write("x_out={%b %b} (%b %b) xw_out=%b (%b) \n",
          dut_x_out[1], dut_x_out[0], x_out[1], x_out[0], dut_xw_out, xw_out);

      end

      `CHECK_EQ( dut_x_out[0], x_out[0]);
      `CHECK_EQ( dut_x_out[1], x_out[1]);
      `CHECK_EQ( dut_xw_out,   xw_out  );

      #2;

    end

  endtask

  //----------------------------------------------------------
  // Test Cases
  //----------------------------------------------------------

  task test_case_1_simple();
    t.test_case_begin( "test_case_1_simple" );

    //     x_op      x_reg     w_reg             x_in                  w_in                  x_out                xw_out
    check( 1'bx, {1'b0, 1'b1}, 1'b1, {8'b0000_0000, 8'b0000_0001}, 8'b0000_0001, {8'b0000_0000, 8'b0000_0000}, 8'bxxxx_xxxx );
    check( 1'b0, {1'b1, 1'b0}, 1'b0, {8'b0000_0010, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0001}, 8'b0000_0001 );
    check( 1'b1, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0010, 8'b0000_0001}, 8'b0000_0010 );

    check( 1'b0, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0010, 8'b0000_0001}, 8'b0000_0001 );
    check( 1'b1, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0010, 8'b0000_0001}, 8'b0000_0010 );
    check( 1'b0, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0010, 8'b0000_0001}, 8'b0000_0001 );
    check( 1'b1, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0010, 8'b0000_0001}, 8'b0000_0010 );

  endtask

  task test_case_2_weight_load();
    t.test_case_begin( "test_case_2_weight_load" );

    //     x_op      x_reg     w_reg             x_in                  w_in                  x_out                xw_out
    check( 1'bx, {1'b0, 1'b1}, 1'b1, {8'b0000_0000, 8'b0000_0001}, 8'b0000_0001, {8'b0000_0000, 8'b0000_0000}, 8'bxxxx_xxxx );
    check( 1'b0, {1'b0, 1'b0}, 1'b1, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0010, {8'b0000_0000, 8'b0000_0001}, 8'b0000_0001 );
    check( 1'b0, {1'b0, 1'b0}, 1'b1, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0100, {8'b0000_0000, 8'b0000_0001}, 8'b0000_0010 );
    check( 1'b0, {1'b0, 1'b0}, 1'b1, {8'b0000_0000, 8'b0000_0000}, 8'b0000_1000, {8'b0000_0000, 8'b0000_0001}, 8'b0000_0100 );

    check( 1'b0, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0001_0000, {8'b0000_0000, 8'b0000_0001}, 8'b0000_1000 );
    check( 1'b0, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0010_0000, {8'b0000_0000, 8'b0000_0001}, 8'b0000_1000 );
    check( 1'b0, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0100_0000, {8'b0000_0000, 8'b0000_0001}, 8'b0000_1000 );
    check( 1'b0, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b1000_0000, {8'b0000_0000, 8'b0000_0001}, 8'b0000_1000 );

    check( 1'b0, {1'b0, 1'b0}, 1'b1, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0001}, 8'b0000_1000 );
    check( 1'b0, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0001}, 8'b0000_0000 );
  
  endtask

  task test_case_3_x0_load();
    t.test_case_begin( "test_case_3_x0_load" );

    //     x_op      x_reg     w_reg             x_in                  w_in                  x_out                xw_out
    check( 1'bx, {1'b0, 1'b1}, 1'b0, {8'b0000_0000, 8'b0000_0001}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0000}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b0, 1'b1}, 1'b0, {8'b0000_0000, 8'b0000_0010}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0001}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b0, 1'b1}, 1'b0, {8'b0000_0000, 8'b0000_0100}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0010}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b0, 1'b1}, 1'b0, {8'b0000_0000, 8'b0000_1000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0100}, 8'bxxxx_xxxx );

    check( 1'bx, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0001_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_1000}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0010_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_1000}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0100_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_1000}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b1000_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_1000}, 8'bxxxx_xxxx );
    
    check( 1'bx, {1'b0, 1'b1}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_1000}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0000}, 8'bxxxx_xxxx );
    
  endtask

  task test_case_4_x1_load();
    t.test_case_begin( "test_case_4_x1_load" );

    //     x_op      x_reg     w_reg             x_in                  w_in                  x_out                xw_out
    check( 1'bx, {1'b1, 1'b0}, 1'b0, {8'b0000_0001, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0000}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b1, 1'b0}, 1'b0, {8'b0000_0010, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0001, 8'b0000_0000}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b1, 1'b0}, 1'b0, {8'b0000_0100, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0010, 8'b0000_0000}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b1, 1'b0}, 1'b0, {8'b0000_1000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0100, 8'b0000_0000}, 8'bxxxx_xxxx );

    check( 1'bx, {1'b0, 1'b0}, 1'b0, {8'b0001_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_1000, 8'b0000_0000}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b0, 1'b0}, 1'b0, {8'b0010_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_1000, 8'b0000_0000}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b0, 1'b0}, 1'b0, {8'b0100_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_1000, 8'b0000_0000}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b0, 1'b0}, 1'b0, {8'b1000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_1000, 8'b0000_0000}, 8'bxxxx_xxxx );

    check( 1'bx, {1'b1, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_1000, 8'b0000_0000}, 8'bxxxx_xxxx );
    check( 1'bx, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0000}, 8'bxxxx_xxxx );
    
  endtask
  
  task test_case_5_typical();
    t.test_case_begin( "test_case_5_typical" );

    //     x_op      x_reg     w_reg             x_in                  w_in                  x_out                xw_out
    check( 1'b0, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000 );
    check( 1'b0, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000 );
    check( 1'b0, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000 );

    check( 1'b0, {1'b0, 1'b0}, 1'b1, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0010, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000 ); // w  <= 2
    check( 1'b0, {1'b0, 1'b1}, 1'b0, {8'b0000_0000, 8'b0000_0010}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000 ); // x0 <= 2
    check( 1'b0, {1'b1, 1'b0}, 1'b0, {8'b0000_0100, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0000, 8'b0000_0010}, 8'b0000_0100 ); // x1 <= 4; x0 * w = 4
    check( 1'b1, {1'b0, 1'b0}, 1'b0, {8'b0000_0000, 8'b0000_0000}, 8'b0000_0000, {8'b0000_0100, 8'b0000_0010}, 8'b0000_1000 ); //          x1 * w = 8
    
  endtask

  //----------------------------------------------------------
  // Test Suite
  //----------------------------------------------------------

  string test_suite_name;

  task run_test_suite( input int test_suite, input int test_case );
    if (( test_suite <= 0 ) || ( test_suite == TEST_SUITE )) begin
      $sformat( test_suite_name, "WS_MAC_2x2_PE(.NBITS(%0d))", NBITS );
      t.test_suite_begin( test_suite_name );

      if ((test_case <= 0) || (test_case == 1)) test_case_1_simple();
      if ((test_case <= 0) || (test_case == 2)) test_case_2_weight_load();
      if ((test_case <= 0) || (test_case == 3)) test_case_3_x0_load();
      if ((test_case <= 0) || (test_case == 4)) test_case_4_x1_load();
      if ((test_case <= 0) || (test_case == 5)) test_case_5_typical();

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

  WS_MAC_2x2_PE_TestSuite
  #(
    .TEST_SUITE(1),
    .NBITS(8)
  )
  WS_MAC_2x2_PE_8b_TestSuite();

  //----------------------------------------------------------
  // main
  //----------------------------------------------------------

  initial begin
    t.test_bench_begin(`__FILE__);

    WS_MAC_2x2_PE_8b_TestSuite.run_test_suite (t.test_suite, t.test_case);

    t.test_bench_end();
  end

endmodule