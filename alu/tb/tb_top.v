`default_nettype none
`timescale 1ns/1ps
module tb_top;
  
  localparam WIDTH = 8;
  reg [WIDTH-1:0] a, b;
  reg [2:0] op;
  wire [WIDTH-1:0] result;
  wire zero, negative, carry, overflow;

  // instantiate design
  alu #(.WIDTH(WIDTH)) DUT (
  .a(a), 
  .b(b), 
  .op(op), 
  .result(result), 
  .zero(zero), 
  .negative(negative), 
  .carry(carry), 
  .overflow(overflow)
  );

  integer errors = 0;
  task check(input [WIDTH-1:0] exp_result, input exp_zero, input exp_negative, input exp_carry, input exp_overflow);
    if ((result !== exp_result) || (zero !== exp_zero) || (negative !== exp_negative) || (carry !== exp_carry) || (overflow !== exp_overflow)) begin
      $display("FAIL a=%0d, b=%0d, op=%0b: result %0d/%0d zero %0d/%0d negative %0d/%0d carry %0d/%0d overflow %0d/%0d",
      a, b, op, result, exp_result, zero, exp_zero, negative, exp_negative, carry, exp_carry, overflow, exp_overflow);
      errors = errors + 1;
    end
  endtask

  initial begin
    $dumpfile("build/wave.vcd");
    $dumpvars(0, tb_top);

    // stimulus and check() calls
    // directed tests
      a = 0; b = 0; op = 0;
      #1; check(0, 1, 0, 0, 0);
      #1; a = 255; b = 1;
      #1; check(256, 0, 0, 1, 0);
      #1; a = 127; b = 1;
      #1; check(128, 0, 0, 0, 1);
      #1; a = 128; b = 128;
      #1; check(256, 0, 0, 1, 1);
      #1; a = 5; b = 3; op = 3'b010;
      #1; check(2, 0, 0, 0, 0);
      #1; a = 0; b = 1;
      #1; check(-1, 0, 1, 0, 0);
      #1; a = 128; b = 1;
      #1; check(127, 0, 0, 1, 1);

    if (errors == 0) $display("PASS");
    else $display("FAILED with %0d errors", errors);
    $finish;
  end
endmodule