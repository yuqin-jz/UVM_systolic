#comp_systolica_pkg:
#	vlog $(SYSTOLICA_HOME)/verification_ip/interface_packages/systolica_pkg/src/systolica_if.sv
#	vlog $(SYSTOLICA_HOME)/verification_ip/interface_packages/systolica_pkg/systolica_pkg.sv
UVM_INC ?= $(UVM_HOME)/src

comp_systolica_pkg:
	vlog -sv \
	     +incdir+$(UVM_INC) \
	     +incdir+$(SYSTOLICA_HOME)/verification_ip/interface_packages/systolica_pkg/src \
	     $(SYSTOLICA_HOME)/verification_ip/interface_packages/systolica_pkg/src/systolica_if.sv

	vlog $(SYSTOLICA_HOME)/verification_ip/interface_packages/systolica_pkg/dpi_pkg.sv
	vlog -sv \
	     +incdir+$(UVM_INC) \
	     +incdir+$(SYSTOLICA_HOME)/verification_ip/interface_packages/systolica_pkg/src \
	     $(SYSTOLICA_HOME)/verification_ip/interface_packages/systolica_pkg/systolica_pkg.sv

