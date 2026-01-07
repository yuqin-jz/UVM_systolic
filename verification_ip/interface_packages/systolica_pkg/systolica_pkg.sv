// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

package systolica_pkg;
	import uvm_pkg::*;
	import systolica_cfg_pkg::*;
	import dpi_pkg::*;
	`include "uvm_macros.svh"
        `include "src/systolica_seq_item.svh"
	`include "src/systolica_define.svh"
        `include "src/systolica_base_sequence.svh"
        `include "src/systolica_largeM_sequence.svh"
        `include "src/systolica_seamless_sequence.svh"
        `include "src/systolica_smallM_sequence.svh"
        `include "src/systolica_driver.svh"
        `include "src/systolica_monitor.svh"
        `include "src/systolica_driver_coverage.svh"
        `include "src/systolica_monitor_coverage.svh"
        `include "src/systolica_agent.svh"
endpackage
