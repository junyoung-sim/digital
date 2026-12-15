`ifndef CLOCKDIVIDER_V
`define CLOCKDIVIDER_V

//==========================================================
// Clock Divider
//==========================================================

module ClockDivider
#(
  parameter N = 2 // N=2^k (k >= 1)
)(
  input  logic clk,
  input  logic rst,
  output logic clk_out
);

  logic [$clog2(N)-1:0] count;

  always_ff @(posedge clk) begin
    if(rst)
      count <= '0;
    else
      count <= (count + 1'b1);
  end

  assign clk_out = count[$clog2(N)-1];

endmodule

`endif