// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class subsys_seq_item#(int DIN_WIDTH,int N) extends uvm_sequence_item;
  rand int M;
  rand logic signed [DIN_WIDTH-1:0] B[][0:N-1];
  rand logic signed [DIN_WIDTH-1:0] A[0:N-1][];//A^T
  logic signed [2*DIN_WIDTH-1:0] C[N][N];
  constraint c_a1{
     M >0;
  }
  constraint c_a2{
     soft  M dist { [1:N-1]  := 10, [N:N]    := 15, [N+1:3*N] := 20 };
  }
  constraint b_size{
     B.size()==M;
     solve M before B;
  }
  constraint a_size{
     foreach(A[i]) A[i].size()==M;
     solve M before A;
  }
  `uvm_object_param_utils_begin(subsys_seq_item#(DIN_WIDTH,N))
    `uvm_field_int(M,UVM_ALL_ON)
  `uvm_object_utils_end

  function new(string name="");
    super.new(name);
  endfunction

  virtual function string convert2string();
     return {super.convert2string(),$sformatf(" M=%d ",M )};
  endfunction
  local function void print_dq(uvm_printer p, string tag, logic signed[DIN_WIDTH-1:0] q[][]);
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
    print_dq(printer, "A", A);
    print_dq(printer, "B", B);
    print_C(printer, "C", C);
  endfunction

endclass
       
