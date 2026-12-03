`timescale 1ns/1ps
module tb_top;
  reg clk = 0, rst = 1;
  always #5 clk = ~clk;  // 100 MHz clock

  // Instantiate your design here (DUT = device under test)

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

    // Put stimulus and check() calls here

    if (errors == 0) $display("PASS");
    else $display("FAILED with %0d errors", errors);
    $finish;
  end
endmodule