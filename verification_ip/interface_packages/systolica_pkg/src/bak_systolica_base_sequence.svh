// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_base_sequence extends uvm_sequence;

  typedef systolica_seq_item#(DW_TOP,N_TOP) item_t;

  rand int num;
  constraint c_num { soft num inside {[1:20]}; }

  `uvm_object_utils(systolica_base_sequence)

  function new(string name="");
    super.new(name);
  endfunction

  virtual task body();
    item_t m_item; // 
    for (int i = 0; i < num; i++) begin
      m_item = item_t::type_id::create($sformatf("m_item_%0d", i));
      start_item(m_item);
      if (!(m_item.randomize() with { M > N; })) begin
        `uvm_error(get_type_name(), $sformatf("randomization failed at %0d item", i))
      end
      buildBq(m_item.B, m_item.M, m_item.B_q);
      buildAq(m_item.A, m_item.M, m_item.A_q);
      buildCq(m_item.A, m_item.B, m_item.M, m_item.C_q);
      buildC(m_item.A, m_item.B, m_item.M, m_item.C);
      finish_item(m_item);
    end
  endtask

  virtual function void buildBq(
    logic [DW_TOP-1:0] B[][0:N_TOP-1],
    int M,
    ref logic [DW_TOP-1:0] B_q[][0:N_TOP-1]
  );
    int fold_num = cal_fold(M);
  endfunction

  virtual function void buildAq(
    logic [DW_TOP-1:0] A[0:N_TOP-1][],
    int M,
    ref logic [DW_TOP-1:0] A_q[][0:N_TOP-1]
  );
    int fold_num = cal_fold(M);
  endfunction

  virtual function void buildCq(
    logic [DW_TOP-1:0] A[0:N_TOP-1][],
    logic [DW_TOP-1:0] B[][0:N_TOP-1],
    int M,
    ref logic [2*DW_TOP-1:0] C_q[][0:N_TOP-1]
  );
    int fold_num = cal_fold(M);
  endfunction

  virtual function void buildC(
    logic [DW_TOP-1:0] A[0:N_TOP-1][],
    logic [DW_TOP-1:0] B[][0:N_TOP-1],
    int M,
    ref logic [2*DW_TOP-1:0] C[N_TOP][N_TOP]
  );
    int fold_num = cal_fold(M);
  endfunction

  function int cal_fold(int M);
    return (M % N_TOP == 0) ? (M / N_TOP) : (M / N_TOP + 1);
  endfunction
endclass

