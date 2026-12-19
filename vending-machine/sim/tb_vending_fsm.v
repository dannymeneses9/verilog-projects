`timescale 1ns/1ps
module tb_vending_fsm;

// signals
reg clk, rst, N, D;
wire dispense;
integer errors;

// instantiate FSM
vending_fsm dut (
    .clk(clk), 
    .rst(rst), 
    .N(N), 
    .D(D), 
    .dispense(dispense)
);

// clock generator (100 MHz clk matches Basys 3)
initial clk = 0;
always #5 clk = ~clk;


// tasks
task insert_nickel;
begin
    @(negedge clk) N = 1;
    @(negedge clk) N = 0;
end
endtask

task insert_dime;
begin
    @(negedge clk) D = 1;
    @(negedge clk) D = 0;
end
endtask

task idle;
input integer n;
begin
    repeat (n) @(negedge clk);
end
endtask

task check;
input exp_dispense;
begin
    if (exp_dispense !== dispense) begin
        errors = errors + 1;
        $display ("FAILED at time %0t: expected dispense = %b, got %b",
                  $time, exp_dispense, dispense);
    end
end
endtask