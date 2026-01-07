`timescale 1ns / 10ps
import uvm_pkg::*;
`include "uvm_macros.svh"
import systolica_pkg::*;       // env/agent/seq_item 
import systolica_env_pkg::*;   // systolica_test 
import systolica_cfg_pkg::*;
import dpi_pkg::*;   //  

module top();
bit  clk;
bit  rst_n = 1'b0;

systolica_if#(DW_TOP,N_TOP) vif(clk,rst_n);
systolic_array#(DW_TOP,N_TOP) s_array(
.rst_n(rst_n),
.clk(clk),
.c_din(vif.c_din),
.a_din(vif.a_din),
.b_din(vif.b_din),
.in_valid(vif.in_valid),
.c_dout(vif.c_dout),
.out_valid(vif.out_valid)
);
// ****************************************************************************
// Clock generator// Reset generator
initial 
begin
clk =0;
#113 rst_n=1'b1;
end
always clk_gen:
begin
	#10 clk = ~clk;
end:clk_gen
// ****************************************************************************
initial rst_gen: 
begin
//uvm_config_db#(virtual systolica_if#(DW_TOP,N_TOP))::set(null,"uvm_test_top","vif",vif);
uvm_config_db#(virtual systolica_if#(DW_TOP,N_TOP))::set(null,"*","vif",vif);
run_test("");
end
//TODO// ****************************************************************************
//TODO  //DPI
`ifdef USE_SC
  always @(posedge clk) begin
    dpi_hello(20.0);  // 
  end
`endif
  //initial begin
  //  dpi_hello();  // 
  //end
//****************************************************************************

logic in_window;
always_ff @(posedge clk or negedge rst_n) begin
  if (!rst_n) in_window <= 1'b0;
  else begin
    if (!in_window) begin
      if ($rose(vif.tb_cout_start)) in_window <= 1'b1;
    end else begin
      if ($rose(vif.out_valid)) in_window <= 1'b0; // second edge closes window
    end
  end
end
genvar gi;
generate
  for (gi = 0; gi < N_TOP; gi++) begin : gen_cout_zero
    assert property (@(posedge clk) disable iff(!rst_n)
      (!in_window) |-> (vif.c_dout[gi] == '0)
    );
  end
endgenerate

assert property (@(posedge clk) disable iff(!rst_n)
  $rose(vif.in_valid) |-> ##1 !vif.in_valid
);
assert property (@(posedge clk) disable iff(!rst_n)
  $rose(vif.out_valid) |-> ##1 !vif.out_valid
);
assert property (@(posedge clk) disable iff(!rst_n)
  $rose(vif.in_valid) |-> ##(2*N_TOP) $rose(vif.out_valid)
);

property reset_a;
  @(posedge clk) (!rst_n) |-> ##[1:$] rst_n;
endproperty
assert property(reset_a);

endmodule
