module Sobel (
  input  logic        clk,
  input  logic        reset,
  input  logic [31:0] io_pointers_0,
  input  logic [31:0] io_pointers_1,
  input  logic [31:0] io_pointers_2,
  input  logic [31:0] io_pointers_3,
  input  logic [31:0] io_pointers_4,
  input  logic [31:0] io_pointers_5,
  input  logic [2:0]  io_index,
  output logic [7:0]  io_outval,
  output logic [7:0]  io_horizontaldebug,
  output logic [7:0]  io_verticaldebug,
  input  logic [4:0]  io_indexOut,
  output logic [7:0]  io_c
);

  // --------------------------------------------------------------------------
  // 1) Unpack 6x32-bit inputs into a flat array of 24 bytes
  //    allthestuff[0] .. allthestuff[23]
  // --------------------------------------------------------------------------
  localparam int TOTAL_PIXELS = 24;
  logic [7:0] allthestuff [0:TOTAL_PIXELS-1];

  // io_pointers_0 (LSB = byte 0)
  assign allthestuff[0]  = io_pointers_0[ 7: 0];
  assign allthestuff[1]  = io_pointers_0[15: 8];
  assign allthestuff[2]  = io_pointers_0[23:16];
  assign allthestuff[3]  = io_pointers_0[31:24];

  // io_pointers_1
  assign allthestuff[4]  = io_pointers_1[ 7: 0];
  assign allthestuff[5]  = io_pointers_1[15: 8];
  assign allthestuff[6]  = io_pointers_1[23:16];
  assign allthestuff[7]  = io_pointers_1[31:24];

  // io_pointers_2
  assign allthestuff[8]  = io_pointers_2[ 7: 0];
  assign allthestuff[9]  = io_pointers_2[15: 8];
  assign allthestuff[10] = io_pointers_2[23:16];
  assign allthestuff[11] = io_pointers_2[31:24];

  // io_pointers_3
  assign allthestuff[12] = io_pointers_3[ 7: 0];
  assign allthestuff[13] = io_pointers_3[15: 8];
  assign allthestuff[14] = io_pointers_3[23:16];
  assign allthestuff[15] = io_pointers_3[31:24];

  // io_pointers_4
  assign allthestuff[16] = io_pointers_4[ 7: 0];
  assign allthestuff[17] = io_pointers_4[15: 8];
  assign allthestuff[18] = io_pointers_4[23:16];
  assign allthestuff[19] = io_pointers_4[31:24];

  // io_pointers_5
  assign allthestuff[20] = io_pointers_5[ 7: 0];
  assign allthestuff[21] = io_pointers_5[15: 8];
  assign allthestuff[22] = io_pointers_5[23:16];
  assign allthestuff[23] = io_pointers_5[31:24];

  // --------------------------------------------------------------------------
  // 2) Safe byte selection helper
  //    - For io_c we preserve the original special-case behavior:
  //      if io_indexOut == 5'h17 -> allthestuff[23],
  //      else if 0 <= index < 23 -> allthestuff[index],
  //      else -> allthestuff[0] (default like the generated chain).
  // --------------------------------------------------------------------------
  function automatic logic [7:0] byte_at_index(input logic [4:0] idx);
    if (idx < TOTAL_PIXELS)
      byte_at_index = allthestuff[idx];
    else
      byte_at_index = allthestuff[0];
  endfunction

  // safe selection for io_c preserving the original special-case
  assign io_c =
    (io_indexOut == 5'd23) ? allthestuff[23] :
    (io_indexOut < 5'd23)  ? allthestuff[io_indexOut] :
                             allthestuff[0];

  // --------------------------------------------------------------------------
  // 3) Compute flattened 3x3 neighbourhood indices (zero-extend io_index)
  //    Keep the same offsets as the original code: +0, +1, +2, +8, +0xA, +0x10 etc.
  //    Use 5-bit indices so they can directly index the allthestuff array.
  // --------------------------------------------------------------------------
  logic [4:0] base_idx    = {2'd0, io_index}; // zero-extend 3-bit io_index to 5
  logic [4:0] upper_left  = base_idx;                 // top-left
  logic [4:0] upper_mid   = base_idx + 5'd1;          // top-middle
  logic [4:0] upper_right = base_idx + 5'd2;          // top-right

  logic [4:0] mid_left    = base_idx + 5'd8;          // middle-left (+0x8)
  logic [4:0] mid_right   = base_idx + 5'd10;         // middle-right (+0xa)  (preserve original)
                                                         // note: original used +0xa

  logic [4:0] down_left   = base_idx + 5'd16;         // bottom-left (+0x10)
  logic [4:0] down_mid    = base_idx + 5'd17;         // bottom-middle (+0x11)
  logic [4:0] down_right  = base_idx + 5'd18;         // bottom-right (+0x12)

  // --------------------------------------------------------------------------
  // 4) Assemble weighted sums for Sobel kernels
  //    weights: left/right rows are 1, middle ones are *2 (shift left by 1)
  //    Use 9-bit accumulators to avoid overflow before truncation.
  // --------------------------------------------------------------------------
  // helpers: zero-extend to 9 bits and mid-shifted (x2)
  function automatic logic [8:0] z9(input logic [7:0] b); return {1'b0, b}; endfunction
  function automatic logic [8:0] z9_shl1(input logic [7:0] b); return {b, 1'b0}; endfunction

  // Top row: top_left + 2*top_mid + top_right
  logic [8:0] top_left_9   = z9( byte_at_index(upper_left)  );
  logic [8:0] top_mid_x2   = z9_shl1( byte_at_index(upper_mid) );
  logic [8:0] top_right_9  = z9( byte_at_index(upper_right) );
  logic [8:0] toprow       = top_left_9 + top_mid_x2 + top_right_9;

  // Bottom row: down_left + 2*down_mid + down_right
  logic [8:0] bot_left_9   = z9( byte_at_index(down_left) );
  logic [8:0] bot_mid_x2   = z9_shl1( byte_at_index(down_mid) );
  logic [8:0] bot_right_9  = z9( byte_at_index(down_right) );
  logic [8:0] botrow       = bot_left_9 + bot_mid_x2 + bot_right_9;

  // Left column: top_left + 2*mid_left + down_left
  logic [8:0] mid_left_x2  = z9_shl1( byte_at_index(mid_left) );
  logic [8:0] leftcol      = top_left_9 + mid_left_x2 + bot_left_9;

  // Right column: top_right + 2*mid_right + down_right
  logic [8:0] mid_right_x2 = z9_shl1( byte_at_index(mid_right) );
  logic [8:0] rightcol     = top_right_9 + mid_right_x2 + bot_right_9;

  // --------------------------------------------------------------------------
  // 5) Sobel products: compute absolute differences (9-bit), truncate to 8-bit
  //    and sum to produce the approximate gradient magnitude output.
  // --------------------------------------------------------------------------
  logic [8:0] vert_abs = (leftcol >= rightcol) ? (leftcol - rightcol) : (rightcol - leftcol);
  logic [8:0] hori_abs = (toprow  >= botrow)   ? (toprow  - botrow)   : (botrow  - toprow);

  logic [7:0] vertproduct = vert_abs[7:0];
  logic [7:0] horiproduct = hori_abs[7:0];

  assign io_outval = vertproduct + horiproduct;
  assign io_horizontaldebug = horiproduct;
  assign io_verticaldebug   = vertproduct;

endmodule
