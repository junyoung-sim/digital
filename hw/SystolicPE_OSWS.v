`ifndef SYSTOLICPE_OSWS_V
`define SYSTOLICPE_OSWS_V

//==========================================================
// Systolic Array Processing Element (Hybrid OS-WS)
//==========================================================

`include "Mux.v"
`include "Adder.v"
`include "Register.v"
`include "Multiplier.v"

module SystolicPE_OSWS
#(
  parameter NBITS = 8
)(
  input  logic             clk,
  input  logic             rst,

  // Data

  input  logic [NBITS-1:0] in_north,
  input  logic [NBITS-1:0] in_west,
  output logic [NBITS-1:0] out_east,
  output logic [NBITS-1:0] out_south,

  // Control

  input  logic             w_op_sel,
  input  logic             acc_op_sel,
  input  logic [1:0]       out_south_op_sel,

  input  logic             ws_reg_en,
  input  logic             os_reg_en,
  input  logic             out_east_reg_en,
  input  logic             out_south_reg_en
);

  localparam OS = 0;
  localparam WS = 1;

  // Weight Selection

  logic [NBITS-1:0]      ws;       // weight stationary
  logic [NBITS-1:0]      w_op;     // weight operand (selected)
  logic [1:0][NBITS-1:0] w_mux_in; // weight mux inputs

  assign w_mux_in[OS] = in_north;
  assign w_mux_in[WS] = ws;

  Register #(NBITS) ws_reg
  (
    .clk (clk),
    .rst (rst),
    .en  (ws_reg_en),
    .d   (in_north),
    .q   (ws)
  );

  Mux #(2, NBITS) w_mux
  (
    .in  (w_mux_in),
    .sel (w_op_sel),
    .out (w_op)
  );

  // Multiplier 

  logic [NBITS-1:0] prod;

  Multiplier #(NBITS) mul
  (
    .op0  (in_west),
    .op1  (w_op),
    .prod (prod)
  );

  // Accumulator

  logic [NBITS-1:0]      os;         // output stationary
  logic [NBITS-1:0]      ps_in;      // partial sum input
  logic [NBITS-1:0]      ps_out;     // partial sum output
  logic [1:0][NBITS-1:0] acc_mux_in; // accumulator mux inputs

  assign acc_mux_in[OS] = os;
  assign acc_mux_in[WS] = in_north;

  Mux #(2, NBITS) acc_mux
  (
    .in  (acc_mux_in),
    .sel (acc_op_sel),
    .out (ps_in)
  );

  Adder #(NBITS) add
  (
    .op0 (prod),
    .op1 (ps_in),
    .sum (ps_out)
  );

  Register #(NBITS) os_reg
  (
    .clk (clk),
    .rst (rst),
    .en  (os_reg_en),
    .d   (ps_out),
    .q   (os)
  );

  // Output

  logic [NBITS-1:0]      out_south_in;
  logic [3:0][NBITS-1:0] out_south_mux_in;

  assign out_south_mux_in[0] = in_north; // weight drain
  assign out_south_mux_in[1] = ps_out;   // partial sum drain
  assign out_south_mux_in[2] = os;       // output stationary drain
  assign out_south_mux_in[3] = '0;

  Mux #(4, NBITS) out_south_mux
  (
    .in  (out_south_mux_in),
    .sel (out_south_op_sel),
    .out (out_south_in)
  );

  Register #(NBITS) out_south_reg
  (
    .clk (clk),
    .rst (rst),
    .en  (out_south_reg_en),
    .d   (out_south_in),
    .q   (out_south)
  );

  Register #(NBITS) out_east_reg
  (
    .clk (clk),
    .rst (rst),
    .en  (out_east_reg_en),
    .d   (in_west),
    .q   (out_east)
  );

endmodule

`endif