`timescale 1ns/1ps
module tb_top;
  reg clk = 0, rst = 1;
  always #5 clk = ~clk;  // 100 MHz

  // Instantiate design here

reg btn_in = 0;
wire btn_out;
reg btn_rise;
debouncer #(.N(4)) dut (.clk(clk), .rst(rst), .btn_in(btn_in), .btn_out(btn_out), .btn_rise(btn_rise));

  integer errors = 0;
  task check(input [31:0] got, input [31:0] exp);
    if (got !== exp) begin
      $display("FAIL t=%0t: got %0d, expected %0d", $time, got, exp);
      errors = errors + 1;
    end
  endtask

  initial begin
    $dumpfile("build/wave.vcd");
    $dumpvars(0, tb_top);
    #20 rst = 0;

    // stimulus and check() calls

    // synchronizer test
    @(negedge clk);
    btn_in = 1;
    @(posedge clk); #1;
    check(dut.sync2, 0);
    @(posedge clk); #1;
    check(dut.sync2, 1); 
    @(negedge clk);
    btn_in = 0;
    @(posedge clk); #1;
    check(dut.sync2, 1);
    @(posedge clk); #1;
    check(dut.sync2, 0); 
    
    // clean press
    @(negedge clk);
    btn_in = 1;
    repeat (5) @(posedge clk); #1;
    check(btn_out, 0);
    @(posedge clk); #1;
    check(btn_out, 1);
    check(btn_rise, 0);
    @(posedge clk); #1;
    check(btn_rise, 1);
    @(posedge clk); #1;
    check(btn_rise, 0);

    // release
    @(negedge clk);
    btn_in = 0;
    repeat (5) @(posedge clk); #1;
    check(btn_out, 1);
    check(btn_rise, 0);
    @(posedge clk); #1;
    check(btn_out, 0);
    check(btn_rise, 0);

    // short glitch
    @(negedge clk);
    btn_in = 1;
    repeat (3) @(negedge clk);
    btn_in = 0;
    repeat (10) @(posedge clk); #1;
    check(btn_out, 0);

    // bounce
    repeat (10) begin
      @(negedge clk);
      btn_in = ~btn_in;
    end
    @(posedge clk); #1;
    check(btn_out, 0);
    check(btn_rise, 0);
    @(negedge clk);
    btn_in = 1;
    repeat (5) @(posedge clk); #1;
    check(btn_out, 0);
    check(btn_rise, 0);
    @(posedge clk); #1;
    check(btn_out, 1);
    check(btn_rise, 0);
    @(posedge clk); #1;
    check(btn_out, 1);
    check(btn_rise, 1);
    @(posedge clk); #1;
    check(btn_out, 1);
    check(btn_rise, 0);

    if (errors == 0) $display("PASS");
    else $display("FAILED with %0d errors", errors);
    $finish;
  end
endmodule