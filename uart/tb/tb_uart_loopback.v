`timescale 1ns/1ps
module tb_uart_loopback;

/// define clk, rst
reg clk = 0, rst = 1;
always #5 clk = ~clk;

/// instantiate design
reg tx_start = 0;
reg [7:0] tx_data;
wire line, tx_busy, rx_valid, framing_error;
wire [7:0] rx_data;
uart_tx #(.CLKS_PER_BIT(4)) transmitter (.clk(clk), .rst(rst), .tx_start(tx_start), .tx_data(tx_data), .tx(line), .tx_busy(tx_busy));
uart_rx #(.CLKS_PER_BIT(4)) receiver (.clk(clk), .rst(rst), .rx(line), .rx_data(rx_data), .rx_valid(rx_valid), .framing_error(framing_error));
/// 

integer i;
integer errors = 0;
task check(input [31:0] got, input [31:0] exp);
  if (got !== exp) begin
    $display("FAIL t=%0t: got %0d, expected %0d", $time, got, exp);
    errors = errors + 1;
  end
endtask

integer fe_count = 0;
always @(posedge clk) begin
    if (framing_error) fe_count = fe_count + 1;
end

initial begin
    $dumpfile("build/wave.vcd");
    $dumpvars(0, tb_uart_loopback);
    #20 rst = 0;

    /// stimulus and check() calls
    for (i = 0; i < 256; i = i + 1) begin
      @(negedge clk); tx_data = i; tx_start = 1;
      @(negedge clk); tx_start = 0;
      wait(rx_valid); #1;
      check(rx_data, i);
      wait(~tx_busy);
    end
    check(fe_count, 0);
    /// 

    if (errors == 0) $display("PASS");
    else $display("FAILED with %0d errors", errors);
    $finish;
end
endmodule