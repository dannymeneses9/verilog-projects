`timescale 1ns/1ps
module tb_uart_tx;

/// define clk, rst
reg clk = 0, rst = 1;
always #5 clk = ~clk;

/// instantiate design

reg tx_start = 0;
reg [7:0] tx_data = 8'h4B;
wire tx, tx_busy;
uart_tx #(.CLKS_PER_BIT(4)) dut (.clk(clk), .rst(rst), .tx_start(tx_start), .tx_data(tx_data), .tx(tx), .tx_busy(tx_busy));

/// 


integer errors = 0;
task check(input [31:0] got, input [31:0] exp);
  if (got !== exp) begin
    $display("FAIL t=%0t: got %0d, expected %0d", $time, got, exp);
    errors = errors + 1;
  end
endtask

task expect_bit(input b);
    integer i;
    for (i = 0; i < 4; i = i + 1) begin
        check(tx, b); check(tx_busy, 1); @(negedge clk); #1;
    end
endtask

initial begin
    $dumpfile("build/wave.vcd");
    $dumpvars(0, tb_uart_tx);
    #20 rst = 0;

    /// stimulus and check() calls
    tx_start = 0; tx_data = 8'h4B;

    // idle check
    @(negedge clk); #1; check(tx, 1);

    // 4 cycles per bit
    @(negedge clk); #1; tx_start = 1; @(negedge clk); tx_start = 0; tx_data = 8'h3A; @(negedge clk); #1;
    expect_bit(0);
    expect_bit(1);
    expect_bit(1);
    expect_bit(0);
    expect_bit(1);
    expect_bit(0);
    expect_bit(0);
    expect_bit(1);
    expect_bit(0);
    repeat (4) begin check(tx, 1); @(negedge clk); #1; end
    check(tx_busy, 0); check(tx, 1);

    // back-to-back bytes
    @(negedge clk); #1; tx_start = 1; @(negedge clk); tx_start = 0; @(negedge clk); #1;
    expect_bit(0);
    expect_bit(0);
    expect_bit(1);
    expect_bit(0);
    expect_bit(1);
    expect_bit(1);
    expect_bit(1);
    expect_bit(0);
    expect_bit(0);
    repeat (4) begin check(tx, 1); @(negedge clk); #1; end
    check(tx_busy, 0); check(tx, 1);
    /// 

    if (errors == 0) $display("PASS");
    else $display("FAILED with %0d errors", errors);
    $finish;
end

endmodule