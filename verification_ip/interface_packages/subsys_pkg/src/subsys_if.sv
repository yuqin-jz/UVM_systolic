// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

`timescale 1ns / 10ps
interface subsys_if # (parameter DIN_WIDTH = 8, parameter N = 4, parameter BUS_WIDTH = 2*DIN_WIDTH*N) 
( input bit sr_clk,
  input bit sys_clk,
  input bit rst_n
);
  logic[7:0] M_minus_one;
  logic signed [BUS_WIDTH-1:0] din;
  logic wr_fifo;
  logic rd_fifo;
  logic in_fifo_full;
  logic signed [BUS_WIDTH-1:0] dout;
  logic out_fifo_empty; 


  always@(posedge rst_n or negedge rst_n) begin
    M_minus_one<=0;
    din<=0;
    wr_fifo<=0;
    rd_fifo<=0;
    //in_fifo_full<=0;
    //dout<=0;
    //out_fifo_empty<=0;
  end
endinterface
