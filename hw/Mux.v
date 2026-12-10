`ifndef MUX_V
`define MUX_V

//==========================================================
// Multiplexer
//==========================================================

module Mux
#(
  parameter SIZE  = 2,
  parameter NBITS = 8
)(
  input  logic [SIZE-1:0][NBITS-1:0]  in,
  input  logic [$clog2(SIZE)-1:0]     sel,
  output logic [NBITS-1:0]            out
);

  assign out = in[sel];

endmodule

`endif