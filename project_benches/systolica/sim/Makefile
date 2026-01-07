# Copyright © 2025 <Your Name>
# All Rights Reserved.
#
# This file was created by the author as part of a take-home interview
# assignment and is provided for evaluation purposes only.
TESTNAME ?= systolica_largeM_test
TEST_SEED ?= 12345
TEST_VERBOSITY=UVM_MEDIUM
#GEN_SEQ_TYPE ?= sequence_two
RTL     := ../rtl/systolica.sv
TOP     := ../testbench/top.sv
UVM_L   := -L mtiUvm

DW_TOP ?= 4
SIM_DEFS += +define+DW_TOP=$(DW_TOP)
export SYSTOLICA_HOME ?= $(PWD)/../../..

include $(SYSTOLICA_HOME)/verification_ip/interface_packages/systolica_pkg/Makefile
include $(SYSTOLICA_HOME)/verification_ip/environment_packages/systolica_env_pkg/Makefile


clean: 
	rm -rf work *.wlf transcript 

compile_SYSTOLICA:
	vlog +cover=bcesft ../rtl/systolica.sv

comp_bench: com_systolica_cfg_pkg comp_systolica_pkg comp_systolica_env_pkg
	#vlog ../../../verification_ip/environment_packages/systolica_env_pkg/systolica_refmodel/dpi_pkg.sv
	vlog ../testbench/top.sv

optimize:
	vopt +acc top -o optimized_debug_top_tb

compile: compile_SYSTOLICA comp_bench optimize

run_cli:
	vsim -c $(UVM_L) optimized_debug_top_tb -coverage -l $(TESTNAME)_$(TEST_SEED).log\
	     -sv_seed $(TEST_SEED) +UVM_TESTNAME=$(TESTNAME) \
	     +UVM_VERBOSITY=$(TEST_VERBOSITY)\
	    $(SIM_DEFS)\
	     -do "set NoQuitOnFinish 1;run -all; \
	          coverage attribute -name TESTNAME -value $(TESTNAME); \
	          coverage save $(TESTNAME).$(TEST_SEED).ucdb; \
	          quit -f"
	     #-sv_lib uvmc_min_sc \


run_gui:
	vsim optimized_debug_top_tb \
             -coverage \
             -sv_seed $(TEST_SEED) \
             +UVM_TESTNAME=$(TESTNAME) \
             +UVM_VERBOSITY=$(TEST_VERBOSITY) \
	     $(SIM_DEFS)\
             -do "do wave.do; run -a"


simulate:
	vsim  -i -classdebug -msgmode both -do "do wave.do;" optimized_debug_top_tb

debug: clean compile optimize run_gui
debug1: clean compile optimize run_cli

convert_testplan:
	xml2ucdb -format Excel ./systolica_test_plan.xml ./systolica_test_plan.ucdb
	add testbrowser ./*.ucdb
merge_testplan:
	vcover merge -stats=none -strip 0 -totals sim_and_testplan_merged.ucdb ./*.ucdb 

report_coverage:
	vcover report -details -html -htmldir covhtmlreport -assert -directive -cvg -code bcefst -threshL 50 -threshH 90 ./sim_and_testplan_merged.ucdb

view_coverage:
	vsim  -viewcov ./sim_and_testplan_merged.ucdb
rerge_coverage_with_test_plan:
	xml2ucdb -format Excel ./systolica_test_plan.xml ./systolica_test_plan.ucdb
	add testbrowser ./*.ucdb
	vcover merge -stats=none -strip 0 -totals sim_and_testplan_merged.ucdb ./*.ucdb 
	vsim  -viewcov ./sim_and_testplan_merged.ucdb
	#vsim -do "load_ucdbs_and_merge_with_test_plan.do"      
