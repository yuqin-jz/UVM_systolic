// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_largeM_sequence extends systolica_base_sequence;

  `uvm_object_utils(systolica_largeM_sequence)

  function new(string name="");
    super.new(name);
  endfunction

  virtual task body();
    super.body();
  endtask

  // ------------------ buildBq ------------------
  virtual function void buildBq(
    logic [DW_TOP-1:0] B[][0:N_TOP-1],
    int M,
    ref logic [DW_TOP-1:0] B_q[][0:N_TOP-1]
  );
    int fold_num = cal_fold(M); // from parent
    logic [DW_TOP-1:0] t_B_q[][0:N_TOP-1] = new[fold_num*N_TOP];
    B_q = new[fold_num*N_TOP + N_TOP - 1];

    foreach (B_q[i,j])   B_q[i][j]   = '0;
    foreach (t_B_q[i,j]) t_B_q[i][j] = '0;

    for (int i = 0; i < fold_num; i++) begin
      int t_N_TOP = ((i == fold_num-1) && (fold_num != 1)) ? (M % N_TOP) : N_TOP;
      for (int j = 0; j < t_N_TOP; j++) begin
        `uvm_info("INFO",$sformatf("LargeSeq i=%d, j=%d, t_B_Q[%d]=%p  B[%d]=%p ",i,j,((1 + i*2)*N_TOP - 1) - (i*N_TOP+j),t_B_q[((1 + i*2)*N_TOP - 1) - (i*N_TOP+j)],i*N_TOP+j,B[i*N_TOP+j]), UVM_MEDIUM);
        t_B_q[((1 + i*2)*N_TOP - 1) - (i*N_TOP+j)] = B[i*N_TOP+j];
      end
    end

    // diagonal
    for (int j = 0; j < N_TOP; j++) begin
      for (int i = 0; i < t_B_q.size(); i++) begin
        B_q[i + j][j] = t_B_q[i][j];
      end
    end
  endfunction

  // ------------------ buildAq ------------------
  virtual function void buildAq(
    logic [DW_TOP-1:0] A[0:N_TOP-1][],
    int M,
    ref logic [DW_TOP-1:0] A_q[][0:N_TOP-1]
  );
    int fold_num = cal_fold(M);
    logic [DW_TOP-1:0] t_A_q[][0:N_TOP-1] = new[fold_num*N_TOP];
    A_q = new[fold_num*N_TOP + M% N_TOP -1]; // 

    foreach (A_q[i,j])   A_q[i][j]   = '0;
    foreach (t_A_q[i,j]) t_A_q[i][j] = '0;

    for (int i = 0; i < fold_num; i++) begin
      int t_N_TOP = ((i == fold_num-1) && (fold_num != 1)) ? (M % N_TOP) : N_TOP;
      for (int j = 0; j < N_TOP; j++) begin // row
        for (int k = 0; k < t_N_TOP; k++) begin // col
          t_A_q[i*N_TOP+j][k] = A[j][i*N_TOP + k];
        end
      end
    end

    for (int j = 0; j < N_TOP; j++) begin
      for (int i = 0; i < t_A_q.size(); i++) begin
        A_q[i + j][j] = t_A_q[i][j];
      end
    end
  endfunction

  // ------------------ buildCq ------------------
  virtual function void buildCq(
    logic [DW_TOP-1:0] A[0:N_TOP-1][],
    logic [DW_TOP-1:0] B[][0:N_TOP-1],
    int M,
    ref logic [2*DW_TOP-1:0] C_q[][0:N_TOP-1]
  );
    int fold_num = cal_fold(M);
    logic [2*DW_TOP-1:0] t_C_q[][0:N_TOP-1] = new[fold_num*N_TOP];
    C_q = new[fold_num*N_TOP + N_TOP - 1]; //

    foreach (C_q[i,j])   C_q[i][j]   = '0;
    foreach (t_C_q[i,j]) t_C_q[i][j] = '0;

    for (int i = 0; i < fold_num-1; i++) begin
      int t_N_TOP = ((i == fold_num-1) && (fold_num != 1)) ? (M % N_TOP) : N_TOP;
      for (int j = 0; j < N_TOP; j++) begin // A row
        for (int l = 0; l < N_TOP; l++) begin // B col
          for (int k = 0; k < t_N_TOP; k++) begin // A col == B row
            int A_col = i*N_TOP + k;
            if(k==0)begin
                t_C_q[(i+1)*N_TOP + j ][l] =t_C_q[(i+1)*N_TOP + j][l]+ A[j][A_col] * B[A_col][l];
	    end	
            else begin
                t_C_q[(i+1)*N_TOP + j ][l] += A[j][A_col] * B[A_col][l];
	    end	
	  end
	    `uvm_info("SHAPE t_C_q",$sformatf(" t_C_q[%d][%d]=%d",(i+1)*N_TOP + j,l,t_C_q[(i+1)*N_TOP + j ][l]), UVM_MEDIUM)
	end
      end
	
    end

    for (int j = 0; j < N_TOP; j++) begin
      for (int i = 0; i < t_C_q.size(); i++) begin
        C_q[i + j][j] = t_C_q[i][j];
      end
    end
  endfunction
  virtual function void buildC(
    logic [DW_TOP-1:0] A[0:N_TOP-1][],
    logic [DW_TOP-1:0] B[][0:N_TOP-1],
    int M,
    ref logic [2*DW_TOP-1:0] C[N_TOP][N_TOP]
  );
    foreach (C[i,j])   C[i][j]   = '0;
    for (int i = 0; i < N_TOP; i++) begin//A row
      for (int k = 0; k < N_TOP; k++) begin // B col 
        for (int j = 0; j < M; j++) begin // A col/B row
            C[i][k]=C[i][k]+A[i][j]*B[j][k];
	    //`uvm_info("SHAPE seq_item",$sformatf(" C[%d][%d]=%d",i,k,C[i][k]), UVM_MEDIUM)
	end
      end
    end
  endfunction

endclass : systolica_largeM_sequence

