// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

class i2cmb_coverage extends ncsu_component#(.T(wb_transaction));

    i2cmb_env_configuration configuration;
    wb_transaction converage_transaction;
    bit loopback;
    bit invert;
    bit[3:0] port_delay;
    bit[7:0] cov_wb_data;
    bit[1:0] cov_wb_addr;
    bit cov_wb_op;

    covergroup coverage_cg;
        option.per_instance = 1;
        option.name = name;
        coverpoint loopback;
        coverpoint invert;
        coverpoint port_delay;
        cov_wbdata: coverpoint cov_wb_data;
        data_type: coverpoint cov_wb_data
        {
	 bins dpr_reset = {8'b10000_0000};
         bins data0 = {0};
         wildcard bins cmdr_start = {8'b????_?110};
         wildcard bins cmdr_stop = {8'b????_?101};
         wildcard bins cmdr_write = {8'b????_?001};
         wildcard bins cmdr_readACK = {8'b????_?010};
         wildcard bins cmdr_readNACK = {8'b????_?011};
         wildcard bins csr_busid1 = {8'b????_?000,8'b????_?001,8'b????_?010,8'b????_?011};
         wildcard bins csr_busid2 = {8'b????_?100,8'b????_?101,8'b????_?110,8'b????_?111};
         wildcard bins csr_idle = {8'b??0?_????};
         wildcard bins csr_busy = {8'b??1?_????};
         wildcard bins fsmr_start = {8'b0100_????};
         wildcard bins cmdr_arbi = {8'b??1?_????};
         wildcard bins cmdr_err = {8'b???1_????};
         option.weight = 0;
	}
        addr_type: coverpoint cov_wb_addr
  	{ bins addr_csr = {2'b00}; 
  	  bins addr_dpr = {2'b01}; 
  	  bins addr_cmdr = {2'b10}; 
  	  bins addr_fsmr = {2'b11};
	}
        op_type: coverpoint cov_wb_op
        {
          bins wr = {0};
          bins rd = {1};
	}
        //cmdr_cov : cross dpr_data,addr_type;
        write_ro_reg: cross addr_type,op_type
        {
          bins write_fsmr = binsof(addr_type.addr_fsmr)&&binsof(op_type.wr);
	}

        defult_check: cross addr_type,op_type,data_type
        { bins csr_default = binsof(addr_type.addr_csr)&&binsof(op_type.rd)&&binsof(data_type.data0);}
        defult_check2: cross addr_type,op_type,data_type
        {  bins dpr_default = binsof(addr_type.addr_dpr)&&binsof(op_type.rd)&&binsof(data_type.dpr_reset);}
        defult_check3: cross addr_type,op_type,data_type
        {  bins cmdr_default = binsof(addr_type.addr_cmdr)&&binsof(op_type.rd)&&binsof(data_type.data0);}
        defult_check4: cross addr_type,op_type,data_type
        {  bins fsmr_default = binsof(addr_type.addr_fsmr)&&binsof(op_type.rd)&&binsof(data_type.data0);}

        setbus_check: cross addr_type,op_type,data_type
        {
          bins setbus = binsof(addr_type.addr_cmdr)&&binsof(op_type.wr)&&binsof(data_type.cmdr_start);
	}
          
        bus_id_check: cross addr_type,op_type,data_type
        {
          bins bus_id = binsof(addr_type.addr_csr)&&binsof(op_type.wr)&&binsof(data_type.csr_busid1)&&binsof(data_type.csr_busid2);
	}

        fsm_start2idle: cross addr_type,op_type,data_type
        {
          bins start2idle = binsof(addr_type.addr_fsmr)&&binsof(op_type.rd)&&binsof(data_type.fsmr_start);
          bins arbit_lost = binsof(addr_type.addr_cmdr)&&binsof(op_type.rd)&&binsof(data_type.cmdr_arbi);
          bins busidle = binsof(addr_type.addr_csr)&&binsof(op_type.rd)&&binsof(data_type.csr_idle);
	}

        fsm_idle_excp: cross addr_type,op_type,data_type
        {
          bins busidle = binsof(addr_type.addr_csr)&&binsof(op_type.rd)&&binsof(data_type.csr_idle);
          bins start2idle = binsof(addr_type.addr_fsmr)&&binsof(op_type.wr)&&binsof(data_type.cmdr_stop)&&binsof(data_type.cmdr_write)&&binsof(data_type.cmdr_readACK)&&binsof(data_type.cmdr_readNACK);
	}

        fsm_wrrd_excp: cross addr_type,op_type,data_type
        {
          bins busbusy = binsof(addr_type.addr_csr)&&binsof(op_type.rd)&&binsof(data_type.csr_busy);
          bins arbit_lost = binsof(addr_type.addr_cmdr)&&binsof(op_type.rd)&&binsof(data_type.cmdr_arbi);
          bins busidle = binsof(addr_type.addr_csr)&&binsof(op_type.rd)&&binsof(data_type.csr_idle);
	}

        fsm_wait_excp: cross addr_type,op_type,data_type
        {
          bins start2idle = binsof(addr_type.addr_fsmr)&&binsof(op_type.rd)&&binsof(data_type.fsmr_start);
          bins arbit_lost = binsof(addr_type.addr_cmdr)&&binsof(op_type.rd)&&binsof(data_type.cmdr_err);
	}
        dpr_set_wait: cross addr_type,op_type,cov_wbdata
        {
          bins dpr_wait = binsof(addr_type.addr_dpr)&&binsof(op_type.wr)&&binsof(cov_wbdata);
	}

        cmdr_read_nack: cross addr_type,op_type,data_type
        {
          bins read_nack = binsof(addr_type.addr_fsmr)&&binsof(op_type.rd)&&binsof(data_type.cmdr_readNACK);
	}
    endgroup


    //i2c_configuration i2c_config;
    //wb_configuration wb_config;

    function new(string name="",ncsu_component_base parent = null);
        super.new(name,parent);
	coverage_cg = new;
    endfunction
    function void sample_coverage();
        coverage_cg.sample();
    endfunction

    function void set_configuration(i2cmb_env_configuration cfg);
    	configuration = cfg;
    endfunction

    virtual function void nb_put(T trans);
      //$display({get_full_name()," ",trans.convert2string()});
      cov_wb_data = trans.wb_data_monitor;
      cov_wb_addr = trans.wb_addr_monitor;
      cov_wb_op = trans.wb_we_monitor;
      //$display("i2cmb_coverage data=%d,addr=%d,op=%d",trans.wb_data_monitor,trans.wb_addr_monitor,trans.wb_we_monitor);
      coverage_cg.sample();
    endfunction

endclass
