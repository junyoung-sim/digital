`ifndef WS_MAC_2X2_V
`define WS_MAC_2X2_V

`include "Mux.v"
`include "Adder.v"
`include "Register.v"
`include "Multiplier.v"

//==========================================================
// Weight-Stationary 2x2 MAC Array Processing Element
//==========================================================

module WS_MAC_2x2_PE
#(
  parameter NBITS = 8
)(
  input  logic                  clk,
  input  logic                  rst,

  input  logic                  x_op_sel,
  input  logic [1:0]            x_reg_en,
  input  logic                  w_reg_en,
  
  input  logic [1:0][NBITS-1:0] x_in,
  input  logic [NBITS-1:0]      w_in,
  
  output logic [1:0][NBITS-1:0] x_out,
  output logic [NBITS-1:0]      xw_out
);

  logic [NBITS-1:0] x;
  logic [NBITS-1:0] w;

  genvar i;
  generate
    for(i = 0; i <= 1; i++) begin : g_x_reg
      Register #(NBITS) x_reg
      (
        .clk (clk),
        .rst (rst),
        .en  (x_reg_en[i]),
        .d   (x_in[i]),
        .q   (x_out[i])
      );
    end
  endgenerate

  Register #(NBITS) w_reg
  (
    .clk (clk),
    .rst (rst),
    .en  (w_reg_en),
    .d   (w_in),
    .q   (w)
  );

  Mux #(2, NBITS) x_mux
  (
    .in  ({x_out[1], x_out[0]}),
    .sel (x_op_sel),
    .out (x)
  );

  Multiplier #(NBITS) mul
  (
    .op0  (x),
    .op1  (w),
    .prod (xw_out)
  );

endmodule

`endif