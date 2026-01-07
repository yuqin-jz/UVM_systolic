// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class subsys_monitor extends uvm_monitor;
  //typedef subsys_seq_item#(DW_TOP, N_TOP) item_t;
  typedef logic signed [2*DW_TOP*N_TOP-1:0] one_row_output;
  typedef virtual subsys_if#(DW_TOP,N_TOP) vif_t;
  uvm_analysis_port #(one_row_output) mon_analysis_port;
  int num_dout=0;
  vif_t vif;
  `uvm_component_utils(subsys_monitor)
 
  function new(string name = "subsys_monitor", uvm_component  parent = null); 
      super.new(name,parent);
  endfunction

  virtual function void build_phase (uvm_phase phase);
    super.build_phase(phase);
    mon_analysis_port=new("mon_analysis_port",this);
  endfunction
  virtual function void connect_phase(uvm_phase phase);
    if(!uvm_config_db#(vif_t)::get(this,"","vif",vif))
	`uvm_fatal(get_type_name(), "Didn't get handle to virtual interface vif")
  endfunction

  virtual task run_phase(uvm_phase phase);
      @(posedge vif.rst_n);
      @(posedge vif.sys_clk);
      `uvm_info("MON_PUSHA", "ENTER run_phase,dassert", UVM_HIGH)
      forever begin
          if(vif.rd_fifo)begin
              if(vif.out_fifo_empty)
                     `uvm_error("RD_FIFO", "Driver set rd_fifo when fifo is empty! ")
              //dout_q.push_back(vif.dout);
  	    mon_analysis_port.write(vif.dout);
  	    num_dout++;
	    `uvm_info("MON_PUSH", $sformatf("%0d dout=%0d ",num_dout,vif.dout), UVM_HIGH)
          end
	  @(posedge vif.sys_clk);
      end
  endtask
  
endclass
