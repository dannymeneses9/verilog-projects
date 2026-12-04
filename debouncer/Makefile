TOP = tb_top
SRC = $(wildcard rtl/*.v) $(wildcard tb/*.v)

sim:
	mkdir -p build
	iverilog -g2012 -s $(TOP) -o build/sim.vvp $(SRC)
	vvp build/sim.vvp

wave: sim
	gtkwave build/wave.vcd debouncer.gtkw

clean:
	rm -rf build