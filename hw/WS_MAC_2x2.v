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

//==========================================================
// Weight-Stationary 2x2 MAC Array
//==========================================================

module WS_MAC_2x2_Ctrl
(
  input  logic       clk,
  input  logic       rst,

  input  logic       x_recv_val,
  output logic       x_recv_rdy,
  input  logic       w_recv_val,
  output logic       w_recv_rdy,

  output logic       xw_send_val,
  input  logic       xw_send_rdy,

  output logic       x_op_sel,
  output logic [1:0] x_reg_en,
  output logic       w_reg_en,

  output logic [1:0] xw_reg_en
);

  localparam STATE_INIT = 2'b00;
  localparam STATE_BUSY = 2'b01;
  localparam STATE_DONE = 2'b10;

  // State Transition Logic

  logic [1:0] state;
  logic [1:0] state_next;

  always_comb begin
    case(state)

      STATE_INIT : state_next = (x_recv_val  ? STATE_BUSY : STATE_INIT);
      STATE_BUSY : state_next = (x_op_sel    ? STATE_DONE : STATE_BUSY);
      STATE_DONE : state_next = (xw_send_rdy ? STATE_INIT : STATE_DONE);
      default    : state_next = (x_recv_val  ? STATE_BUSY : STATE_INIT);

    endcase
  end

  Register #(2) state_reg
  (
    .clk (clk),
    .rst (rst),
    .en  (1'b1),
    .d   (state_next),
    .q   (state)
  );

  // Output Logic

  logic x_op_sel_next;

  always_comb begin
    case(state)

      STATE_INIT : begin
        x_recv_rdy    = 1'b1;
        w_recv_rdy    = 1'b1;
        xw_send_val   = 1'b0;
        x_op_sel_next = 1'b0;
        x_reg_en      = {1'b0, x_recv_val};
        w_reg_en      = w_recv_val;
        xw_reg_en     = {1'b0, 1'b0};
      end

      STATE_BUSY : begin
        x_recv_rdy    = 1'b0;
        w_recv_rdy    = 1'b0;
        xw_send_val   = 1'b0;
        x_op_sel_next = ~x_op_sel;
        x_reg_en      = {~x_op_sel, 1'b0};
        w_reg_en      = 1'b0;
        xw_reg_en     = {x_op_sel, ~x_op_sel};
      end

      STATE_DONE : begin
        x_recv_rdy    = 1'b0;
        w_recv_rdy    = 1'b0;
        xw_send_val   = 1'b1;
        x_op_sel_next = 1'b0;
        x_reg_en      = {1'b0, 1'b0};
        w_reg_en      = 1'b0;
        xw_reg_en     = {1'b0, 1'b0};
      end

      default : begin
        x_recv_rdy    = 1'b1;
        w_recv_rdy    = 1'b1;
        xw_send_val   = 1'b0;
        x_op_sel_next = 1'b0;
        x_reg_en      = {1'b0, x_recv_val};
        w_reg_en      = w_recv_val;
        xw_reg_en     = {1'b0, 1'b0};
      end

    endcase
  end

  Register #(1) x_op_sel_reg
  (
    .clk (clk),
    .rst (rst),
    .en  (1'b1),
    .d   (x_op_sel_next),
    .q   (x_op_sel)
  );

endmodule

module WS_MAC_2x2
#(
  parameter NBITS = 8
)(
  input  logic                  clk,
  input  logic                  rst,

  input  logic [3:0][NBITS-1:0] x,
  input  logic [3:0][NBITS-1:0] w,
  output logic [3:0][NBITS-1:0] xw,

  input  logic                  x_recv_val,
  output logic                  x_recv_rdy,
  input  logic                  w_recv_val,
  output logic                  w_recv_rdy,

  output logic                  xw_send_val,
  input  logic                  xw_send_rdy
);

  // Control Logic

  logic       x_op_sel;
  logic [1:0] x_reg_en;
  logic       w_reg_en;

  logic [1:0] xw_reg_en;

  //WS_MAC_2x2_Ctrl ws_mac_2x2_ctrl(.*);

  // Data Path

  logic [3:0][NBITS-1:0] pe_x_out;
  logic [3:0][NBITS-1:0] pe_x_out_unused;
  logic [3:0][NBITS-1:0] pe_xw;

  logic [NBITS-1:0] sum_west;
  logic [NBITS-1:0] sum_east;

  genvar i;
  generate 
    for(i = 0; i <= 1; i++) begin : g_pe
      WS_MAC_2x2_PE #(NBITS) pe_west
      (
        .clk      (clk),
        .rst      (rst),
        .x_op_sel (x_op_sel),
        .x_reg_en (x_reg_en),
        .w_reg_en (w_reg_en),
        .x_in     ({pe_x_out[i+2], x[i]}),
        .w_in     (w[i]),
        .x_out    ({pe_x_out_unused[i], pe_x_out[i]}),
        .xw_out   (pe_xw[i])
      );
      WS_MAC_2x2_PE #(NBITS) pe_east
      (
        .clk      (clk),
        .rst      (rst),
        .x_op_sel (x_op_sel),
        .x_reg_en (x_reg_en),
        .w_reg_en (w_reg_en),
        .x_in     ({pe_x_out[i], x[i+2]}),
        .w_in     (w[i+2]),
        .x_out    ({pe_x_out_unused[i+2], pe_x_out[i+2]}),
        .xw_out   (pe_xw[i+2])
      );
    end
  endgenerate

  Adder #(NBITS) adder_left
  (
    .op0 (pe_xw[0]),
    .op1 (pe_xw[1]),
    .sum (sum_west)
  );

  Adder #(NBITS) adder_right
  (
    .op0 (pe_xw[2]),
    .op1 (pe_xw[3]),
    .sum (sum_east)
  );

  generate
    for(i = 0; i <= 1; i++) begin : g_xw_reg
      Register #(NBITS) xw_reg_north
      (
        .clk (clk),
        .rst (rst),
        .en  ((i == 0) ? xw_reg_en[0] : xw_reg_en[1]),
        .d   ((i == 0) ? sum_west : sum_east),
        .q   (xw[i])
      );
      Register #(NBITS) xw_reg_south
      (
        .clk (clk),
        .rst (rst),
        .en  ((i == 0) ? xw_reg_en[1] : xw_reg_en[0]),
        .d   ((i == 0) ? sum_west : sum_east),
        .q   (xw[i+2])
      );
    end
  endgenerate

endmodule

`endif