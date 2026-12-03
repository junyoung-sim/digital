`ifndef CLOCKENABLE_V
`define CLOCKENABLE_V

//==========================================================
// Clock Enable
//==========================================================

module ClockEnable
#(
  parameter N = 2
)(
  input  logic clk,
  input  logic rst,
  output logic en
);

  generate

    if(N == 1) begin : g_always_en
      assign en = 1'b1;
    end

    else begin : g_freq_en
      logic [$clog2(N)-1:0] count;

      always_ff @(posedge clk) begin
        if(rst | (count == N-1))
          count <= '0;
        else
          count <= (count + 1'b1);
      end

      assign en = (count == N-1);
    end

  endgenerate

endmodule

`endif