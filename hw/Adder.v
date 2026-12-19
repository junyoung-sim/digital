`ifndef ADDER_V
`define ADDER_V

//==========================================================
// Adder
//==========================================================

module Adder
#(
  parameter NBITS = 8
)(
  input  logic [NBITS-1:0] op0,
  input  logic [NBITS-1:0] op1,
  output logic [NBITS-1:0] sum
);

  always_comb begin
    sum = op0 + op1;
  end

endmodule

`endif