`ifndef SERIALIZER_V
`define SERIALIZER_V

`include "Mux.v"
`include "Register.v"

//==========================================================
// Serializer Control Logic
//==========================================================

module SerializerCtrl
#(
  parameter SIZE = 8
)(
  input  logic                    clk,
  input  logic                    rst,

  input  logic                    recv_val,
  output logic                    recv_rdy,
  output logic                    send_val,
  input  logic                    send_rdy,

  output logic                    data_reg_en,
  output logic [$clog2(SIZE)-1:0] out_mux_sel
);

  localparam STATE_IDLE = 1'b0;
  localparam STATE_BUSY = 1'b1;

  // State Transition Logic

  logic state;
  logic state_next;

  always_comb begin
    case(state)

      STATE_IDLE : state_next = (recv_val ? STATE_BUSY : STATE_IDLE);

      STATE_BUSY : begin
        if(out_mux_sel == SIZE-1)
          state_next = (send_rdy ? STATE_IDLE : STATE_BUSY);
        else
          state_next = STATE_BUSY;
      end

      default : state_next = STATE_IDLE;
      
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

      STATE_IDLE : begin
        recv_rdy    = 1'b1;
        send_val    = 1'b0;
        data_reg_en = recv_val;
      end

      STATE_BUSY : begin
        recv_rdy    = 1'b0;
        send_val    = 1'b1;
        data_reg_en = 1'b0;
      end

      default : begin
        recv_rdy    = 1'b1;
        send_val    = 1'b0;
        data_reg_en = recv_val;
      end

    endcase
  end

  Register #($clog2(SIZE)) out_mux_counter
  (
    .clk (clk),
    .rst (rst | ((state == STATE_BUSY) & (state_next == STATE_IDLE))),
    .en  ((state == STATE_BUSY) & send_rdy),
    .d   (out_mux_sel + 1'b1),
    .q   (out_mux_sel)
  );

endmodule

//==========================================================
// Serializer
//==========================================================

module Serializer
#(
  parameter SIZE  = 8,
  parameter NBITS = 8
)(
  input  logic                       clk,
  input  logic                       rst,

  input  logic [SIZE-1:0][NBITS-1:0] recv_data,
  input  logic                       recv_val,
  output logic                       recv_rdy,

  output logic [NBITS-1:0]           send_data,
  output logic                       send_val,
  input  logic                       send_rdy
);

  // Control Logic

  logic                    data_reg_en;
  logic [$clog2(SIZE)-1:0] out_mux_sel;

  SerializerCtrl #(SIZE) ser_ctrl(.*);

  // Data Path

  logic [SIZE-1:0][NBITS-1:0] data;

  genvar i;
  generate
    for(i = 0; i < SIZE; i++) begin : g_data_reg
      Register #(NBITS) data_reg
      (
        .clk (clk),
        .rst (rst),
        .en  (data_reg_en),
        .d   (recv_data[i]),
        .q   (data[i])
      );
    end
  endgenerate

  Mux #(SIZE, NBITS) out_mux
  (
    .in  (data),
    .sel (out_mux_sel),
    .out (send_data)
  );

endmodule

`endif