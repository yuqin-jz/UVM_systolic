// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

`uvm_analysis_imp_decl(_mon)
`uvm_analysis_imp_decl(_drv)
class systolica_scoreboard extends uvm_scoreboard;
    systolica_seq_item#(DW_TOP,N_TOP) m_itemq[$];
    systolica_seq_item#(DW_TOP,N_TOP) d_itemq[$];
    //uvm_event scbd_event;
    `uvm_component_utils(systolica_scoreboard)
    function new(string name="systolica_scoreboard", uvm_component parent);
	super.new(name,parent);
    endfunction
    uvm_analysis_imp_mon#(systolica_seq_item#(DW_TOP, N_TOP),systolica_scoreboard) m_imp;
    uvm_analysis_imp_drv#(systolica_seq_item#(DW_TOP, N_TOP),systolica_scoreboard) d_imp;
    virtual function void build_phase(uvm_phase phase);
	m_imp=new("m_imp",this);
	d_imp=new("d_imp",this);
	//scbd_event=uvm_event_pool::get_global("SCB_DONE");
    endfunction
    virtual function void write_mon(systolica_seq_item#(DW_TOP,N_TOP) m_item);
	`uvm_info ("SCBRD_MON_TR",  m_item.sprint(), UVM_MEDIUM)
        m_itemq.push_back(m_item);
        //if(m_item.A_q.size()<m_item.N)
	//    `uvm_error(get_type_name(), $sformatf("%d seq_item A_q size wrong",m_itemq.size()))
    endfunction
    virtual function void write_drv(systolica_seq_item#(DW_TOP,N_TOP) m_item);
	`uvm_info ("SCBRD_DRV_TR",  m_item.sprint(), UVM_HIGH)
        //compare size first;
        d_itemq.push_back(m_item);
    endfunction
    virtual function void  check_phase(uvm_phase phase);
	//check C. check C_outq
	if(m_itemq.size()!=d_itemq.size())
	        `uvm_error(get_type_name(), $sformatf("monitor item num %0d mismatch driver item number %0d",m_itemq.size(),d_itemq.size()))
	for(int h=0;h<m_itemq.size();h++)begin
	    m_itemq[h].compare(d_itemq[h]);
	end
    endfunction
endclass
