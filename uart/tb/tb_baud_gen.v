`timescale 1ns/1ps
module tb_baud_gen;

/// define clk, rst
reg clk = 0, rst = 1;
always #5 clk = ~clk;

/// instantiate design

wire tick;
baud_gen #(.CLKS_PER_BIT(4)) dut (.clk(clk), .rst(rst), .tick(tick));

/// 


integer errors = 0;
task check(input [31:0] got, input [31:0] exp);
  if (got !== exp) begin
    $display("FAIL t=%0t: got %0d, expected %0d", $time, got, exp);
    errors = errors + 1;
  end
endtask

initial begin
  $dumpfile("build/wave.vcd");
  $dumpvars(0, tb_baud_gen);
  #20 rst = 0;

  /// stimulus and check() calls
  // 4 period test
  repeat (4) begin
    @(negedge clk); #1; check(tick, 0);
    @(negedge clk); #1; check(tick, 0);
    @(negedge clk); #1; check(tick, 0);
    @(negedge clk); #1; check(tick, 1);
  end

  // rst test
  @(negedge clk); @(negedge clk);
  rst = 1; @(negedge clk); rst = 0; 
  #1; check(tick, 0);
  @(negedge clk); #1; check(tick, 0);
  @(negedge clk); #1; check(tick, 0);
  @(negedge clk); #1; check(tick, 1);
  /// 

  if (errors == 0) $display("PASS");
  else $display("FAILED with %0d errors", errors);
  $finish;
end

endmodule