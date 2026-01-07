// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_smallM_test extends uvm_test;
    `uvm_component_utils(systolica_smallM_test)
    function new(string name="systolica_smallM_test",uvm_component parent=null);
	super.new(name,parent);
    endfunction
    systolica_env s_env;
    virtual function void build_phase(uvm_phase phase);
	s_env=systolica_env::type_id::create("s_env",this);
    endfunction
    virtual task run_phase(uvm_phase phase);
	systolica_smallM_sequence smallM_seq=systolica_smallM_sequence::type_id::create("smallM_seq",this);
	phase.raise_objection(this);
	smallM_seq.randomize() with { num==2;};
	smallM_seq.start(s_env.s_agent.m_sqr);
	phase.drop_objection(this);
    endtask
    function void end_of_elaboration_phase(uvm_phase phase);
        uvm_phase run_phase = uvm_run_phase::get();
        run_phase.phase_done.set_drain_time(this, N_TOP*2*50ns);
    endfunction
endclass
