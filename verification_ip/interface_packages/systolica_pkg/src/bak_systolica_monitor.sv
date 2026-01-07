// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_monitor extends uvm_monitor;
  typedef systolica_seq_item#(DW_TOP, N_TOP) item_t;
  typedef virtual systolica_if#(DW_TOP,N_TOP) vif_t;
`define test_M 6
  uvm_analysis_port #(item_t) mon_analysis_port;
  vif_t vif;
  `uvm_component_utils(systolica_monitor)
//class systolica_monitor #(int DIN_WIDTH, int N)extends uvm_monitor;
//  typedef systolica_seq_item#(DIN_WIDTH, N) item_t;
//  typedef virtual systolica_if#(DIN_WIDTH,N) vif_t;
//  uvm_analysis_port #(item_t) mon_analysis_port;
//  vif_t vif;
//  `uvm_component_param_utils(systolica_monitor#(DIN_WIDTH,N))
 
  function new(string name = "systolica_monitor", uvm_component  parent = null); 
      super.new(name,parent);
  endfunction

  //function void set_configuration(systolica_configuration cfg);
  //   configuration = cfg;
  //endfunction

  virtual function void build_phase (uvm_phase phase);
    super.build_phase(phase);
    mon_analysis_port=new("mon_analysis_port",this);
  endfunction
  virtual function void connect_phase(uvm_phase phase);
    if(!uvm_config_db#(vif_t)::get(this,"","vif",vif))
	`uvm_fatal(get_type_name(), "Didn't get handle to virtual interface vif")
  endfunction

  virtual task run_phase(uvm_phase phase);
    int C_head=1;
    int C_tail=0;
    int fold_num;
      item_t m_item = item_t::type_id::create("m_item",this);
    forever begin
      @(posedge vif.clk);
      if(!vif.rst)begin
	fork
	begin:B
            @(posedge vif.tb_bin_start);
            while(vif.tb_bin_start)begin
               @(posedge vif.clk);
               `uvm_info("INFO",$sformatf("ENTER run phase1 of Monitor ran Bnum=%0d",m_item.B_q.size()), UVM_MEDIUM);
	       m_item.B_q=new[m_item.B_q.size()+1](m_item.B_q);
               for(int j=0;j<m_item.N;j++)begin
	         m_item.B_q[m_item.B_q.size()-1][j]=vif.b_din[j];
               end
	    end
	    `uvm_info("AFTER_JOIN", "I am after join 1", UVM_MEDIUM)
	end
	begin:A
            @(posedge vif.tb_ain_start);
            while(vif.tb_ain_start)begin
               @(posedge vif.clk);
	       m_item.A_q=new[m_item.A_q.size()+1](m_item.A_q);
               for(int j=0;j<m_item.N;j++)begin
	         m_item.A_q[m_item.A_q.size()-1][j]=vif.a_din[j];
               end
	       m_item.M++;
               `uvm_info("INFO",$sformatf("ENTER run phase2 of Monitor ran Anum=%0d, M=%0d",m_item.A_q.size(),m_item.M), UVM_MEDIUM);
	    end
	    m_item.M=((m_item.M/m_item.N)-1)*m_item.N+(m_item.M%m_item.N+1);
	    `uvm_info("AFTER_JOIN", $sformatf("I am after join 2, M=%0d ",m_item.M), UVM_MEDIUM)
	end
	begin:C
            @(posedge vif.tb_cin_start);
            while(vif.tb_cin_start)begin
               @(posedge vif.clk);
	       m_item.C_q=new[m_item.C_q.size()+1](m_item.C_q);
               for(int j=0;j<m_item.N;j++)begin
	         m_item.C_q[m_item.C_q.size()-1][j]=vif.c_din[j];
               end
               `uvm_info("INFO",$sformatf("ENTER run phase3 of Monitor ran Cnum=%0d",m_item.C_q.size()), UVM_MEDIUM);
	    end
	    `uvm_info("AFTER_JOIN", "I am after join 3", UVM_MEDIUM)
	end
	begin:Cout
            @(posedge vif.tb_cout_start);
//-------------------------------------------temp solution for not having Real RTL module
            while(vif.tb_cout_start)begin
               @(posedge vif.clk);
	       m_item.C_outq=new[m_item.C_outq.size()+1](m_item.C_outq);
               for(int j=0;j<m_item.N;j++)begin
	         m_item.C_outq[m_item.C_outq.size()-1][j]=vif.c_dout[j];
               end
               `uvm_info("INFO",$sformatf("ENTER run phase4 of Monitor ran Cnum=%0d",m_item.C_outq.size()), UVM_MEDIUM);
	    end
	    @(posedge vif.clk);
            for(int i=0;i<N_TOP;i++)begin
	        m_item.C_outq=new[m_item.C_outq.size()+1](m_item.C_outq);
                for(int j=0;j<m_item.N;j++)begin
	          m_item.C_outq[m_item.C_outq.size()-1][j]=vif.c_dout[j];
                end
	    end
//-------------------------------------------can switch to this solution when having Real RTL module
            //TODOwhile(!vif.out_valid)begin
            //TODO   @(posedge vif.clk);
            //TODO   `uvm_info("INFO",$sformatf("ENTER run phase3 of Monitor ran Cnum=%0d",m_item.C_outq.size()), UVM_MEDIUM);
	    //TODO   m_item.C_outq=new[m_item.C_outq.size()+1](m_item.C_outq);
            //TODO   for(int j=0;j<m_item.N;j++)begin
	    //TODO     m_item.C_outq[m_item.C_outq.size()-1][j]=vif.c_dout[j];
            //TODO   end
            //TODOend
	    //TODO@(posedge vif.clk);
	    //TODOm_item.C_outq=new[m_item.C_outq.size()+1](m_item.C_outq);
            //TODOfor(int j=0;j<m_item.N;j++)begin
	    //TODO  m_item.C_outq[m_item.C_outq.size()-1][j]=vif.c_dout[j];
            //TODOend
            `uvm_info("MON_TR", m_item.sprint(), UVM_MEDIUM)
            mon_analysis_port.write(m_item);
	end
	//begin
	//    @(posedge vif.in_valid);
	//    for(int i=0;i<2*N_TOP-1;i++)begin
        //       @(posedge vif.clk);
        //       `uvm_info("INFO",$sformatf("ENTER run phase4 of Monitor ran Cnum=%0d ",$size(m_item.C)), UVM_MEDIUM);
	//      for(int j=C_tail;j<C_head;j++)begin
	//	m_item.C[i-j][j]=vif.c_dout[j];
        //       `uvm_info("INFO",$sformatf("C[%d][%d]=%d, i=%d, j=%d, C_tail=%d, C_head=%d ",i-j,j,m_item.C[i-j][j],i,j,C_tail,C_head), UVM_MEDIUM);
        //      end
	//	if(C_head<N_TOP) C_head++;
	//  	if(i>=N_TOP-1) C_tail++;
        //    end
	//`uvm_info("AFTER_JOIN", "I am after join 4", UVM_MEDIUM)
	//end
	join
      end
    end
  endtask
  
endclass
