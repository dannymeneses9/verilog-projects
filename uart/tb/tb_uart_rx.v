`timescale 1ns/1ps
module tb_uart_rx;

/// define clk, rst
reg clk = 0, rst = 1;
always #5 clk = ~clk;

/// instantiate design
reg rx = 1;
wire [7:0] rx_data;
wire rx_valid, framing_error;
uart_rx #(.CLKS_PER_BIT(4)) dut (.clk(clk), .rst(rst), .rx(rx), .rx_data(rx_data), .rx_valid(rx_valid), .framing_error(framing_error));

/// 


integer errors = 0;
task check(input [31:0] got, input [31:0] exp);
  if (got !== exp) begin
    $display("FAIL t=%0t: got %0d, expected %0d", $time, got, exp);
    errors = errors + 1;
  end
endtask

task send_byte (input [7:0] b, input stop);
integer i;
rx = 0; repeat (4) @(negedge clk);
for (i = 0; i < 8; i = i + 1) begin
    rx = b[i]; repeat (4) @(negedge clk);
end
rx = stop; repeat (4) @(negedge clk);
endtask

integer valid_count = 0, fe_count = 0;
always @(posedge clk) begin
    if (rx_valid) valid_count = valid_count + 1;
    if (framing_error) fe_count = fe_count + 1;
end

initial begin
    $dumpfile("build/wave.vcd");
    $dumpvars(0, tb_uart_rx);
    #20 rst = 0;

    /// stimulus and check() calls

    // basic test
    repeat (4) @(negedge clk);
    rx = 1; send_byte(8'h4B, 1);
    wait (rx_valid); #1;
    check(rx_data, 8'h4B);
    check(framing_error, 0);

    // framing error test
    send_byte(8'h3B, 0); 
    wait(framing_error); #1;
    check(rx_valid, 0); rx = 1;

    // glitch test
    repeat (10) @(negedge clk);
    valid_count = 0; fe_count = 0;
    rx = 0; @(negedge clk); rx = 1;
    repeat(40) @(negedge clk); 
    check(valid_count, 0); check(fe_count, 0);
    send_byte(8'h3A, 1); wait(rx_valid); #1;
    check(rx_data, 8'h3A);
    /// 

    if (errors == 0) $display("PASS");
    else $display("FAILED with %0d errors", errors);
    $finish;
end

endmodule