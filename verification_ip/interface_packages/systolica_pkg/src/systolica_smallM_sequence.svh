// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_smallM_sequence extends systolica_base_sequence;

  `uvm_object_utils(systolica_smallM_sequence)

  function new(string name="");
    super.new(name);
  endfunction

  virtual task body();
    //super.body();
    item_t m_item; // 
    use_response_handler(1);
    for (int i = 0; i < num; i++) begin
      m_item = item_t::type_id::create($sformatf("m_item_%0d", i));
      start_item(m_item);
      //if (!(m_item.randomize() with { M inside {1,N_TOP-1}; })) begin
      if (!(m_item.randomize() with { M ==N_TOP; })) begin
        `uvm_error(get_type_name(), $sformatf("randomization failed at %0d item", i))
      end
      if(i==num-1) begin
          m_item.last=1;
	  m_item.delay=N_TOP-1;
      end
      else m_item.last=0;
      buildBq(m_item.B, m_item.M, m_item.B_q);
      buildAq(m_item.A, m_item.M, m_item.A_q);
      buildCq(m_item.A, m_item.B, m_item.M, m_item.C_q);
      buildC(m_item.A, m_item.B, m_item.M, m_item.C);
      finish_item(m_item);
    $display("--- [%0d]sequence_item ---", i);
    end
    wait(count == num); 
  endtask

function void response_handler(uvm_sequence_item response);
  count++;
endfunction: response_handler

endclass : systolica_smallM_sequence

