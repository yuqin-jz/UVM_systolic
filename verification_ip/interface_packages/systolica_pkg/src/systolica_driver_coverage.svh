// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_driver_coverage extends uvm_subscriber #(systolica_seq_item_t);
  `uvm_component_utils(systolica_driver_coverage)
  logic [7:0] M;
  localparam int     W      = DW_TOP;
  localparam longint ONE = longint'(1);
  localparam longint MAXP =  (ONE <<< (W-1)) - 1;
  localparam longint MINN = -(ONE <<< (W-1));


  localparam int     WC     = 2*DW_TOP;
  localparam longint MAXP_C =  (ONE <<<(WC-1)) - 1;
  localparam longint MINN_C = -(ONE <<<(WC-1));

  covergroup cg_M;
    option.per_instance = 1;
    cp_M: coverpoint M {
	bins s_N = {[1:N_TOP-1]};
	bins e_N = {N_TOP};
	bins l_N = {[N_TOP+1:(1<<8-1)]};
  }
  endgroup
  covergroup cg_a with function sample (logic signed [W-1:0] v);
    option.per_instance = 1;
    cp_A: coverpoint v {
      bins zero   = {0};
      bins plus1  = {1};
      bins minus1 = {-1};
      bins maxp   = {MAXP};
      bins minn   = {MINN};

      bins near_max = {[MAXP-3:MAXP-1]};
      bins near_min = {[MINN+1:MINN+3]};

      bins pos_small = {[2 : (ONE<<<(W-3))]};
      bins pos_mid   = {[(ONE<<<(W-3))+1 : (ONE<<<(W-2))]};
      bins pos_large = {[(ONE<<<(W-2))+1 : MAXP-4]};

      bins neg_large = {[MINN+4 : - (ONE<<<(W-2)) - 1]};
      bins neg_mid   = {[-(ONE<<<(W-2)) : -((ONE<<<(W-3))+1)]};
      bins neg_small = {[-(ONE<<<(W-3)) : -2]};

      bins other = default;
    }
  endgroup

  covergroup cg_b with function sample (logic signed [W-1:0] v);
    option.per_instance = 1;
    cp_B: coverpoint v {
      bins zero   = {0};
      bins plus1  = {1};
      bins minus1 = {-1};
      bins maxp   = {MAXP};
      bins minn   = {MINN};

      bins near_max = {[MAXP-3:MAXP-1]};
      bins near_min = {[MINN+1:MINN+3]};

      bins pos_small = {[2 : (ONE<<<(W-3))]};
      bins pos_mid   = {[(ONE<<<(W-3))+1 : (ONE<<<(W-2))]};
      bins pos_large = {[(ONE<<<(W-2))+1 : MAXP-4]};

      bins neg_large = {[MINN+4 : - (ONE<<<(W-2)) - 1]};
      bins neg_mid   = {[-(ONE<<<(W-2)) : -((ONE<<<(W-3))+1)]};
      bins neg_small = {[-(ONE<<<(W-3)) : -2]};

      bins other = default;
    }
  endgroup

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

  function new(string name="systolica_driver_coverage", uvm_component parent=null);
    super.new(name, parent);
    cg_a = new();
    cg_b = new();
    cg_c = new();
  endfunction

  virtual function void write (systolica_seq_item_t t);
    foreach (t.A[i, j]) cg_a.sample(t.A[i][j]);
    foreach (t.B[i, j]) cg_b.sample(t.B[i][j]);
    foreach (t.C_q[i, j]) cg_c.sample(t.C_q[i][j]);
    M=t.M;
  endfunction
function void report_phase(uvm_phase phase);
  super.report_phase(phase);
  `uvm_info("COV",
    $sformatf("cg_a coverage = %0.2f%%", cg_a.get_inst_coverage()),
    UVM_NONE)

  `uvm_info("COV",
    $sformatf("cg_b coverage = %0.2f%%", cg_b.get_inst_coverage()),
    UVM_NONE)

  `uvm_info("COV",
    $sformatf("cg_c coverage = %0.2f%%", cg_c.get_inst_coverage()),
    UVM_NONE)
endfunction


endclass

