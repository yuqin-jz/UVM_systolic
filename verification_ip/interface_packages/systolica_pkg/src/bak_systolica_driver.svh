// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_driver extends uvm_driver #(systolica_seq_item#( DW_TOP,N_TOP));

  `uvm_component_utils(systolica_driver)

  typedef systolica_seq_item#( DW_TOP, N_TOP) item_t;
  typedef virtual systolica_if#(DW_TOP, N_TOP) vif_t;
  uvm_analysis_port #(item_t) drv_analysis_port;

    vif_t vif;
    event Bpreload_done;

    function new(string name="systolica_driver", uvm_component parent=null);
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
        super.run_phase(phase);
        `uvm_info("INFO","ENTER run phase1 of Driver ran", UVM_MEDIUM);
	@(negedge vif.rst);
        forever begin
 	    item_t s_item;
            `uvm_info("INFO","ENTER run phase2 of Driver ran", UVM_MEDIUM);
            seq_item_port.get_next_item(s_item);
            `uvm_info("INFO","ENTER run phase3 of Driver ran", UVM_MEDIUM);
	    `uvm_info("DRV_TR", s_item.sprint(), UVM_MEDIUM)
	    drv_analysis_port.write(s_item);
	    fork
		begin
		  drive_B(s_item);
		end
		begin
		  drive_A(s_item);
		end
		begin
		  drive_C(s_item);
		end
	    join
            seq_item_port.item_done();
        end
    endtask

    task drive_A( item_t s );
	@Bpreload_done;
        for(int i=0;i< s.A_q.size();i++)begin
          @(posedge vif.clk);
	  vif.tb_ain_start<=1;
          for(int j=0;j<s.N;j++)begin
            vif.a_din[j]<=s.A_q[i][j];
          end
        end
        //@(posedge vif.clk);
	vif.in_valid<=1;
	vif.tb_ain_start<=0;
    endtask

    task drive_B( item_t s );
        for(int i=0;i< s.B_q.size();i++)begin
	  `uvm_info( "drive_B", $sformatf("B_q.size=%0d",s.B_q.size()),UVM_MEDIUM)
          @(posedge vif.clk);
	  vif.tb_bin_start<=1;
          for(int j=0;j<s.N;j++)begin
            vif.b_din[j]<=s.B_q[i][j];
	    `uvm_info("drive_B", $sformatf(" vif.b_din[%0d]<=s.B_q[%0d][%d], %0d=%0d",
                      j,i,j,vif.b_din[j],s.B_q[i][j]), UVM_MEDIUM )
          end
	  if(i==s.N-1) ->Bpreload_done;
        end
        //@(posedge vif.clk);
	vif.tb_bin_start<=0;
    endtask

    task drive_C( item_t s );
	@Bpreload_done;
        for(int i=0;i< s.C_q.size();i++)begin
          @(posedge vif.clk);
	  vif.tb_cin_start<=1;
          for(int j=0;j<s.N;j++)begin
            vif.c_din[j]<=s.C_q[i][j];
          end
          if(i==s.N) vif.tb_cout_start<=1;
        end
	vif.tb_cout_start<=0;
	vif.tb_cin_start<=0;
    endtask

endclass

