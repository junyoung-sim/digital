`ifndef SYNCFIFO_V
`define SYNCFIFO_V

//==========================================================
// Synchronous FIFO Read Pointer
//==========================================================

module SyncFIFO_ReadPtr
#(
  parameter DEPTH     = 4,
  parameter PTR_WIDTH = $clog2(DEPTH) + 1
)(
  input  logic                 clk,
  input  logic                 rst,
  input  logic                 ren,
  input  logic [PTR_WIDTH-1:0] w_ptr,
  output logic [PTR_WIDTH-1:0] r_ptr,
  output logic                 empty
);

  always_ff @(posedge clk) begin
    if(rst)
      r_ptr <= '0;
    else
      r_ptr <= (r_ptr + PTR_WIDTH'(ren & ~empty));
  end

  assign empty = (w_ptr == r_ptr);

endmodule

//==========================================================
// Synchronous FIFO Write Pointer
//==========================================================

module SyncFIFO_WritePtr
#(
  parameter DEPTH     = 4,
  parameter PTR_WIDTH = $clog2(DEPTH) + 1
)(
  input  logic                 clk,
  input  logic                 rst,
  input  logic                 wen,
  input  logic [PTR_WIDTH-1:0] r_ptr,
  output logic [PTR_WIDTH-1:0] w_ptr,
  output logic                 full
);

  always_ff @(posedge clk) begin
    if(rst)
      w_ptr <= '0;
    else
      w_ptr <= (w_ptr + PTR_WIDTH'(wen & ~full));
  end

  assign full = (w_ptr[PTR_WIDTH-1] == ~r_ptr[PTR_WIDTH-1]) 
              & (w_ptr[PTR_WIDTH-2:0] == r_ptr[PTR_WIDTH-2:0]);

endmodule

//==========================================================
// Synchronous FIFO
//==========================================================

module SyncFIFO
#(
  parameter DEPTH     = 4,
  parameter NBITS     = 16,
  parameter PTR_WIDTH = $clog2(DEPTH) + 1
)(
  input  logic             clk,
  input  logic             rst,
  input  logic             wen,
  input  logic             ren,
  input  logic [NBITS-1:0] d,
  output logic [NBITS-1:0] q,
  output logic             full,
  output logic             empty
);

  logic [PTR_WIDTH-1:0] r_ptr;
  logic [PTR_WIDTH-1:0] w_ptr;

  logic [DEPTH-1:0][NBITS-1:0] mem;

  // Synchronous R/W Pointers

  SyncFIFO_ReadPtr #(DEPTH) r_ptr_blk
  (
    .clk   (clk),
    .rst   (rst),
    .ren   (ren),
    .w_ptr (w_ptr),
    .r_ptr (r_ptr),
    .empty (empty)
  );

  SyncFIFO_WritePtr #(DEPTH) w_ptr_blk
  (
    .clk   (clk),
    .rst   (rst),
    .wen   (wen),
    .r_ptr (r_ptr),
    .w_ptr (w_ptr),
    .full  (full)
  );

  // Synchronous R/W Logic

  always_ff @(posedge clk) begin
    if(wen & ~full)
      mem[w_ptr[PTR_WIDTH-2:0]] <= d;
  end

  assign q = ((ren & ~empty) ? mem[r_ptr[PTR_WIDTH-2:0]] : 0);

endmodule

`endif