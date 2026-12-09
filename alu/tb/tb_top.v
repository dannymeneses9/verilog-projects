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

  reg [WIDTH-1:0] ref_result;
  reg ref_zero, ref_negative, ref_carry, ref_overflow;

  integer errors = 0;
  task check(input [WIDTH-1:0] exp_result, input exp_zero, input exp_negative, input exp_carry, input exp_overflow);
    if ((result !== exp_result) || (zero !== exp_zero) || (negative !== exp_negative) || (carry !== exp_carry) || (overflow !== exp_overflow)) begin
      $display("FAIL a=%0d, b=%0d, op=%0b: result %0d/%0d zero %0d/%0d negative %0d/%0d carry %0d/%0d overflow %0d/%0d",
      a, b, op, result, exp_result, zero, exp_zero, negative, exp_negative, carry, exp_carry, overflow, exp_overflow);
      errors = errors + 1;
    end
  endtask

  task model;
    integer ua, sa, ub, sb, ures, sres, shift;
    begin
      ref_result = 0; ref_zero = 0; ref_negative = 0; ref_carry = 0; ref_overflow = 0;
      ua = a;
      sa = $signed(a);
      ub = b;
      sb = $signed(b);
      ures = 0;
      sres = 0;
      shift = ub % WIDTH;
      case (op)
        3'b000: begin
          ures = ua + ub;
          sres = sa + sb;
          ref_carry = ures > ((1 << WIDTH) - 1);
          ref_overflow = sres > (1 << (WIDTH-1)) - 1 || sres < -(1 << (WIDTH-1));
          ref_result = ures;
        end
        3'b001: begin
          ures = ua - ub;
          sres = sa - sb;
          ref_carry = ua >= ub;
          ref_overflow = sres > (1 << (WIDTH-1)) - 1 || sres < -(1 << (WIDTH-1));
          ref_result = ures;
        end
        3'b010: ref_result = a & b;
        3'b011: ref_result = a | b;
        3'b100: ref_result = a ^ b;
        3'b101: ref_result = ua * (2 ** shift);
        3'b110: ref_result = ua / (2 ** shift);
        3'b111: ref_result = sa < sb;
      endcase
      ref_zero = ref_result == 0;
      ref_negative = ref_result[WIDTH-1];
    end
  endtask

  initial begin
    $dumpfile("build/wave.vcd");
    $dumpvars(0, tb_top);

    // stimulus and check() calls
    // directed tests
    a = 0; b = 0; op = 0;
    #1; check(0, 1, 0, 0, 0);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 255; b = 1;
    #1; check(0, 1, 0, 1, 0);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 127; b = 1;
    #1; check(128, 0, 1, 0, 1);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 128; b = 128;
    #1; check(0, 1, 0, 1, 1);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 5; b = 3; op = 1;
    #1; check(2, 0, 0, 1, 0);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 0; b = 1;
    #1; check(8'b1111_1111, 0, 1, 0, 0);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 128; b = 1;
    #1; check(127, 0, 0, 1, 1);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 8'b1100_1010; b = 8'b1010_0110; op = 3'b010;
    #1; check(8'b1000_0010, 0, 1, 0, 0);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 8'b1100_1010; b = 8'b1010_0110; op = 3'b011;
    #1; check(8'b1110_1110, 0, 1, 0, 0);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 8'b1100_1010; b = 8'b1010_0110; op = 3'b100;
    #1; check(8'b0110_1100, 0, 0, 0, 0);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 1; b = 7; op = 3'b101;
    #1; check(8'b1000_0000, 0, 1, 0, 0);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 1; b = 8; op = 3'b101;
    #1; check(8'b0000_0001, 0, 0, 0, 0);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 128; b = 7; op = 3'b110;
    #1; check(8'b0000_0001, 0, 0, 0, 0);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 255; b = 1; op = 3'b111;
    #1; check(1, 0, 0, 0, 0);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);
    a = 1; b = 255; op = 3'b111;
    #1; check(0, 1, 0, 0, 0);
    model; check(ref_result, ref_zero, ref_negative, ref_carry, ref_overflow);

    // reference model


    if (errors == 0) $display("PASS");
    else $display("FAILED with %0d errors", errors);
    $finish;
  end
endmodule