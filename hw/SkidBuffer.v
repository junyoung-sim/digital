`ifndef SKIDBUFFER_V
`define SKIDBUFFER_V

`include "Mux.v"
`include "Register.v"

//==========================================================
// Skid Buffer Control Logic
//==========================================================

module SkidBufferCtrl
(
  input  logic clk,
  input  logic rst,
  
  input  logic recv_val,
  output logic recv_rdy,
  output logic send_val,
  input  logic send_rdy,
  
  output logic out_reg_en,
  output logic buf_reg_en,
  output logic out_sel
);

  localparam OUT_VAL = 0; // buf val bit index
  localparam BUF_VAL = 1; // out val bit index

  localparam STATE_EMPTY = 2'b00; // buf_val=0, out_val=0
  localparam STATE_BUSY  = 2'b01; // buf_val=0, out_val=1
  localparam STATE_FULL  = 2'b11; // buf_val=1, out_val=1

  // State Transition Logic

  logic [1:0] state;
  logic [1:0] state_next;

  always_comb begin
    case(state)

      STATE_EMPTY : state_next = (recv_val ? STATE_BUSY : STATE_EMPTY);

      STATE_BUSY : begin
        if(recv_val)
          state_next = (send_rdy ? STATE_BUSY : STATE_FULL);
        else
          state_next = (send_rdy ? STATE_EMPTY : STATE_BUSY);
      end

      STATE_FULL : state_next = (send_rdy ? STATE_BUSY : STATE_FULL);

      default : state_next = STATE_EMPTY;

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

  assign recv_rdy = ~state[BUF_VAL];
  assign send_val = state[OUT_VAL];

  always_comb begin
    case(state)

      STATE_EMPTY : begin
        out_reg_en = recv_val;
        buf_reg_en = 1'b0;
      end

      STATE_BUSY : begin
        out_reg_en = (recv_val & send_rdy);
        buf_reg_en = (recv_val & ~send_rdy);
      end

      STATE_FULL : begin
        out_reg_en = send_rdy;
        buf_reg_en = 1'b0;
      end

      default : begin
        out_reg_en = recv_val;
        buf_reg_en = 1'b0;
      end

    endcase
  end

  assign out_sel = (state[BUF_VAL] & state[OUT_VAL]);

endmodule

//==========================================================
// Skid Buffer (Registered Two-Entry Valid/Ready)
//==========================================================

module SkidBuffer
#(
  parameter NBITS = 8
)(
  input  logic             clk,
  input  logic             rst,

  input  logic [NBITS-1:0] recv_data,
  input  logic             recv_val,
  output logic             recv_rdy,

  output logic [NBITS-1:0] send_data,
  output logic             send_val,
  input  logic             send_rdy
);

  // Control Logic

  logic out_reg_en;
  logic buf_reg_en;
  logic out_sel;

  SkidBufferCtrl skid_buffer_ctrl(.*);

  // Data Path

  logic [NBITS-1:0]      buf_reg_data;
  logic [1:0][NBITS-1:0] out_mux_in;
  logic [NBITS-1:0]      out_reg_in;

  Register #(NBITS) buf_reg
  (
    .clk (clk),
    .rst (rst),
    .en  (buf_reg_en),
    .d   (recv_data),
    .q   (buf_reg_data)
  );

  assign out_mux_in[0] = recv_data;
  assign out_mux_in[1] = buf_reg_data;

  Mux #(2, NBITS) out_mux
  (
    .in  (out_mux_in),
    .sel (out_sel),
    .out (out_reg_in)
  );

  Register #(NBITS) out_reg
  (
    .clk (clk),
    .rst (rst),
    .en  (out_reg_en),
    .d   (out_reg_in),
    .q   (send_data)
  );

endmodule

`endif