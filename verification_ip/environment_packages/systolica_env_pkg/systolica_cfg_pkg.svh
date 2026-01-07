// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

// systolica_cfg_pkg.sv
package systolica_cfg_pkg;
  //import systolica_pkg::*;   // 你定义 item/seq/env 等类的主包

  `include "systolica_def.svh"        // 引入宏

  localparam int N_TOP  = `N_TOP;     // 把宏转成本包内常量
  localparam int DW_TOP = `DW_TOP;

  // 绑定参数后的别名（写起来更干净）
  //typedef systolica_env#(N_TOP , DW_TOP) env_t;
  //typedef systolica_agent#(N_TOP , DW_TOP) agent_t;
  //typedef systolica_driver#(N_TOP, DW_TOP) drv_t;
  //typedef systolica_monitor#(N_TOP, DW_TOP) mon_t;
  //typedef systolica_seq_item#(N_TOP, DW_TOP) item_t;
  //typedef systolica_largeM_sequence#(N_TOP, DW_TOP) seq_t;
  //typedef systolica_if#(DW_TOP, N_TOP) if_t;
endpackage

