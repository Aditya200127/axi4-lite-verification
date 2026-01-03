TOP=tb_axi_lite
VERILATOR?=verilator

all: sim_axi_lite

sim_axi_lite: tb_axi_lite.sv axi_lite_ram.sv axi_lite_master_bfm.sv axi_lite_pkg.sv
	$(VERILATOR) -Wall --cc --exe --build \
		--timing -O2 \
		--top-module $(TOP) \
		tb_axi_lite.sv axi_lite_ram.sv axi_lite_master_bfm.sv axi_lite_pkg.sv \
		-o sim_axi_lite

clean:
	rm -rf obj_dir sim_axi_lite
