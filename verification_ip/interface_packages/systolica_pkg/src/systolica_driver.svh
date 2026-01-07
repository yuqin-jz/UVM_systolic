// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class systolica_driver extends uvm_driver #(systolica_seq_item#( DW_TOP,N_TOP));

  `uvm_component_utils(systolica_driver)
  typedef systolica_seq_item#( DW_TOP, N_TOP) item_t;
  typedef virtual systolica_if#(DW_TOP, N_TOP) vif_t;
  //typedef struct {
  //      logic [DIN_WIDTH-1:0] data[$][0:N-1];
  //      int head;
  //      int tail;
  //      int M;
  //      int M_cnt;
  //} item_blk;
  //typedef int s_itemq[$];

  uvm_analysis_port #(item_t) drv_analysis_port;
  item_blk Aitq [$];
  item_blk Bitq [$];
  Citem_blk Citq [$];
  item_t rspq [$];

    vif_t vif;
    //event Bpreload_done;
    semaphore Bpreload_done;

    function new(string name="systolica_driver", uvm_component parent=null);
        super.new(name,parent);
    endfunction

    function void build_phase(uvm_phase phase);
        super.build_phase(phase);
        `uvm_info("INFO","Build phase of Driver ran", UVM_MEDIUM);
	drv_analysis_port=new("drv_analysis_port",this);
	Bpreload_done=new(N_TOP);
    endfunction
    function void connect_phase(uvm_phase phase);
      super.connect_phase(phase);
      if(!uvm_config_db#(vif_t)::get(this,"","vif",vif))
        `uvm_fatal (get_type_name (), "Didn't get handle to virtual interface vif");
    endfunction

    virtual task run_phase(uvm_phase phase);
	//Aitq=new[N_TOP];
	//Bitq=new[N_TOP];
	//Citq=new[N_TOP];
	//for fork join block B
        int A_int[0:N_TOP-1][];
        int B_int[][0:N_TOP-1];
	logic t_in_valid;
	int A_iter=0;
	int A_max=0;
	int C_max=0;
	int B_iter=0;
	int C_iter=0;
 	item_t s_item;
	item_blk Atemp_blk;
	item_blk Btemp_blk;
	Citem_blk Ctemp_blk;
	int Atemp_i=0;
	int Btemp_i=0;
	int Ctemp_i=0;
	int Atail_num[$];
	int Btail_num[$];
	int Ctail_num[$];
	logic signed [DW_TOP-1:0] Atemp_row[0:N_TOP-1];
	logic signed [DW_TOP-1:0] Btemp_row[0:N_TOP-1];
	logic signed [2*DW_TOP-1:0] Ctemp_row[0:N_TOP-1];
        super.run_phase(phase);
        `uvm_info("INFO","ENTER run phase1 of Driver ran", UVM_HIGH);
	@(posedge vif.rst_n);
          `uvm_info("INFO",$sformatf("ENTER run phase2 of Driver ran, DW_TOP=%0d",DW_TOP), UVM_MEDIUM);
	  fork
            begin: B
                forever begin
                    seq_item_port.get(s_item);
	            `uvm_info("DRV_TR", s_item.sprint(), UVM_MEDIUM)
	            drv_analysis_port.write(s_item);
`ifdef USE_SC
//=============================       TEST   //======================================================
		    `uvm_info("DRV_DPI", $sformatf("CALL sa_model_item M=%0d delay=%0d", s_item.M, s_item.delay), UVM_LOW)
		    foreach(s_item.A[i]) A_int[i]=new[$size(s_item.A[i])];
		    B_int=new[$size(s_item.B)];
                    foreach (s_item.A[i,j]) begin
                      A_int[i][j] = $signed(s_item.A[i][j]);
                    end
                    foreach (s_item.B[i,j]) begin
                      B_int[i][j] = $signed(s_item.B[i][j]);
                    end
		    //sa_model_item(s_item.M, s_item.delay);
		    sa_model_AB_int($size(s_item.A), $size(s_item.A[0]), A_int, B_int,s_item.M,s_item.delay);
		    `uvm_info("DRV_DPI", "PASS sa_model_item ", UVM_HIGH)
//=============================       TEST   //======================================================
`endif
	            //update the queue
	            //Btemp_blk.data=s_item.B_q;
	            Btemp_blk.data.delete();
	            foreach(s_item.B_q[i]) Btemp_blk.data.push_back(s_item.B_q[i]);
	            Btemp_blk.tail=0;
	            Btemp_blk.head=1;
	            Btemp_blk.M_cnt=0;
	            Btemp_blk.M=s_item.M;
	            Btemp_blk.delay=s_item.delay;
	            Bitq.push_back(Btemp_blk);
		    rspq.push_back(s_item);
	            //Bpreload_done.put(1);
	            //int iteration_num = (s_item.last)? s_item.M+s_item.N-1:s_item.M+s_item.delay;
	            B_iter = ((s_item.M % N_TOP == 0) ? (s_item.M / N_TOP) : (s_item.M / N_TOP + 1))*N_TOP;
                    for(int i=0;i<Btemp_blk.delay+B_iter;i++)begin
                        @(posedge vif.clk);
	                for(int j=0;j<s_item.N;)begin
	            	    Btail_num= Bitq.find_index with (item.tail==j);
	            	    //find if BitQ has item that has tail==j
			    `uvm_info("DRV_ITEM1",$sformatf("i=%0d,j=%0d,imax=%0d",i,j,Btemp_blk.delay+((s_item.M % N_TOP == 0) ? (s_item.M / N_TOP) : (s_item.M / N_TOP + 1))), UVM_HIGH)
	            	    if(Btail_num.size()!=0)begin
			    `uvm_info("DRV_ITEM2",$sformatf("Btail_num[0]=%0d,size=%0d,i=%0d,j=%0d",Btail_num[0],Btail_num.size(),i,j), UVM_HIGH)
	            	       Btemp_i=Btail_num.pop_front();
	            	       Btemp_row = Bitq[Btemp_i].data.pop_front();
			       while(j<Bitq[Btemp_i].head)begin
	            	    	vif.b_din[j]<=Btemp_row[j];	
	            	    	`uvm_info( "DRV_ITEM", $sformatf("i=%0d, j=%0d, check Bitq[%0d]: tail=%0d, head=%0d, M=%0d Bitq.size=%0d",i,j,Btemp_i,Bitq[Btemp_i].tail, Bitq[Btemp_i].head, Bitq[Btemp_i].M, Bitq.size()),UVM_HIGH)
	            	    	j++;
	            	        end
	            	        //update tail and head
	            	        if(Bitq[Btemp_i].M_cnt==s_item.N-1)begin 
	                                //Atemp_blk.data=s_item.A_q;
					Atemp_blk.data.delete();
	            			foreach(s_item.A_q[i]) Atemp_blk.data.push_back(s_item.A_q[i]);
	                                Atemp_blk.tail=0;
	                                Atemp_blk.head=1;
	                                Atemp_blk.M=s_item.M;
	                                Atemp_blk.M_cnt=0;
					Atemp_blk.delay=s_item.delay;
	                                Aitq.push_back(Atemp_blk);
	                                //Ctemp_blk.data=s_item.C_q;
					Ctemp_blk.data.delete();
	            			foreach(s_item.C_q[i]) Ctemp_blk.data.push_back(s_item.C_q[i]);
	                                Ctemp_blk.tail=0;
	                                Ctemp_blk.head=1;
	                                Ctemp_blk.M=s_item.M;
	                                Ctemp_blk.M_cnt=0;
					Ctemp_blk.delay=s_item.delay;
	                                Citq.push_back(Ctemp_blk); 
	            	    	//->Bpreload_done;
	            	    	        `uvm_info("Bpreload_done put 1",$sformatf("i=%0d, j=%0d",i,j),UVM_HIGH)
	            	    	        Bpreload_done.put(1);
	            	        end
	            	        if(Bitq[Btemp_i].data.size()==0) begin
	            	    	Bitq.delete(Btemp_i); 
	            	        end
	            	        else begin
	            	            Bitq[Btemp_i].M_cnt++;
	            	            if(Bitq[Btemp_i].head<N_TOP) Bitq[Btemp_i].head++;
	            	            if(Bitq[Btemp_i].M_cnt>=B_iter) begin
	            	    	    Bitq[Btemp_i].tail++;
				    if(Bitq[Btemp_i].tail>=N_TOP) 
	            	    		`uvm_error(get_type_name(), $sformatf(" B_q tail is over N, %0d", Bitq[j].tail))
	            	            end
	            	        end
	            	        if(Btail_num.size()>1)begin 
                                        `uvm_error(get_type_name(), $sformatf("More than one B_q tail equals %0d", j))
	            	        end
	            	    end
	            	    else begin
	            	        vif.b_din[j]<=0;
	            	        j++;
	            	    end
			    `uvm_info("DRV_end",$sformatf("i=%0d,j=%0d",i,j), UVM_HIGH)
	                end
			print_item_blk_queue("Bitq",Bitq);
	            end
		    `uvm_info("DRV_next_item","", UVM_MEDIUM)
		    seq_item_port.put(rspq.pop_front());
	        end
	    end
	    begin:A_C
                forever begin
	          Bpreload_done.get(1);
		  fork: A_CC
	            begin
                        A_iter = ((Aitq[Aitq.size()-1].M%N_TOP==0)?(Aitq[Aitq.size()-1].M/N_TOP):(Aitq[Aitq.size()-1].M/N_TOP +1))*N_TOP;
			A_max=A_iter+Aitq[Aitq.size()-1].delay;
                        for(int i=0;i<A_max;i++)begin
                            @(posedge vif.clk);
		            t_in_valid=0;	
			    `uvm_info("DRV_AA",$sformatf("i=%0d,imax=%0d",i,Aitq[Aitq.size()-1].delay+A_iter), UVM_MEDIUM)
		            for(int j=N_TOP-1;j>=0;)begin
		        	//Atail_num= Aitq.find_index with (item.tail==j);
		        	//find if BitQ has item that has tail==j
		        	for(int k=0;k<Aitq.size();k++)begin
				    if(Aitq[k].tail<=j&&Aitq[k].head>j) Atail_num.push_back(k);
				end
		        	if(Atail_num.size()!=0)begin
		        	   Atemp_i=Atail_num.pop_front();
		        	   Atemp_row = Aitq[Atemp_i].data.pop_front();
				   `uvm_info("DRV_AAA",$sformatf("i=%0d,j=%0d,Atail_num.size=%0d,",i,j,Atail_num.size()), UVM_HIGH)
		                    while(j<Aitq[Atemp_i].head&&j>=Aitq[Atemp_i].tail)begin
		        		vif.a_din[j]<=Atemp_row[j];	
					`uvm_info("DRV_A",$sformatf("i=%0d,j=%0d, a_din=%0d Atemp_i=%0d",i,j,Atemp_row[j],Atemp_i), UVM_HIGH)
					print_item_blk_queue("Aitq",Aitq);
		        		j--;
		        	    end
		        	    if(Aitq[Atemp_i].data.size()==0) begin
		        		Aitq.delete(Atemp_i); 
		        	    end
		        	    else begin
		        	        if(Aitq[Atemp_i].M_cnt==A_iter) begin
		        		    t_in_valid=1;	
					end
				        `uvm_info("DRV_A3",$sformatf("%0dMcnt=%0d,A_iter=%0d, t_in_valid=%0d",Atemp_i,Aitq[Atemp_i].M_cnt,A_iter,t_in_valid),UVM_HIGH)
		        	        Aitq[Atemp_i].M_cnt++;
		        	        if(Aitq[Atemp_i].head<N_TOP) Aitq[Atemp_i].head++;
		        	        if(Aitq[Atemp_i].M_cnt>=A_iter) begin
		        		    Aitq[Atemp_i].tail++;
                                            if(Aitq[Atemp_i].tail>=N_TOP) 
		        			`uvm_error(get_type_name(), $sformatf(" B_q tail is over N, %0d", Aitq[j].tail))
		        	        end
		        	    end
		        	    if(Atail_num.size()>1)begin 
                                        `uvm_error(get_type_name(), $sformatf("More than one B_q tail equals %0d", j))
		        	    end
		        	end
		        	else begin
		        	    vif.a_din[j]<=0;
		        	    j--;
		        	end
		            end
			    if(i==A_iter-1) vif.in_valid<=1;	
			    else  vif.in_valid<=0;	
			    //$display("====t_invalid=%0di,time=%t",t_in_valid, $time);
			    //print_item_blk_queue("after Aitq",Aitq);
	                end
		    end
		    begin
                        C_iter = ((Citq[Citq.size()-1].M%N_TOP==0)?(Citq[Citq.size()-1].M/N_TOP):(Citq[Citq.size()-1].M/N_TOP +1))*N_TOP;
			C_max=C_iter+Citq[Citq.size()-1].delay;
                        for(int i=0;i<C_max;i++)begin
                            @(posedge vif.clk);
		            for(int j=0;j<N_TOP;)begin
		        	Ctail_num= Citq.find_index with (item.tail==j);
		        	//find if BitQ has item that has tail==j
		        	if(Ctail_num.size()!=0)begin
		        	   Ctemp_i=Ctail_num.pop_front();
		        	   Ctemp_row = Citq[Ctemp_i].data.pop_front();
		                    while(j<Citq[Ctemp_i].head)begin
		        		vif.c_din[j]<=Ctemp_row[j];	
		        		j++;
		        	    end
		        	    if(Citq[Ctemp_i].data.size()==0) begin
		        		Citq.delete(Ctemp_i); 
					`uvm_info("DRV_C",$sformatf("i=%0d,j=%0d",i,j), UVM_HIGH)
		        	    end
		        	    else begin
		        	        Citq[Ctemp_i].M_cnt++;
		        	        if(Citq[Ctemp_i].head<N_TOP) Citq[Ctemp_i].head++;
		        	        if(Citq[Ctemp_i].M_cnt>=C_iter) begin
		        		    Citq[Ctemp_i].tail++;
                                            if(Citq[Ctemp_i].tail>=N_TOP) 
		        			`uvm_error(get_type_name(), $sformatf(" B_q tail is over N, %0d", Citq[j].tail))
		        	        end
		        	    end
		        	    if(Ctail_num.size()>1)begin 
                                        `uvm_error(get_type_name(), $sformatf("More than one B_q tail equals %0d", j))
		        	    end
		        	end
		        	else begin
		        	    vif.c_din[j]<=0;
		        	    j++;
		        	end
	                end
		            if(i==N_TOP) vif.tb_cout_start<=1;
		            else vif.tb_cout_start<=0;
			//print_item_blk_queue("Citq",Citq);
		    end
		    end
		  join
		end
	    end
	  join
    endtask

function void print_item_blk_queue(string qname, ref item_blk q[$]);
  $display("======== %s : size = %0d ========", qname, q.size());
  `uvm_info("print_item_blk", qname, UVM_MEDIUM)
  foreach (q[i]) begin
    $display("--- %s[%0d] ---", qname, i);
    $display("  head  = %0d", q[i].head);
    $display("  tail  = %0d", q[i].tail);
    $display("  M     = %0d", q[i].M);
    $display("  M_cnt = %0d", q[i].M_cnt);
    $display("  delay = %0d", q[i].delay);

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

