`ifndef DESERIALIZER_V
`define DESERIALIZER_V

`include "Register.v"

//==========================================================
// Deserializer Control Logic
//==========================================================

module DeserializerCtrl
#(
  parameter SIZE = 8
)(
  input  logic                       clk,
  input  logic                       rst,

  input  logic                       recv_val,
  output logic                       recv_rdy,
  output logic                       send_val,
  input  logic                       send_rdy,

  output logic [SIZE-1:0]            data_reg_en
);

  localparam STATE_BUSY = 1'b0;
  localparam STATE_DONE = 1'b1;

  logic state;
  logic state_next;

  // One-Hot Register Selection

  logic [SIZE-1:0] data_reg_sel;
  logic            data_reg_sel_msb;

  LShiftRegister #(
    .NBITS   (SIZE),
    .RST_VAL (1)
  ) data_reg_sel_lsr (
    .clk (clk),
    .rst (rst | ((state == STATE_DONE) & (state_next == STATE_BUSY))),
    .en  ((state == STATE_BUSY) & recv_val),
    .d   (1'b0),
    .q   (data_reg_sel)
  );
  
  assign data_reg_sel_msb = data_reg_sel[SIZE-1];

  // State Transition Logic

  always_comb begin
    case(state)

      STATE_BUSY : begin
        if(data_reg_sel_msb == 1'b1)
          state_next = (recv_val ? STATE_DONE : STATE_BUSY);
        else
          state_next = STATE_BUSY;
      end

      STATE_DONE : state_next = (send_rdy ? STATE_BUSY : STATE_DONE);

      default : state_next = STATE_BUSY;

    endcase
  end

  Register #(1) state_reg
  (
    .clk (clk),
    .rst (rst),
    .en  (1'b1),
    .d   (state_next),
    .q   (state)
  );

  // Output Logic

  always_comb begin
    case(state)

      STATE_BUSY : begin recv_rdy = 1'b1; send_val = 1'b0; end
      STATE_DONE : begin recv_rdy = 1'b0; send_val = 1'b1; end
      default    : begin recv_rdy = 1'b1; send_val = 1'b0; end

    endcase
  end

  assign data_reg_en = data_reg_sel & {(SIZE){recv_val}};

endmodule

//==========================================================
// Deserializer
//==========================================================

module Deserializer
#(
  parameter SIZE  = 8,
  parameter NBITS = 8
)(
  input  logic                       clk,
  input  logic                       rst,

  input  logic [NBITS-1:0]           recv_data,
  input  logic                       recv_val,
  output logic                       recv_rdy,

  output logic [SIZE-1:0][NBITS-1:0] send_data,
  output logic                       send_val,
  input  logic                       send_rdy
);

  // Control Logic

  logic [SIZE-1:0] data_reg_en;

  DeserializerCtrl #(SIZE) des_ctrl(.*);

  // Data Path

  genvar i;
  generate
    for(i = 0; i < SIZE; i++) begin : g_data_reg
      Register #(NBITS) data_reg
      (
        .clk (clk),
        .rst (rst),
        .en  (data_reg_en[i]),
        .d   (recv_data),
        .q   (send_data[i])
      );
    end
  endgenerate

endmodule

`endif