`ifndef REG_V
`define REG_V

//==========================================================
// RegPIPO
//==========================================================

module RegPIPO
#(
  parameter NBITS = 8
)(
  input  logic             clk,
  input  logic             rst,
  input  logic             en,
  input  logic [NBITS-1:0] d,
  output logic [NBITS-1:0] q
);

  always_ff @(posedge clk) begin
    if(rst)
      q <= 0;
    else
      q <= (en ? d : q);
  end

endmodule

//==========================================================
// RegPISO
//==========================================================

module RegPISO
#(
  parameter NBITS = 8
)(
  input  logic             clk,
  input  logic             rst,
  input  logic             en,
  input  logic [NBITS-1:0] d,
  output logic             q
);

  logic [NBITS-1:0] shift_reg;

  always @(posedge clk) begin
    if(rst)
      shift_reg <= 0;
    else
      shift_reg <= (en ? d : {1'b0, shift_reg[NBITS-1:1]});
  end

  assign q = shift_reg[0];

endmodule

`endif