`ifndef MULTIPLIER_V
`define MULTIPLIER_V

//==========================================================
// Multiplier
//==========================================================

module Multiplier
#(
  parameter NBITS = 8
)(
  input  logic [NBITS-1:0] op0,
  input  logic [NBITS-1:0] op1,
  output logic [NBITS-1:0] prod
);

  always_comb begin
    prod = op0 * op1;
  end

endmodule

`endif