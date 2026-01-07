// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_monitor_coverage extends uvm_subscriber #(systolica_seq_item_t);
  `uvm_component_utils(systolica_monitor_coverage)

  localparam int     WC     = 2*DW_TOP;
  localparam longint ONE = longint'(1);
  localparam longint MAXP_C =  (ONE<<<(WC-1)) - 1;
  localparam longint MINN_C = -(ONE<<<(WC-1));

  covergroup cg_c with function sample (logic signed [WC-1:0] v);
    option.per_instance = 1;
    cp_C: coverpoint v {
      bins zero   = {0};
      bins plus1  = {1};
      bins minus1 = {-1};
      bins maxp   = {MAXP_C};
      bins minn   = {MINN_C};

      bins near_max = {[MAXP_C-3:MAXP_C-1]};
      bins near_min = {[MINN_C+1:MINN_C+3]};

      bins pos_small = {[2 : (ONE<<<(WC-3))]};
      bins pos_mid   = {[(ONE<<<(WC-3))+1 : (ONE<<<(WC-2))]};
      bins pos_large = {[(ONE<<<(WC-2))+1 : MAXP_C-4]};

      bins neg_large = {[MINN_C+4 : - (ONE<<<(WC-2)) - 1]};
      bins neg_mid   = {[-(ONE<<<(WC-2)) : -((ONE<<<(WC-3))+1)]};
      bins neg_small = {[-(ONE<<<(WC-3)) : -2]};

      bins other = default;
    }
  endgroup

  function new(string name="systolica_monitor_coverage", uvm_component parent=null);
    super.new(name, parent);
    cg_c = new();
  endfunction

  virtual function void write (systolica_seq_item_t t);
    foreach (t.C_outq[i, j]) cg_c.sample(t.C_q[i][j]);
  endfunction
function void report_phase(uvm_phase phase);
  super.report_phase(phase);
  `uvm_info("COV",
    $sformatf("cg_c C_out coverage = %0.2f%%", cg_c.get_inst_coverage()),
    UVM_NONE)
endfunction


endclass

