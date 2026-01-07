// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_env extends uvm_env;
    `uvm_component_utils(systolica_env)
    systolica_agent s_agent;
    systolica_scoreboard s_scbrd;
    function new(string name="systolica_env", uvm_component parent);
	super.new(name, parent);
    endfunction
    virtual function void build_phase(uvm_phase phase);
	s_agent=systolica_agent::type_id::create("s_agent", this);
	s_scbrd=systolica_scoreboard::type_id::create("s_scbrd", this);
    endfunction
    virtual function void connect_phase(uvm_phase phase);
	s_agent.m_monitor.mon_analysis_port.connect(s_scbrd.m_imp);
	s_agent.m_driver.drv_analysis_port.connect(s_scbrd.d_imp);
    endfunction
endclass
