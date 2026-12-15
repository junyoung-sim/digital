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
  parameter NBITS,
  parameter PTR_WIDTH = $clog2(DEPTH) + 1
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
        $write("%3d : wen=%b ren=%b d=%h | ",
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

  logic             wen;
  logic             ren;
  logic [NBITS-1:0] d;
  logic [NBITS-1:0] q;
  logic             full;
  logic             empty;

  int fifo [DEPTH];

  int wptr; bit wptr_msb;
  int rptr; bit rptr_msb;

  int depth;

  task test_case_1_simple_rw_ptr_step();
    t.test_case_begin( "test_case_1_simple_rw_ptr_step" );

    //    wen ren  d   q  full empty
    check( 1,  0, 'x, 'x,  0,   1 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 1,  0, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  1,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   0 );
    check( 0,  1, 'x, 'x,  0,   1 );
    check( 0,  1, 'x, 'x,  0,   1 );
    check( 0,  1, 'x, 'x,  0,   1 );

  endtask

  task test_case_2_random_rw_ptr_step();
    t.test_case_begin( "test_case_2_random_rw_ptr_step" );

    full  = 1'b0;
    empty = 1'b1;
    depth = 0;

    for(int i = 0; i < 10000; i++) begin

      wen = 1'($urandom(t.seed));
      ren = 1'($urandom(t.seed));

      check(wen, ren, 'x, 'x, full, empty);

      depth += (wen & ~full);
      depth -= (ren & ~empty);

      full  = 1'(depth == DEPTH);
      empty = 1'(depth == 0);

    end

  endtask

  task test_case_3_simple_rw();
    t.test_case_begin( "test_case_3_simple_rw" );

    for(int i = 0; i < DEPTH; i++)
      check(1, 0, i, 0, 0, (i == 0));
    
    check( 0, 0, 'x, 0, 1, 0 );

    for(int i = 0; i < DEPTH; i++)
      check( 0, 1, 'x, i, (i == 0), 0 );
    
    check( 0,  0, 'x, 0,  0, 1 );

  endtask

  task test_case_4_random_rw();
    t.test_case_begin( "test_case_4_random_rw" );

    full  = 1'b0;
    empty = 1'b1;

    wptr = 0; wptr_msb = 0;
    rptr = 0; rptr_msb = 0;

    for(int i = 0; i < 10000; i++) begin

      wen = 1'($urandom(t.seed));
      ren = 1'($urandom(t.seed));
      
      d = NBITS'($urandom(t.seed));
      q = ((ren && !empty) ? NBITS'(fifo[rptr]) : '0);
      
      check(wen, ren, d, q, full, empty);

      if(wen && !full)
        fifo[wptr] = d;

      wptr += (wen && !full);
      rptr += (ren && !empty);

      if(wptr == DEPTH) begin wptr = 0; wptr_msb = !wptr_msb; end
      if(rptr == DEPTH) begin rptr = 0; rptr_msb = !rptr_msb; end

      full  = ((wptr == rptr) && (wptr_msb != rptr_msb));
      empty = ((wptr == rptr) && (wptr_msb == rptr_msb));

    end

  endtask

  //----------------------------------------------------------
  // Test Suite
  //----------------------------------------------------------

  string test_suite_name;

  task run_test_suite( input int test_suite, input int test_case );
    if (( test_suite <= 0 ) || ( test_suite == TEST_SUITE )) begin
      $sformat( test_suite_name, "SyncFIFO(.DEPTH(%0d).NBITS(%0d))", DEPTH, NBITS );
      t.test_suite_begin( test_suite_name );

      if ((test_case <= 0) || (test_case == 1)) test_case_1_simple_rw_ptr_step();
      if ((test_case <= 0) || (test_case == 2)) test_case_2_random_rw_ptr_step();
      if ((test_case <= 0) || (test_case == 3)) test_case_3_simple_rw();
      if ((test_case <= 0) || (test_case == 4)) test_case_4_random_rw();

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