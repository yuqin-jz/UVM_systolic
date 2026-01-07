// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

`timescale 1ns / 10ps
import uvm_pkg::*;
`include "uvm_macros.svh"
import subsys_pkg::*;       
import subsys_env_pkg::*;   
import subsys_cfg_pkg::*;
module top();
bit  sys_clk;
bit  sr_clk;
bit  rst_n = 1'b0;

subsys_if#(DW_TOP,N_TOP) vif(sr_clk, sys_clk,rst_n);
sub_sys#(DW_TOP,N_TOP) s_sys(
.rst_n(rst_n),
.sys_clk(sys_clk),
.sr_clk(sr_clk),
.M_minus_one(vif.M_minus_one),
.din(vif.din),
.wr_fifo(vif.wr_fifo),
.rd_fifo(vif.rd_fifo),
.in_fifo_full(vif.in_fifo_full),
.dout(vif.dout),
.out_fifo_empty(vif.out_fifo_empty)
);
// ****************************************************************************
// Clock generator// Reset generator
initial 
begin
  sys_clk = 0;
  sr_clk = 0;
#113 rst_n=1'b1;
end
//initial begin
//  //forever #($urandom_range(18,22)) sys_clk = ~sys_clk;
//  forever #10 sys_clk = ~sys_clk;
//end
//
//initial begin
//  //forever #($urandom_range(9,11)) sr_clk = ~sr_clk;
//  forever #20 sr_clk = ~sr_clk;
//end
always sysclk_gen:
begin
	#10 sys_clk = ~sys_clk;
end:sysclk_gen
always clk_gen:
begin
	#20 sr_clk = ~sr_clk;
end:clk_gen

// ****************************************************************************
// ****************************************************************************
initial rst_gen: 
begin
uvm_config_db#(virtual subsys_if#(DW_TOP,N_TOP))::set(null,"*","vif",vif);
run_test("");
end
// ****************************************************************************
//TEMPproperty valid_chk;
//TEMP   @(posedge sys_clk) $rose(vif.in_valid) |-> ## N_TOP $rose(vif.in_valid) ;
//TEMPendproperty
//TEMPassert property(valid_chk);

property reset_sys;
   @(posedge sys_clk) rst_n |-> ## [1:$] !rst_n ;
endproperty
property reset_sr;
   @(posedge sr_clk) rst_n |-> ## [1:$] !rst_n ;
endproperty
assert property(reset_sys);
assert property(reset_sr);

endmodule
