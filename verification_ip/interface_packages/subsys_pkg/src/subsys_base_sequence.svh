// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class subsys_base_sequence extends uvm_sequence;

  typedef subsys_seq_item#(DW_TOP,N_TOP) item_t;

  rand int num;
  constraint c_num { soft num inside {[1:20]}; }
  int count=0;

  `uvm_object_utils(subsys_base_sequence)

  function new(string name="");
    super.new(name);
  endfunction

   virtual task body();
     item_t m_item; //
     for (int i = 0; i < num; i++) begin
       m_item = item_t::type_id::create($sformatf("m_item_%0d", i));
       `uvm_info("SEQ", $sformatf("about to start_item %0d", i), UVM_LOW)
       start_item(m_item);
       `uvm_info("SEQ", $sformatf("returned from start_item %0d", i), UVM_LOW)
       if (!(m_item.randomize() )) begin
         `uvm_error(get_type_name(), $sformatf("randomization failed at %0d item", i))
       end
       buildC(m_item.A, m_item.B, m_item.M, m_item.C);
       finish_item(m_item);
     $display("--- [%0d]sequence_item ---", i);
     end
   endtask
   virtual function void buildC(
     logic signed [DW_TOP-1:0] A[0:N_TOP-1][],
     logic signed [DW_TOP-1:0] B[][0:N_TOP-1],
     int M,
     ref logic signed [2*DW_TOP-1:0] C[N_TOP][N_TOP]
   );

     foreach (C[i,j])   C[i][j]   = '0;
     for (int j = 0; j < N_TOP; j++) begin // A row
       for (int l = 0; l < N_TOP; l++) begin // B col
         for (int k = 0; k < M; k++) begin // A col == B row
               C[j][l] =C[j][l]+ A[j][k] * B[k][l];
         end
       end
     end
  endfunction

endclass

