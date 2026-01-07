// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

`timescale 1ns / 10ps
interface systolica_if       #(
      parameter DIN_WIDTH = 8,
      parameter N=4
      )
( input bit clk,
  input bit rst_n
);
  logic signed [DIN_WIDTH-1:0]   a_din [0:N-1];
  logic signed [DIN_WIDTH-1:0]   b_din [0:N-1];
  logic signed [2*DIN_WIDTH-1:0] c_din [0:N-1];
  logic in_valid;
  logic signed [2*DIN_WIDTH-1:0] c_dout[0:N-1];
  logic out_valid;

  logic tb_cout_start;
  //logic tb_cin_start;
  //logic tb_cout_end;
  //logic tb_ain_start;
  //logic tb_bin_start;

  //modport dut_port (
  //    input  clk, rst_n,
  //    input  a_din, b_din, c_din, in_valid,
  //    output c_dout, out_valid
  //  );
  //
  //  // driver
  //modport initiator_port (
  //    input  clk, rst_n,
  //    output a_din, b_din, c_din, in_valid,
  //    output tb_cin_start,tb_ain_start,tb_bin_start,
  //    input  c_dout, out_valid
  //);
  //
  //  // monitor
  //modport monitor_port (
  //    input  clk, rst_n,
  //    input  a_din, b_din, c_din, in_valid,
  //    input  c_dout, out_valid,
  //    input  tb_cin_start,tb_ain_start,tb_bin_start
  //);
  //
  //  //optional
  //  clocking mon_cb @(posedge clk);
  //  input  #1step rst_n;
  //  input  #1step in_valid, out_valid;
  //  input  #1step a_din, b_din, c_din;
  //  input  #1step c_dout;
  //  input  #1step tb_cout_start;
  //endclocking

  always@(posedge rst_n or negedge rst_n)
  begin
    for(int i=0;i<N;i++)begin
      c_din[i]<=0;
      b_din[i]<=0;
      a_din[i]<=0;
    end
    in_valid<=0;
    //tb_cin_start<=0;
    tb_cout_start<=0;
    //tb_ain_start<=0;
    //tb_bin_start<=0;
  end
  //modport initiator_port(
  //    input bit clk,
  //    input bit rst_n,
  //    output logic [2*DIN_WIDTH-1:0] c_din[0:N-1], 
  //    output logic [DIN_WIDTH-1:0] a_din[0:N-1],
  //    output logic [DIN_WIDTH-1:0] b_din[0:N-1],
  //    output logic in_valid,
  //    input logic [2*DIN_WIDTH-1:0] c_dout[N-1:0],
  //    input logic out_valid
  //);
  //input logic [2*DIN_WIDTH-1:0] c_din[0:N-1], // The partial_sum input data of first row PEs. On top level, it can be connected to c_dout of last row PEs systolic_array
  //input logic [DIN_WIDTH-1:0] a_din[0:N-1], // N elements data of A matrix （column number）, assuming each element is DIN_WIDTH bits Signed data
  //input logic [DIN_WIDTH-1:0] b_din[0:N-1], // N elements data of B matrix（row number）, assuming each element is DIN_WIDTH bits Signed data
  //input logic in_valid, // Toggle to be high to indicates last elements data of A matrix and B matrix are ready (each M clock cycle
  //output logic [2*DIN_WIDTH-1:0] c_dout[N-1:0], // N (number of column of PEs mesh) Elements data of output C matrix, each element is 2*DIN_WIDTH bits
  //output logic out_valid // Toggle to be high to indicates last elements data of C matrix output data are ready (each M clock cycle
endinterface
