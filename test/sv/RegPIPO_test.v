`include "Reg.v"
`include "TestUtils.v"

module Top();

  // verilator lint_off UNUSED
  logic clk;
  logic rst;
  // verilator lint_on UNUSED

  TestUtils t
  (
    .*
  );

  //==========================================================
  // DUT
  //==========================================================

  logic        dut_reset;
  logic        dut_en;
  logic [31:0] dut_d;
  logic [31:0] dut_q;

  RegPIPO #(32) regpipo_dut
  (
    .clk (clk),
    .rst (dut_reset),
    .en  (dut_en),
    .d   (dut_d),
    .q   (dut_q)
  );

  //==========================================================
  // Verification
  //==========================================================

  task check
  (
    logic        reset,
    logic        en,
    logic [31:0] d,
    logic [31:0] q
  );

    if(!t.failed) begin
      #8;
    
      dut_reset = reset;
      dut_en    = en;
      dut_d     = d;
  
      if(t.n != 0) begin
        $display("%3d : rst=%b en=%b d=%h q=%h (q=%h)\n",
          t.cycles, dut_reset, dut_en, dut_d, dut_q, q);
      end

      `CHECK_EQ_HEX(dut_q, q);
      
      #2;
    end

  endtask

  //==========================================================
  // Test Cases
  //==========================================================

  `include "RegPIPO_test_cases.v"

  //==========================================================
  // Main
  //==========================================================

  initial begin
    t.test_bench_begin(`__FILE__);

    if((t.n <= 0) || (t.n == 1)) test_case_1_random();

    t.test_bench_end();
  end

endmodule
