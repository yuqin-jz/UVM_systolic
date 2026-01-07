// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_agent extends uvm_component;
    //systolica_configuration configuration;
  typedef systolica_seq_item#(DW_TOP,N_TOP) item_t;
    systolica_driver m_driver;
    systolica_monitor m_monitor;
    uvm_sequencer#(item_t) m_sqr;
    systolica_driver_coverage d_cov;
    systolica_monitor_coverage m_cov;
    //component #(T) subscribers[$];
    `uvm_component_utils(systolica_agent)

  function new(string name = "systolica_agent", uvm_component  parent = null); 
    super.new(name,parent);
  endfunction

  //function void set_configuration(systolica_configuration cfg);
  //  configuration = cfg;
  //endfunction

    virtual function void build_phase(uvm_phase phase);
	super.build_phase(phase);
	m_driver=systolica_driver::type_id::create("m_driver",this);
	m_monitor=systolica_monitor::type_id::create("m_monitor",this);
	d_cov=systolica_driver_coverage::type_id::create("d_cov",this);
	m_cov=systolica_monitor_coverage::type_id::create("m_cov",this);
	m_sqr=uvm_sequencer#(item_t)::type_id::create("m_sqr",this);
    endfunction
    virtual function void connect_phase(uvm_phase phase);
	m_driver.seq_item_port.connect(m_sqr.seq_item_export);
        m_driver.drv_analysis_port.connect(d_cov.analysis_export);
        m_monitor.mon_analysis_port.connect(m_cov.analysis_export);
    endfunction

endclass
