// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class subsys_agent extends uvm_component;
    //subsys_configuration configuration;
  typedef subsys_seq_item#(DW_TOP,N_TOP) item_t;
    subsys_driver m_driver;
    subsys_monitor m_monitor;
    uvm_sequencer#(item_t) m_sqr;
    //subsys_coverage coverage;
    //component #(T) subscribers[$];
    `uvm_component_utils(subsys_agent)

  function new(string name = "subsys_agent", uvm_component  parent = null); 
    super.new(name,parent);
  endfunction

    virtual function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	m_driver=subsys_driver::type_id::create("m_driver",this);
	m_monitor=subsys_monitor::type_id::create("m_monitor",this);
	m_sqr=uvm_sequencer#(item_t)::type_id::create("m_sqr",this);
    endfunction
    virtual function void connect_phase(uvm_phase phase);
	m_driver.seq_item_port.connect(m_sqr.seq_item_export);
    endfunction

endclass
