// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_monitor extends uvm_monitor;
  typedef systolica_seq_item#(DW_TOP, N_TOP) item_t;
  typedef virtual systolica_if#(DW_TOP,N_TOP) vif_t;
  uvm_analysis_port #(item_t) mon_analysis_port;
  vif_t vif;
  `uvm_component_utils(systolica_monitor)
  Citem_blk Citq [$];
 
  function new(string name = "systolica_monitor", uvm_component  parent = null); 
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
    Citem_blk temp_item;
    Citem_blk temp_item1;
    Cdata_blk temp_data1;
    Cdata_blk temp_data2;
    Cdata_blk temp_data3;
    int maxi;
    int Ci=0;
    int seq_num=0;
    @(posedge vif.rst_n);
    `uvm_info("MON_PUSHA", $sformatf("Citqsize=%0d",Citq.size()), UVM_HIGH)
          forever begin
            @(posedge vif.clk);
	        if(vif.tb_cout_start)begin
	            //temp_item.data.push_back(temp_data1);
	            `uvm_info("MON_PUSHB", $sformatf("Citqsize=%0d",Citq.size()), UVM_HIGH)
	            temp_item.tail=0;
	            temp_item.head=1;
	            temp_item.M_cnt=0;
	            Citq.push_back(temp_item);
	        end
	        if(vif.in_valid) begin
	            Citq[Ci].M_cnt++;
	            Ci++;
	        end
                if(Citq.size()!=0)begin
	           if(vif.out_valid)begin
                       item_t m_item = item_t::type_id::create("m_item",this);
	               temp_item1=Citq.pop_front();
	               Ci--;
	               //m_item.C_outq=temp_item1.data;
	               m_item.C_outq=new[temp_item1.data.size()];
	               foreach(temp_item1.data[i]) m_item.C_outq[i]=temp_item1.data[i];
	               mon_analysis_port.write(m_item);
	               `uvm_info("MON_TR", m_item.sprint(), UVM_MEDIUM)
	               if(vif.in_valid) begin
	                   `uvm_error("VALID_ERR", "in_valid and out_valid assert in the same cycle")
	               end
	               `uvm_info("MON_OVALID", $sformatf("Citq.size=%0d",Citq.size()), UVM_MEDIUM)
	           end
    	           //maxi=Citq.size();
                   for(int i=0;i<Citq.size();i++)begin//iterate every item in Citq
                       for(int j=0;j<N_TOP;j++)begin
                         if(j>=Citq[i].tail && j<Citq[i].head)begin
			     temp_data3[j]=vif.c_dout[j];
	                 end else begin
			     temp_data3[j]=0;
			 end
	                 `uvm_info("MON_PUSH2", $sformatf("i=%0d,j=%0d ",i,j), UVM_MEDIUM)
	                 $display(" %0d ",temp_data3[j]);
	               end
	               Citq[i].data.push_back(temp_data3);
	               //update tail, head or push out
	               if(Citq[i].head<N_TOP) Citq[i].head++;
	               if(Citq[i].tail!=0) Citq[i].tail++;
	               if(Citq[i].M_cnt==N_TOP+1)begin
	                 $display("%0d fist increment tail %t ,M_cnt=%0d, exp=%0d",i,$time,Citq[i].M_cnt,(Citq[i].M+N_TOP-1));
	                 if(Citq[i].tail!=0) 
                             `uvm_error("MON_Citq", $sformatf("Citq[%0d]!=0, =%0d",i,Citq[i].tail))
	            	 Citq[i].tail++;
	               end
	               if(Citq[i].M_cnt!=0) 
  	                   Citq[i].M_cnt++;
	               print_item_blk_queue("Citq",Citq);
	           end
	        end
	    //end
	  end
  endtask
function void print_item_blk_queue(string qname, ref Citem_blk q[$]);
  $display("======== %s : size = %0d ========", qname, q.size());
  `uvm_info("print_item_blk", qname, UVM_MEDIUM)
  foreach (q[i]) begin
    $display("--- %s[%0d] ---", qname, i);
    $display("  head  = %0d", q[i].head);
    $display("  tail  = %0d", q[i].tail);
    $display("  M     = %0d", q[i].M);
    $display("  M_cnt = %0d", q[i].M_cnt);
    $display("  delau = %0d", q[i].delay);

    for (int m = 0; m < q[i].data.size(); m++) begin
      $write("  data[%0d] = ", m);
      for (int n = 0; n < N_TOP; n++) begin
        $write("%h ", q[i].data[m][n]);
      end
      $write("\n");
    end
  end
endfunction
  
endclass
