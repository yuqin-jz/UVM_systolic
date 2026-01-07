// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

package dpi_pkg;
`ifdef USE_SC
  import uvm_pkg::*;
  import "DPI-C" context task sa_model_item(input int M, input int delay);
  import "DPI-C" context task dpi_hello(input real ns);   // 新增
  import "DPI-C" context task sa_model_AB_int(
    input  int rows,
    input  int cols,
    input  int A_int[][],
    input  int B_int[][],
    input  int M,
    input  int delay
  );
`endif
endpackage

