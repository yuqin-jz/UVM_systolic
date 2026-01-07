// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_seq_item#(int DIN_WIDTH,int N) extends uvm_sequence_item;
  rand logic[7:0] M;
  rand int delay;
  logic last;
  rand logic signed [DIN_WIDTH-1:0] B[][0:N-1];
  rand logic signed [DIN_WIDTH-1:0] A[0:N-1][];//A^T
  logic signed [2*DIN_WIDTH-1:0] C[N][N];
  logic signed [2*DIN_WIDTH-1:0] C_q[][0:N-1];
  logic signed [2*DIN_WIDTH-1:0] C_outq[][0:N-1];
  logic signed [DIN_WIDTH-1:0] B_q[][0:N-1];
  logic signed [DIN_WIDTH-1:0] A_q[][0:N-1];
  constraint c_a1{
     M >0;
  }
  constraint c_a2{
     soft  M dist { [1:N-1]  := 10, [N:N]    := 15, [N+1:10*N] := 20 };
  }
  constraint b_size{
     B.size()==M;
     solve M before B;
  }
  constraint a_size{
     foreach(A[i]) A[i].size()==M;
     solve M before A;
  }
  constraint c_delay{
	soft delay inside {[0:2*N]};
  }
  `uvm_object_param_utils_begin(systolica_seq_item#(DIN_WIDTH,N))
    `uvm_field_int(M,UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name="");
    super.new(name);
  endfunction

  virtual function string convert2string();
     return {super.convert2string(),$sformatf(" M=%d ",M )};
  endfunction
  local function void print_2dq(uvm_printer p, string tag, logic signed [DIN_WIDTH-1:0] q[][0:N-1]);
    p.print_array_header(tag, q.size(), "");
    foreach (q[i]) begin
      string row = "";
      for (int j = 0; j < N; j++) begin
        row = { row, $sformatf("%6d", $signed(q[i][j])),   
		(j == N-1) ? "" : " "
                  };
      end
      p.print_string($sformatf("[%0d]", i), row);
    end
    p.print_array_footer(q.size()); 
  endfunction
  local function void print_C2dq(uvm_printer p, string tag, logic signed [2*DIN_WIDTH-1:0] q[][0:N-1]);
    p.print_array_header(tag, q.size(), "");
    foreach (q[i]) begin
      string row = "";
      for (int j = 0; j < N; j++) begin
        row = { row, $sformatf("%6d", $signed(q[i][j])), 
		(j == N-1) ? "" : " "
                  };
      end
      p.print_string($sformatf("[%0d]", i), row);
    end
    p.print_array_footer(q.size()); 
  endfunction

  local function void print_A(uvm_printer p, string tag, logic signed [DIN_WIDTH-1:0] q[0:N-1][]);
    p.print_array_header(tag, $size(q), "");
    foreach (q[i]) begin
      string row = "";
      for (int j = 0; j < q[0].size(); j++) begin
        row = { row, $sformatf("%6d", $signed(q[i][j])),
		(j == N-1) ? "" : " "
                  };
      end
      p.print_string($sformatf("[%0d]", i), row);
    end
    p.print_array_footer($size(q)); 
  endfunction
  local function void print_B(uvm_printer p, string tag, logic signed [DIN_WIDTH-1:0] q[][0:N-1]);
    p.print_array_header(tag, q.size(), "");
    foreach (q[i]) begin
      string row = "";
      for (int j = 0; j < $size(q[0]); j++) begin
        row = { row, $sformatf("%6d", $signed(q[i][j])),
		(j == N-1) ? "" : " "
                  };
      end
      p.print_string($sformatf("[%0d]", i), row);
    end
    p.print_array_footer(q.size()); 
  endfunction
  local function void print_Cdq(uvm_printer p, string tag, logic signed [2*DIN_WIDTH-1:0] q[][]);
    p.print_array_header(tag, q.size(), "");
    foreach (q[i]) begin
      string row = "";
      for (int j = 0; j < q[0].size(); j++) begin
        row = { row, $sformatf("%6d", $signed(q[i][j])),
		(j == N-1) ? "" : " "
                  };
      end
      p.print_string($sformatf("[%0d]", i), row);
    end
    p.print_array_footer(q.size()); 
  endfunction
  local function void print_C(uvm_printer p, string tag, logic signed[2*DIN_WIDTH-1:0] q[N][N]);
    p.print_array_header(tag, $size(q), "");
    foreach (q[i]) begin
      string row = "";
      for (int j = 0; j < $size(q); j++) begin
        row = { row, $sformatf("%6d", $signed(q[i][j])),
		(j == N-1) ? "" : " "
                  };
      end
      p.print_string($sformatf("[%0d]", i), row);
    end
    p.print_array_footer($size(q)); 
  endfunction

  virtual function void do_print(uvm_printer printer);
    super.do_print(printer);
    printer.print_int("M", M, 32, UVM_DEC);
    print_A(printer, "A", A);
    print_B(printer, "B", B);
    print_C(printer, "C", C);
    print_2dq(printer, "A_q", A_q);
    print_2dq(printer, "B_q", B_q);
    print_C2dq(printer, "C_q", C_q);
    print_C2dq(printer, "C_outq", C_outq);
  endfunction

// --------------------------------------------------
  virtual function bit do_compare(uvm_object rhs, uvm_comparer comparer);
    systolica_seq_item#(DIN_WIDTH,N) rhs_;
    int fold_num=0;
    bit result = 1;

    if (!super.do_compare(rhs, comparer))
      result = 0;

    if (!$cast(rhs_, rhs)) begin
      `uvm_error(get_type_name(), "do_compare: cast to systolica_seq_item failed")
      return 0;
    end

    // -------- M ----------
    if (M != rhs_.M) begin
      `uvm_error(get_type_name(),
                 $sformatf("M mismatch: exp=%0d act=%0d", rhs_.M, M))
      result = 0;
    end

    // -------- C_q  Psum compare----------
    fold_num = ((rhs_.M % rhs_.N == 0) ? (rhs_.M / rhs_.N) : (rhs_.M / rhs_.N + 1));
    if (C_q.size() != rhs_.C_outq.size()) begin
      `uvm_error(get_type_name(),
                 $sformatf("C_outq.size mismatch: exp=%0d act=%0d",
                           rhs_.C_q.size(), C_q.size()))
      result = 0;
    end
    else begin
      for (int i = 0; i < fold_num-1; i++) begin
        for (int k = 0; k < N; k++) begin
          for (int j = 0; j < N; j++) begin
              if (C_outq[i*N+k+j][j] !== rhs_.C_q[(i+1)*N+k+j][j]) begin
                `uvm_error(get_type_name(),
                  $sformatf("C_outq[%0d][%0d] mismatch! expect C_q[%0d][%0d]=%0h actual C_outq[%0d][%0d]=%0h",
                            i*N+k+j,j,(i+1)*N+k+j, j,rhs_.C_q[(i+1)*N+k+j][j],i*N+k+j,j, C_outq[i*N+k+j][j]))
                result = 0;
              end
          end
        end
      end
    end

    // -------- C compare ----------
    
    if (C_outq.size() != fold_num*N+N-1 ) begin
      `uvm_error(get_type_name(),
                 $sformatf("C_outq.size mismatch: exp=%0d act=%0d",
			   fold_num*N +N-1 ,C_outq.size()))
      result = 0;
    end
    else begin
      for (int i = 0; i < N; i++) begin
        for (int j = 0; j < N; j++) begin
        if (C_outq[(fold_num-1)*N+i+j][j]!== rhs_.C[i][j] ) begin
            `uvm_error(get_type_name(),
              $sformatf("C[%0d][%0d] mismatch: exp C[%0d][%0d]=%0h act C_outq[%0d][%0d]=%0h",
                        i, j,i,j, rhs_.C[i][j],(fold_num-1)*N+i+j,j, C_outq[(fold_num-1)*N+i+j][j]))
            result = 0;
          end
        end
      end
    end

    //================Compare only in testbench build process===========================
    // -------- B_q ----------
    //if (B_q.size() != rhs_.B_q.size()) begin
    //  `uvm_error(get_type_name(),
    //             $sformatf("B_q.size mismatch: exp=%0d act=%0d",
    //                       rhs_.B_q.size(), B_q.size()))
    //  result = 0;
    //end
    //else begin
    //  for (int i = 0; i < B_q.size(); i++) begin
    //    for (int j = 0; j < N; j++) begin
    //      if (B_q[i][j] !== rhs_.B_q[i][j]) begin
    //        `uvm_error(get_type_name(),
    //          $sformatf("B_q[%0d][%0d] mismatch: exp=%0h act=%0h",
    //                    i, j, rhs_.B_q[i][j], B_q[i][j]))
    //        result = 0;
    //      end
    //    end
    //  end
    //end

    //// -------- A_q ----------
    //if (A_q.size() != rhs_.A_q.size()) begin
    //  `uvm_error(get_type_name(),
    //             $sformatf("A_q.size mismatch: exp=%0d act=%0d",
    //                       rhs_.A_q.size(), A_q.size()))
    //  result = 0;
    //end
    //else begin
    //  for (int i = 0; i < A_q.size(); i++) begin
    //    for (int j = 0; j < N; j++) begin
    //      if (A_q[i][j] !== rhs_.A_q[i][j]) begin
    //        `uvm_error(get_type_name(),
    //          $sformatf("A_q[%0d][%0d] mismatch: exp=%0h act=%0h",
    //                    i, j, rhs_.A_q[i][j], A_q[i][j]))
    //        result = 0;
    //      end
    //    end
    //  end
    //end
    //================Compare only in testbench build process===========================

    return result;
  endfunction
  virtual function void do_pack(uvm_packer packer);
    super.do_pack(packer);
    // 最小版：先只把 M / delay 打过去
    // M / delay 都是 int，32bit，可以用 $bits(M) 更安全
    packer.pack_field_int(M,     $bits(M));
    packer.pack_field_int(delay, $bits(delay));

    // 以后要的话可以把矩阵也打进去，比如：
    // packer.pack_int(B.size());
    // foreach (B[i]) foreach (B[i][j]) packer.pack_int(B[i][j]);
  endfunction

  virtual function void do_unpack(uvm_packer packer);
    super.do_unpack(packer);
    M     = packer.unpack_field_int($bits(M));
    delay = packer.unpack_field_int($bits(delay));
    // 同理，这里与上面对矩阵的 pack 保持对称
  endfunction

endclass
       
