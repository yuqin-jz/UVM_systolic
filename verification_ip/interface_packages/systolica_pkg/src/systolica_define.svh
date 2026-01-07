// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.


  typedef struct {
	logic signed [DW_TOP-1:0] data[$][0:N_TOP-1];
	int head;
	int tail;
	int M;
	int M_cnt;
	int delay;
	int id;
  } item_blk;
  typedef struct {
	logic signed [2*DW_TOP-1:0] data[$][0:N_TOP-1];
	int head;
	int tail;
	int M;
	int M_cnt;
	int delay;
	int id;
  } Citem_blk;
  typedef logic signed [DW_TOP-1:0] data_blk[0:N_TOP-1];
  typedef logic signed [2*DW_TOP-1:0] Cdata_blk[0:N_TOP-1];
typedef systolica_seq_item#(DW_TOP, N_TOP) systolica_seq_item_t;
typedef logic signed [DW_TOP-1:0] one_input;
typedef logic signed [2*DW_TOP-1:0] one_output;
