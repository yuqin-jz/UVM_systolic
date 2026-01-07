// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

`uvm_analysis_imp_decl(_mon)
`uvm_analysis_imp_decl(_drv)
class subsys_scoreboard extends uvm_scoreboard;
    //subsys_seq_item#(DW_TOP,N_TOP) d_itemq[$];
    one_row_output d_doutq[$];//from driver
    one_row_output m_doutq[$];//from monitor
    int drv_total_M=0;
    //uvm_event scbd_event;
    `uvm_component_utils(subsys_scoreboard)
    function new(string name="subsys_scoreboard", uvm_component parent);
	super.new(name,parent);
    endfunction
    uvm_analysis_imp_mon#(one_row_output,subsys_scoreboard) m_imp;
    uvm_analysis_imp_drv#(subsys_seq_item#(DW_TOP, N_TOP),subsys_scoreboard) d_imp;
    virtual function void build_phase(uvm_phase phase);
	m_imp=new("m_imp",this);
	d_imp=new("d_imp",this);
    endfunction
    virtual function void write_mon(one_row_output m_item);
	`uvm_info ("SCBRD_MON_TR",  $sformatf("%0d dout is", m_doutq.size(), m_item), UVM_MEDIUM)
        m_doutq.push_back(m_item);
    endfunction
    virtual function void write_drv(subsys_seq_item#(DW_TOP,N_TOP) d_item);
	one_row_output temp_row;
	`uvm_info ("SCBRD_DRV_TR",  d_item.sprint(), UVM_HIGH)
	foreach(d_item.C[i])begin
	    foreach(d_item.C[,j])begin
		temp_row[j*DW_TOP +: DW_TOP]=d_item.C[i][j];
            end
	    d_doutq.push_back(temp_row);
	end
	drv_total_M=drv_total_M+d_item.M;
    endfunction
    virtual function void  check_phase(uvm_phase phase);
	//check C. check C_outq
	if(m_doutq.size()!=d_doutq.size())
	        `uvm_error(get_type_name(), $sformatf("monitor item num %0d mismatch driver item number %0d",m_doutq.size(),d_doutq.size()))
	for(int h=0;h<m_doutq.size();h++)begin
	    if(m_doutq[h]!=d_doutq[h])
	        `uvm_error(get_type_name(), $sformatf("%0d dout in monitor is %0d, driver is %0d. Mismatch!!!",h,m_doutq[h],d_doutq[h]))
	end
        if(drv_total_M!=m_doutq.size())
	        `uvm_error(get_type_name(), $sformatf("monitor received %0d dout, driver received %0d. Mismatch!!!",m_doutq.size(),drv_total_M))
    endfunction
endclass
