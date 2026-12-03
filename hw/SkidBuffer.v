`ifndef SKIDBUFFER_V
`define SKIDBUFFER_V

module SkidBuffer
#(
  parameter NBITS = 8
)(
  input  logic             clk,
  input  logic             rst,

  input  logic [NBITS-1:0] in,
  input  logic             in_val,
  output logic             in_rdy,

  output logic [NBITS-1:0] out,
  output logic             out_val,
  input  logic             out_rdy
);

endmodule

`endif