#UVMC_HOME ?= /mnt/apps/public/COE/mg_apps/questa2025.1_1/questasim/verilog_src/uvmc-2.3.2
comp_systolica_env_pkg:
#	#vlog $(SYSTOLICA_HOME)/verification_ip/environment_packages/systolica_env_pkg/systolica_env_pkg.sv
	#vlog -sv +incdir+$(UVMC_HOME)/src/connect \
	#     $(UVMC_HOME)/src/connect/sv/uvmc_pkg.sv
	vlog -sv \
	     +incdir+$(SYSTOLICA_HOME)/verification_ip/environment_packages/systolica_env_pkg/src \
	     $(SYSTOLICA_HOME)/verification_ip/environment_packages/systolica_env_pkg/systolica_env_pkg.svh

com_systolica_cfg_pkg:
	vlog -sv \
	     $(SYSTOLICA_HOME)/verification_ip/environment_packages/systolica_env_pkg/systolica_cfg_pkg.svh
	

