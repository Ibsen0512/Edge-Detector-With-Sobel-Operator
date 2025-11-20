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
// -----------------------------------------------------------------------------
// Sobel operator - flattened byte extraction, neighbourhood indexing and
// Sobel kernel partial sums.
//
// This section is organized into logical blocks with descriptive comments to
// explain what each group of generated wires does. The code is kept mostly
// as generated (wire-based combinational logic) to make it easy to inspect the
// synthesized selection/priority chains and the partial arithmetic used by the
// vertical/horizontal Sobel kernels.
// -----------------------------------------------------------------------------

// -----------------------------------------------------------------------------
// 1) Byte extraction: unpack each 32-bit io_pointers_N into four 8-bit pixels
//    each. The naming allthestuff_0 .. allthestuff_23 produces a flat array
//    of bytes that can be referenced by the generated selection chains.
// -----------------------------------------------------------------------------
  // io_pointers_0
  logic [7:0] allthestuff_0  = io_pointers_0[7:0];    // byte 0 (LSB)
  logic [7:0] allthestuff_1  = io_pointers_0[15:8];   // byte 1
  logic [7:0] allthestuff_2  = io_pointers_0[23:16];  // byte 2
  logic [7:0] allthestuff_3  = io_pointers_0[31:24];  // byte 3
  // io_pointers_1
  logic [7:0] allthestuff_4  = io_pointers_1[7:0];
  logic [7:0] allthestuff_5  = io_pointers_1[15:8];
  logic [7:0] allthestuff_6  = io_pointers_1[23:16];
  logic [7:0] allthestuff_7  = io_pointers_1[31:24];
  // io_pointers_2
  logic [7:0] allthestuff_8  = io_pointers_2[7:0];
  logic [7:0] allthestuff_9  = io_pointers_2[15:8];
  logic [7:0] allthestuff_10 = io_pointers_2[23:16];
  logic [7:0] allthestuff_11 = io_pointers_2[31:24];
  // io_pointers_3 (fourth 32-bit word)
  logic [7:0] allthestuff_12 = io_pointers_3[7:0];
  logic [7:0] allthestuff_13 = io_pointers_3[15:8];
  logic [7:0] allthestuff_14 = io_pointers_3[23:16];
  logic [7:0] allthestuff_15 = io_pointers_3[31:24];
  // io_pointers_4 (fifth 32-bit word)
  logic [7:0] allthestuff_16 = io_pointers_4[7:0];
  logic [7:0] allthestuff_17 = io_pointers_4[15:8];
  logic [7:0] allthestuff_18 = io_pointers_4[23:16];
  logic [7:0] allthestuff_19 = io_pointers_4[31:24];
  // io_pointers_5 (sixth 32-bit word)
  logic [7:0] allthestuff_20 = io_pointers_5[7:0];
  logic [7:0] allthestuff_21 = io_pointers_5[15:8];
  logic [7:0] allthestuff_22 = io_pointers_5[23:16];
  logic [7:0] allthestuff_23 = io_pointers_5[31:24];

// -----------------------------------------------------------------------------
// 2) Output multiplexer for io_c
//    Select one of the 24 extracted bytes based on 5-bit io_indexOut.
//    This is implemented as a priority chain of equality checks (generated).
//    The final assign for io_c uses a special-case for 5'h17 and otherwise
//    falls back to the chain result _GEN_22.
// -----------------------------------------------------------------------------
  logic [7:0] _GEN_1  = 5'h1  == io_indexOut ? allthestuff_1  : allthestuff_0;
  logic [7:0] _GEN_2  = 5'h2  == io_indexOut ? allthestuff_2  : _GEN_1;
  logic [7:0] _GEN_3  = 5'h3  == io_indexOut ? allthestuff_3  : _GEN_2;
  logic [7:0] _GEN_4  = 5'h4  == io_indexOut ? allthestuff_4  : _GEN_3;
  logic [7:0] _GEN_5  = 5'h5  == io_indexOut ? allthestuff_5  : _GEN_4;
  logic [7:0] _GEN_6  = 5'h6  == io_indexOut ? allthestuff_6  : _GEN_5;
  logic [7:0] _GEN_7  = 5'h7  == io_indexOut ? allthestuff_7  : _GEN_6;
  logic [7:0] _GEN_8  = 5'h8  == io_indexOut ? allthestuff_8  : _GEN_7;
  logic [7:0] _GEN_9  = 5'h9  == io_indexOut ? allthestuff_9  : _GEN_8;
  logic [7:0] _GEN_10 = 5'ha  == io_indexOut ? allthestuff_10 : _GEN_9;
  logic [7:0] _GEN_11 = 5'hb  == io_indexOut ? allthestuff_11 : _GEN_10;
  logic [7:0] _GEN_12 = 5'hc  == io_indexOut ? allthestuff_12 : _GEN_11;
  logic [7:0] _GEN_13 = 5'hd  == io_indexOut ? allthestuff_13 : _GEN_12;
  logic [7:0] _GEN_14 = 5'he  == io_indexOut ? allthestuff_14 : _GEN_13;
  logic [7:0] _GEN_15 = 5'hf  == io_indexOut ? allthestuff_15 : _GEN_14;
  logic [7:0] _GEN_16 = 5'h10 == io_indexOut ? allthestuff_16 : _GEN_15;
  logic [7:0] _GEN_17 = 5'h11 == io_indexOut ? allthestuff_17 : _GEN_16;
  logic [7:0] _GEN_18 = 5'h12 == io_indexOut ? allthestuff_18 : _GEN_17;
  logic [7:0] _GEN_19 = 5'h13 == io_indexOut ? allthestuff_19 : _GEN_18;
  logic [7:0] _GEN_20 = 5'h14 == io_indexOut ? allthestuff_20 : _GEN_19;
  logic [7:0] _GEN_21 = 5'h15 == io_indexOut ? allthestuff_21 : _GEN_20;
  logic [7:0] _GEN_22 = 5'h16 == io_indexOut ? allthestuff_22 : _GEN_21;

// -----------------------------------------------------------------------------
// 3) Local 3x3 neighbourhood index computation (relative positions)
//    Compute the flattened indices (within 0..0x17) for each of the 3x3
//    neighbours relative to the provided io_index column offset.  The
//    intermediate widths are chosen so they can be directly compared to the
//    4- or 5-bit flattened indices used by the selection chains below.
// -----------------------------------------------------------------------------
  // Upper-left base (zero-extend io_index to 4 bits)
  logic [3:0] _upperleft_T     = {{1'd0}, io_index};
  // Upper-middle and upper-right (3-bit offsets)
  logic [2:0] _uppermid_T_1    = 3'h1 + io_index;
  logic [2:0] _upperright_T_1  = 3'h2 + io_index;
  // Middle row positions: add row stride (0x8)
  logic [3:0] _midleft_T_1     = 4'h8 + _upperleft_T;
  logic [3:0] _midright_T_1    = 4'ha + _upperleft_T;
  // Bottom row: zero-extend io_index to 5 bits and add 0x10 row offset
  logic [4:0] _GEN_221         = {{2'd0}, io_index};
  logic [4:0] _downleft_T_1    = 5'h10 + _GEN_221;
  logic [4:0] _downmid_T_1     = 5'h11 + _GEN_221;
  logic [4:0] _downright_T_1   = 5'h12 + _GEN_221;

// -----------------------------------------------------------------------------
// 4) Neighbour selection and weighted assembly
//    Each position in the 3x3 window is selected by comparing its computed
//    index against the flattened 0..0x17 indices. The generated equality
//    chains return the matching byte (allthestuff_N). After selection,
//    selected bytes are zero-extended and shifted if needed and summed into
//    9-bit partial sums used by the Sobel computations.
//
//    The following blocks compute the "toprow", "botrow", "leftcol",
//    and "rightcol" weighted sums used by the vertical and horizontal kernels.
// -----------------------------------------------------------------------------

  // -----------------------------------
  // Upper row (top: left, mid, right)
  // -----------------------------------
  // Select the upper-middle byte (based on _uppermid_T_1).
  logic [7:0] _GEN_25 = 3'h1 == _uppermid_T_1 ? allthestuff_1  : allthestuff_0;
  logic [7:0] _GEN_26 = 3'h2 == _uppermid_T_1 ? allthestuff_2  : _GEN_25;
  logic [7:0] _GEN_27 = 3'h3 == _uppermid_T_1 ? allthestuff_3  : _GEN_26;
  logic [7:0] _GEN_28 = 3'h4 == _uppermid_T_1 ? allthestuff_4  : _GEN_27;
  logic [7:0] _GEN_29 = 3'h5 == _uppermid_T_1 ? allthestuff_5  : _GEN_28;
  logic [7:0] _GEN_30 = 3'h6 == _uppermid_T_1 ? allthestuff_6  : _GEN_29;
  logic [7:0] _GEN_31 = 3'h7 == _uppermid_T_1 ? allthestuff_7  : _GEN_30;
  // Extend to 4-bit domain and continue selection across remaining bytes
  logic [3:0] _GEN_224 = {{1'd0}, _uppermid_T_1};
  logic [7:0] _GEN_32 = 4'h8 == _GEN_224 ? allthestuff_8  : _GEN_31;
  logic [7:0] _GEN_33 = 4'h9 == _GEN_224 ? allthestuff_9  : _GEN_32;
  logic [7:0] _GEN_34 = 4'ha == _GEN_224 ? allthestuff_10 : _GEN_33;
  logic [7:0] _GEN_35 = 4'hb == _GEN_224 ? allthestuff_11 : _GEN_34;
  logic [7:0] _GEN_36 = 4'hc == _GEN_224 ? allthestuff_12 : _GEN_35;
  logic [7:0] _GEN_37 = 4'hd == _GEN_224 ? allthestuff_13 : _GEN_36;
  logic [7:0] _GEN_38 = 4'he == _GEN_224 ? allthestuff_14 : _GEN_37;
  logic [7:0] _GEN_39 = 4'hf == _GEN_224 ? allthestuff_15 : _GEN_38;
  // Extend to 5-bit domain and finish selection
  logic [4:0] _GEN_232 = {{2'd0}, _uppermid_T_1};
  logic [7:0] _GEN_40 = 5'h10 == _GEN_232 ? allthestuff_16 : _GEN_39;
  logic [7:0] _GEN_41 = 5'h11 == _GEN_232 ? allthestuff_17 : _GEN_40;
  logic [7:0] _GEN_42 = 5'h12 == _GEN_232 ? allthestuff_18 : _GEN_41;
  logic [7:0] _GEN_43 = 5'h13 == _GEN_232 ? allthestuff_19 : _GEN_42;
  logic [7:0] _GEN_44 = 5'h14 == _GEN_232 ? allthestuff_20 : _GEN_43;
  logic [7:0] _GEN_45 = 5'h15 == _GEN_232 ? allthestuff_21 : _GEN_44;
  logic [7:0] _GEN_46 = 5'h16 == _GEN_232 ? allthestuff_22 : _GEN_45;
  logic [7:0] _GEN_47 = 5'h17 == _GEN_232 ? allthestuff_23 : _GEN_46;

  // top-right contribution is shifted left by 1 (multiply by 2) into 9 bits
  logic [8:0] _toprow_T   = {_GEN_47, 1'h0};
  // top-left selection (used in assembling the top row) - full selection chain
  logic [7:0] _GEN_49 = 3'h1 == _upperleft_T[2:0] ? allthestuff_1  : allthestuff_0;
  logic [7:0] _GEN_50 = 3'h2 == _upperleft_T[2:0] ? allthestuff_2  : _GEN_49;
  logic [7:0] _GEN_51 = 3'h3 == _upperleft_T[2:0] ? allthestuff_3  : _GEN_50;
  logic [7:0] _GEN_52 = 3'h4 == _upperleft_T[2:0] ? allthestuff_4  : _GEN_51;
  logic [7:0] _GEN_53 = 3'h5 == _upperleft_T[2:0] ? allthestuff_5  : _GEN_52;
  logic [7:0] _GEN_54 = 3'h6 == _upperleft_T[2:0] ? allthestuff_6  : _GEN_53;
  logic [7:0] _GEN_55 = 3'h7 == _upperleft_T[2:0] ? allthestuff_7  : _GEN_54;
  logic [3:0] _GEN_240 = {{1'd0}, _upperleft_T[2:0]};
  logic [7:0] _GEN_56 = 4'h8 == _GEN_240 ? allthestuff_8  : _GEN_55;
  logic [7:0] _GEN_57 = 4'h9 == _GEN_240 ? allthestuff_9  : _GEN_56;
  logic [7:0] _GEN_58 = 4'ha == _GEN_240 ? allthestuff_10 : _GEN_57;
  logic [7:0] _GEN_59 = 4'hb == _GEN_240 ? allthestuff_11 : _GEN_58;
  logic [7:0] _GEN_60 = 4'hc == _GEN_240 ? allthestuff_12 : _GEN_59;
  logic [7:0] _GEN_61 = 4'hd == _GEN_240 ? allthestuff_13 : _GEN_60;
  logic [7:0] _GEN_62 = 4'he == _GEN_240 ? allthestuff_14 : _GEN_61;
  logic [7:0] _GEN_63 = 4'hf == _GEN_240 ? allthestuff_15 : _GEN_62;
  logic [4:0] _GEN_248 = {{2'd0}, _upperleft_T[2:0]};
  logic [7:0] _GEN_64 = 5'h10 == _GEN_248 ? allthestuff_16 : _GEN_63;
  logic [7:0] _GEN_65 = 5'h11 == _GEN_248 ? allthestuff_17 : _GEN_64;
  logic [7:0] _GEN_66 = 5'h12 == _GEN_248 ? allthestuff_18 : _GEN_65;
  logic [7:0] _GEN_67 = 5'h13 == _GEN_248 ? allthestuff_19 : _GEN_66;
  logic [7:0] _GEN_68 = 5'h14 == _GEN_248 ? allthestuff_20 : _GEN_67;
  logic [7:0] _GEN_69 = 5'h15 == _GEN_248 ? allthestuff_21 : _GEN_68;
  logic [7:0] _GEN_70 = 5'h16 == _GEN_248 ? allthestuff_22 : _GEN_69;
  logic [7:0] _GEN_71 = 5'h17 == _GEN_248 ? allthestuff_23 : _GEN_70;

  // zero-extend top-left and upper-right selected bytes and sum them
  logic [8:0] _GEN_256   = {{1'd0}, _GEN_71};          // top-left zero-extended
  logic [8:0] _GEN_273 = {{1'd0}, _GEN_95};           // upper-right zero-extended (from generated chain)
  logic [8:0] _toprow_T_2 = _GEN_256 + _toprow_T;      // combine top-left + top-right shifted
  logic [8:0] toprow = _toprow_T_2 + _GEN_273;        // final 9-bit top row weighted sum

  // --------------------------
  // Bottom row: down-left, down-mid, down-right
  // --------------------------
  // Primary down-mid selection (chain across 0..0x17)
  logic [7:0] _GEN_97  = 5'h1 == _downmid_T_1 ? allthestuff_1  : allthestuff_0;
  logic [7:0] _GEN_98  = 5'h2 == _downmid_T_1 ? allthestuff_2  : _GEN_97;
  logic [7:0] _GEN_99  = 5'h3 == _downmid_T_1 ? allthestuff_3  : _GEN_98;
  logic [7:0] _GEN_100 = 5'h4 == _downmid_T_1 ? allthestuff_4  : _GEN_99;
  logic [7:0] _GEN_101 = 5'h5 == _downmid_T_1 ? allthestuff_5  : _GEN_100;
  logic [7:0] _GEN_102 = 5'h6 == _downmid_T_1 ? allthestuff_6  : _GEN_101;
  logic [7:0] _GEN_103 = 5'h7 == _downmid_T_1 ? allthestuff_7  : _GEN_102;
  logic [7:0] _GEN_104 = 5'h8 == _downmid_T_1 ? allthestuff_8  : _GEN_103;
  logic [7:0] _GEN_105 = 5'h9 == _downmid_T_1 ? allthestuff_9  : _GEN_104;
  logic [7:0] _GEN_106 = 5'ha == _downmid_T_1 ? allthestuff_10 : _GEN_105;
  logic [7:0] _GEN_107 = 5'hb == _downmid_T_1 ? allthestuff_11 : _GEN_106;
  logic [7:0] _GEN_108 = 5'hc == _downmid_T_1 ? allthestuff_12 : _GEN_107;
  logic [7:0] _GEN_109 = 5'hd == _downmid_T_1 ? allthestuff_13 : _GEN_108;
  logic [7:0] _GEN_110 = 5'he == _downmid_T_1 ? allthestuff_14 : _GEN_109;
  logic [7:0] _GEN_111 = 5'hf == _downmid_T_1 ? allthestuff_15 : _GEN_110;
  logic [7:0] _GEN_112 = 5'h10 == _downmid_T_1 ? allthestuff_16 : _GEN_111;
  logic [7:0] _GEN_113 = 5'h11 == _downmid_T_1 ? allthestuff_17 : _GEN_112;
  logic [7:0] _GEN_114 = 5'h12 == _downmid_T_1 ? allthestuff_18 : _GEN_113;
  logic [7:0] _GEN_115 = 5'h13 == _downmid_T_1 ? allthestuff_19 : _GEN_114;
  logic [7:0] _GEN_116 = 5'h14 == _downmid_T_1 ? allthestuff_20 : _GEN_115;
  logic [7:0] _GEN_117 = 5'h15 == _downmid_T_1 ? allthestuff_21 : _GEN_116;
  logic [7:0] _GEN_118 = 5'h16 == _downmid_T_1 ? allthestuff_22 : _GEN_117;
  logic [7:0] _GEN_119 = 5'h17 == _downmid_T_1 ? allthestuff_23 : _GEN_118;

  // down-mid shifted by 1 (multiply by 2)
  logic [8:0] _botrow_T = {_GEN_119, 1'h0};

  // down-left and down-right selection chains
  logic [7:0] _GEN_121 = 5'h1 == _downleft_T_1 ? allthestuff_1  : allthestuff_0;
  logic [7:0] _GEN_122 = 5'h2 == _downleft_T_1 ? allthestuff_2  : _GEN_121;
  logic [7:0] _GEN_123 = 5'h3 == _downleft_T_1 ? allthestuff_3  : _GEN_122;
  logic [7:0] _GEN_124 = 5'h4 == _downleft_T_1 ? allthestuff_4  : _GEN_123;
  logic [7:0] _GEN_125 = 5'h5 == _downleft_T_1 ? allthestuff_5  : _GEN_124;
  logic [7:0] _GEN_126 = 5'h6 == _downleft_T_1 ? allthestuff_6  : _GEN_125;
  logic [7:0] _GEN_127 = 5'h7 == _downleft_T_1 ? allthestuff_7  : _GEN_126;
  logic [7:0] _GEN_128 = 5'h8 == _downleft_T_1 ? allthestuff_8  : _GEN_127;
  logic [7:0] _GEN_129 = 5'h9 == _downleft_T_1 ? allthestuff_9  : _GEN_128;
  logic [7:0] _GEN_130 = 5'ha == _downleft_T_1 ? allthestuff_10 : _GEN_129;
  logic [7:0] _GEN_131 = 5'hb == _downleft_T_1 ? allthestuff_11 : _GEN_130;
  logic [7:0] _GEN_132 = 5'hc == _downleft_T_1 ? allthestuff_12 : _GEN_131;
  logic [7:0] _GEN_133 = 5'hd == _downleft_T_1 ? allthestuff_13 : _GEN_132;
  logic [7:0] _GEN_134 = 5'he == _downleft_T_1 ? allthestuff_14 : _GEN_133;
  logic [7:0] _GEN_135 = 5'hf == _downleft_T_1 ? allthestuff_15 : _GEN_134;
  logic [7:0] _GEN_136 = 5'h10 == _downleft_T_1 ? allthestuff_16 : _GEN_135;
  logic [7:0] _GEN_137 = 5'h11 == _downleft_T_1 ? allthestuff_17 : _GEN_136;
  logic [7:0] _GEN_138 = 5'h12 == _downleft_T_1 ? allthestuff_18 : _GEN_137;
  logic [7:0] _GEN_139 = 5'h13 == _downleft_T_1 ? allthestuff_19 : _GEN_138;
  logic [7:0] _GEN_140 = 5'h14 == _downleft_T_1 ? allthestuff_20 : _GEN_139;
  logic [7:0] _GEN_141 = 5'h15 == _downleft_T_1 ? allthestuff_21 : _GEN_140;
  logic [7:0] _GEN_142 = 5'h16 == _downleft_T_1 ? allthestuff_22 : _GEN_141;
  logic [7:0] _GEN_143 = 5'h17 == _downleft_T_1 ? allthestuff_23 : _GEN_142;

  logic [8:0] _GEN_274 = {{1'd0}, _GEN_143};          // bottom-left zero-extended
  logic [8:0] _botrow_T_2 = _GEN_274 + _botrow_T;     // combine bottom-left + down-mid

  logic [7:0] _GEN_145 = 5'h1 == _downright_T_1 ? allthestuff_1  : allthestuff_0;
  logic [7:0] _GEN_146 = 5'h2 == _downright_T_1 ? allthestuff_2  : _GEN_145;
  logic [7:0] _GEN_147 = 5'h3 == _downright_T_1 ? allthestuff_3  : _GEN_146;
  logic [7:0] _GEN_148 = 5'h4 == _downright_T_1 ? allthestuff_4  : _GEN_147;
  logic [7:0] _GEN_149 = 5'h5 == _downright_T_1 ? allthestuff_5  : _GEN_148;
  logic [7:0] _GEN_150 = 5'h6 == _downright_T_1 ? allthestuff_6  : _GEN_149;
  logic [7:0] _GEN_151 = 5'h7 == _downright_T_1 ? allthestuff_7  : _GEN_150;
  logic [7:0] _GEN_152 = 5'h8 == _downright_T_1 ? allthestuff_8  : _GEN_151;
  logic [7:0] _GEN_153 = 5'h9 == _downright_T_1 ? allthestuff_9  : _GEN_152;
  logic [7:0] _GEN_154 = 5'ha == _downright_T_1 ? allthestuff_10 : _GEN_153;
  logic [7:0] _GEN_155 = 5'hb == _downright_T_1 ? allthestuff_11 : _GEN_154;
  logic [7:0] _GEN_156 = 5'hc == _downright_T_1 ? allthestuff_12 : _GEN_155;
  logic [7:0] _GEN_157 = 5'hd == _downright_T_1 ? allthestuff_13 : _GEN_156;
  logic [7:0] _GEN_158 = 5'he == _downright_T_1 ? allthestuff_14 : _GEN_157;
  logic [7:0] _GEN_159 = 5'hf == _downright_T_1 ? allthestuff_15 : _GEN_158;
  logic [7:0] _GEN_160 = 5'h10 == _downright_T_1 ? allthestuff_16 : _GEN_159;
  logic [7:0] _GEN_161 = 5'h11 == _downright_T_1 ? allthestuff_17 : _GEN_160;
  logic [7:0] _GEN_162 = 5'h12 == _downright_T_1 ? allthestuff_18 : _GEN_161;
  logic [7:0] _GEN_163 = 5'h13 == _downright_T_1 ? allthestuff_19 : _GEN_162;
  logic [7:0] _GEN_164 = 5'h14 == _downright_T_1 ? allthestuff_20 : _GEN_163;
  logic [7:0] _GEN_165 = 5'h15 == _downright_T_1 ? allthestuff_21 : _GEN_164;
  logic [7:0] _GEN_166 = 5'h16 == _downright_T_1 ? allthestuff_22 : _GEN_165;
  logic [7:0] _GEN_167 = 5'h17 == _downright_T_1 ? allthestuff_23 : _GEN_166;

  logic [8:0] _GEN_275 = {{1'd0}, _GEN_167};          // bottom-right zero-extended
  logic [8:0] botrow = _botrow_T_2 + _GEN_275;        // final 9-bit bottom row weighted sum

  // --------------------------
  // Middle column (left & right) weighted assembly
  // --------------------------
  // mid-left selection chain
  logic [7:0] _GEN_169 = 4'h1 == _midleft_T_1 ? allthestuff_1  : allthestuff_0;
  logic [7:0] _GEN_170 = 4'h2 == _midleft_T_1 ? allthestuff_2  : _GEN_169;
  logic [7:0] _GEN_171 = 4'h3 == _midleft_T_1 ? allthestuff_3  : _GEN_170;
  logic [7:0] _GEN_172 = 4'h4 == _midleft_T_1 ? allthestuff_4  : _GEN_171;
  logic [7:0] _GEN_173 = 4'h5 == _midleft_T_1 ? allthestuff_5  : _GEN_172;
  logic [7:0] _GEN_174 = 4'h6 == _midleft_T_1 ? allthestuff_6  : _GEN_173;
  logic [7:0] _GEN_175 = 4'h7 == _midleft_T_1 ? allthestuff_7  : _GEN_174;
  logic [7:0] _GEN_176 = 4'h8 == _midleft_T_1 ? allthestuff_8  : _GEN_175;
  logic [7:0] _GEN_177 = 4'h9 == _midleft_T_1 ? allthestuff_9  : _GEN_176;
  logic [7:0] _GEN_178 = 4'ha == _midleft_T_1 ? allthestuff_10 : _GEN_177;
  logic [7:0] _GEN_179 = 4'hb == _midleft_T_1 ? allthestuff_11 : _GEN_178;
  logic [7:0] _GEN_180 = 4'hc == _midleft_T_1 ? allthestuff_12 : _GEN_179;
  logic [7:0] _GEN_181 = 4'hd == _midleft_T_1 ? allthestuff_13 : _GEN_180;
  logic [7:0] _GEN_182 = 4'he == _midleft_T_1 ? allthestuff_14 : _GEN_181;
  logic [7:0] _GEN_183 = 4'hf == _midleft_T_1 ? allthestuff_15 : _GEN_182;
  logic [4:0] _GEN_276 = {{1'd0}, _midleft_T_1};
  logic [7:0] _GEN_184 = 5'h10 == _GEN_276 ? allthestuff_16 : _GEN_183;
  logic [7:0] _GEN_185 = 5'h11 == _GEN_276 ? allthestuff_17 : _GEN_184;
  logic [7:0] _GEN_186 = 5'h12 == _GEN_276 ? allthestuff_18 : _GEN_185;
  logic [7:0] _GEN_187 = 5'h13 == _GEN_276 ? allthestuff_19 : _GEN_186;
  logic [7:0] _GEN_188 = 5'h14 == _GEN_276 ? allthestuff_20 : _GEN_187;
  logic [7:0] _GEN_189 = 5'h15 == _GEN_276 ? allthestuff_21 : _GEN_188;
  logic [7:0] _GEN_190 = 5'h16 == _GEN_276 ? allthestuff_22 : _GEN_189;
  logic [7:0] _GEN_191 = 5'h17 == _GEN_276 ? allthestuff_23 : _GEN_190;

  // left column assembled using top-left partial + mid-left shifted + bottom-left
  logic [8:0] _leftcol_T   = {_GEN_191, 1'h0};         // mid-left shifted (x2)
  logic [8:0] _leftcol_T_2 = _GEN_256 + _leftcol_T;    // add top-left partial
  logic [8:0] leftcol     = _leftcol_T_2 + _GEN_274;   // final 9-bit left column sum

  // mid-right selection chain
  logic [7:0] _GEN_193 = 4'h1 == _midright_T_1 ? allthestuff_1  : allthestuff_0;
  logic [7:0] _GEN_194 = 4'h2 == _midright_T_1 ? allthestuff_2  : _GEN_193;
  logic [7:0] _GEN_195 = 4'h3 == _midright_T_1 ? allthestuff_3  : _GEN_194;
  logic [7:0] _GEN_196 = 4'h4 == _midright_T_1 ? allthestuff_4  : _GEN_195;
  logic [7:0] _GEN_197 = 4'h5 == _midright_T_1 ? allthestuff_5  : _GEN_196;
  logic [7:0] _GEN_198 = 4'h6 == _midright_T_1 ? allthestuff_6  : _GEN_197;
  logic [7:0] _GEN_199 = 4'h7 == _midright_T_1 ? allthestuff_7  : _GEN_198;
  logic [7:0] _GEN_200 = 4'h8 == _midright_T_1 ? allthestuff_8  : _GEN_199;
  logic [7:0] _GEN_201 = 4'h9 == _midright_T_1 ? allthestuff_9  : _GEN_200;
  logic [7:0] _GEN_202 = 4'ha == _midright_T_1 ? allthestuff_10 : _GEN_201;
  logic [7:0] _GEN_203 = 4'hb == _midright_T_1 ? allthestuff_11 : _GEN_202;
  logic [7:0] _GEN_204 = 4'hc == _midright_T_1 ? allthestuff_12 : _GEN_203;
  logic [7:0] _GEN_205 = 4'hd == _midright_T_1 ? allthestuff_13 : _GEN_204;
  logic [7:0] _GEN_206 = 4'he == _midright_T_1 ? allthestuff_14 : _GEN_205;
  logic [7:0] _GEN_207 = 4'hf == _midright_T_1 ? allthestuff_15 : _GEN_206;
  logic [4:0] _GEN_286 = {{1'd0}, _midright_T_1};
  logic [7:0] _GEN_208 = 5'h10 == _GEN_286 ? allthestuff_16 : _GEN_207;
  logic [7:0] _GEN_209 = 5'h11 == _GEN_286 ? allthestuff_17 : _GEN_208;
  logic [7:0] _GEN_210 = 5'h12 == _GEN_286 ? allthestuff_18 : _GEN_209;
  logic [7:0] _GEN_211 = 5'h13 == _GEN_286 ? allthestuff_19 : _GEN_210;
  logic [7:0] _GEN_212 = 5'h14 == _GEN_286 ? allthestuff_20 : _GEN_211;
  logic [7:0] _GEN_213 = 5'h15 == _GEN_286 ? allthestuff_21 : _GEN_212;
  logic [7:0] _GEN_214 = 5'h16 == _GEN_286 ? allthestuff_22 : _GEN_213;
  logic [7:0] _GEN_215 = 5'h17 == _GEN_286 ? allthestuff_23 : _GEN_214;

  // right column assembled using top-left partial + mid-right shifted + bottom-right
  logic [8:0] _rightcol_T = {_GEN_215, 1'h0};         // mid-right shifted (x2)
  logic [8:0] _rightcol_T_2 = _GEN_256 + _rightcol_T; // add top-left partial
  logic [8:0] rightcol    = _rightcol_T_2 + _GEN_275; // final 9-bit right column sum

// -----------------------------------------------------------------------------
// 5) Sobel vertical/horizontal products and final outputs
//    Compute absolute differences for vertical (left - right) and horizontal
//    (top - bottom) gradient components. Truncate to 8 bits and sum to form
//    the final Sobel magnitude approximation in io_outval. Debug outputs
//    expose the intermediate 8-bit truncated products.
// -----------------------------------------------------------------------------
  // Compute signed/absolute-like differences in 9-bit domain, then choose
  // the absolute difference by comparing operands and selecting the correct
  // subtraction direction.
  logic [8:0] _vertproduct_T_1 = leftcol - rightcol;
  logic [8:0] _vertproduct_T_3 = rightcol - leftcol;
  logic [8:0] _GEN_216 = leftcol < rightcol ? _vertproduct_T_3 : _vertproduct_T_1;

  logic [8:0] _horiproduct_T_1 = toprow - botrow;
  logic [8:0] _horiproduct_T_3 = botrow - toprow;
  logic [8:0] _GEN_217 = toprow < botrow ? _horiproduct_T_3 : _horiproduct_T_1;

  // Truncate the 9-bit absolute differences to 8 bits (LSB part)
  logic [7:0] vertproduct = _GEN_216[7:0];
  logic [7:0] horiproduct = _GEN_217[7:0];

  // Final outputs:
  // - io_outval: sum of truncated vertical + horizontal contributions (Sobel magnitude approx)
  // - debug outputs present the individual truncated components
  assign io_outval = vertproduct + horiproduct;
  assign io_horizontaldebug = _GEN_217[7:0];
  assign io_verticaldebug = _GEN_216[7:0];

  // io_c special-case: if io_indexOut == 5'h17 return allthestuff_23, else use chain result
  assign io_c = 5'h17 == io_indexOut ? allthestuff_23 : _GEN_22;
endmodule
