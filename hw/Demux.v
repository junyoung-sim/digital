`ifndef DEMUX_V
`define DEMUX_V

//==========================================================
// Demultiplexer
//==========================================================

module Demux
#(
  parameter SIZE  = 2,
  parameter NBITS = 8
)(
  input  logic [NBITS-1:0]           in,
  input  logic [$clog2(SIZE)-1:0]    sel,
  output logic [SIZE-1:0][NBITS-1:0] out
);

  always_comb begin
    for(int i = 0; i < SIZE; i++) begin
      out[i] = ((sel == $clog2(SIZE)'(i)) ? in : '0);
    end
  end

endmodule

`endif