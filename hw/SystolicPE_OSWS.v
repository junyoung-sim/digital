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

  input  logic [1:0]       w_op_sel,
  input  logic [1:0]       acc_op_sel,
  input  logic [2:0]       out_south_op_sel,

  input  logic             ws_reg_en,
  input  logic             os_reg_en,
  input  logic             out_east_reg_en,
  input  logic             out_south_reg_en
);

endmodule

`endif