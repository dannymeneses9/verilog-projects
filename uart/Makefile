TOP = tb_uart_loopback
SRC = $(wildcard rtl/*.v) $(wildcard tb/*.v)

sim:
	mkdir -p build
	iverilog -g2012 -s $(TOP) -o build/sim.vvp $(SRC)
	vvp build/sim.vvp

wave: sim
	gtkwave build/wave.vcd uart.gtkw

clean:
	rm -rf build