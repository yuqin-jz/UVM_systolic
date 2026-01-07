// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class subsys_driver extends uvm_driver #(subsys_seq_item#( DW_TOP,N_TOP));

  `uvm_component_utils(subsys_driver)
  typedef subsys_seq_item#( DW_TOP, N_TOP) item_t;
  typedef virtual subsys_if#(DW_TOP, N_TOP) vif_t;

  uvm_analysis_port #(item_t) drv_analysis_port;

    vif_t vif;

    function new(string name="subsys_driver", uvm_component parent=null);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("INFO","Build phase of Driver ran", UVM_MEDIUM);
	drv_analysis_port=new("drv_analysis_port",this);
    endfunction
    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      if(!uvm_config_db#(vif_t)::get(this,"","vif",vif))
        `uvm_fatal (get_type_name (), "Didn't get handle to virtual interface vif");
    endfunction

    virtual task run_phase(uvm_phase phase);
      logic signed [DW_TOP*N_TOP-1:0] A_temp_row;
      logic signed [DW_TOP*N_TOP-1:0] B_temp_row;
      item_t s_item;
      int index;
      super.run_phase(phase);
      @(posedge vif.rst_n);
      `uvm_info("INFO","ENTER run phase, reset de-assert", UVM_MEDIUM);
      forever begin
	  fork
	  begin
              seq_item_port.get_next_item(s_item);
	      drv_analysis_port.write(s_item);
              @(posedge vif.sys_clk);
	      for(int i=0;i<s_item.M;i++)begin
	          while(vif.in_fifo_full)begin
		       vif.M_minus_one<=0;//randomize M_minus_one
		       vif.wr_fifo<=0;
                       @(posedge vif.sys_clk);
	          end
		  //`uvm_info("INFO","after while", UVM_MEDIUM);
	          for(int j=0;j<N_TOP;j++)begin
		      A_temp_row[j*DW_TOP +: DW_TOP] = s_item.A[j][i];
		      B_temp_row[j*DW_TOP +: DW_TOP] = s_item.B[i][j];
	          end
	          vif.din<={A_temp_row, B_temp_row};
                  if(i==0) vif.M_minus_one<=s_item.M-1;
		  else vif.M_minus_one<=0;
	          vif.wr_fifo<=1;
		  `uvm_info("DIN",$sformatf("%0d din=%0d",i,{A_temp_row, B_temp_row}), UVM_MEDIUM);
		  @(posedge vif.sys_clk);
	          //vif.wr_fifo<=0;
		  //vif.M_minus_one<=0;//randomize M_minus_one
	      end
	      `uvm_info("DRV_TR", s_item.sprint(), UVM_MEDIUM)
	      `uvm_info("INFO","before item_done ", UVM_MEDIUM);
	      seq_item_port.item_done();
	  end
	  begin
	      if(!vif.out_fifo_empty)begin
		   vif.rd_fifo<=1;//TODO for exception
	      end else begin
		   vif.rd_fifo<=0;
	      end
	      for(int i=0;i<$urandom_range(0,20);i++)begin
		   vif.rd_fifo<=0;
                   @(posedge vif.sys_clk);
	      end
	  end
          join
       end
    endtask

endclass

