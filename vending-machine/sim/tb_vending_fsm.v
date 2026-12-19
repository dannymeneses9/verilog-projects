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

task insert_nickel_now;
begin
    N = 1;
    @(negedge clk) N = 0;
end
endtask

// initial block with tests
initial begin
    errors = 0; N = 0; D = 0; rst = 1;

    idle(2); rst = 0;
    
    // test 1 (N N N)
    insert_nickel; check(0);
    insert_nickel; check(0);
    insert_nickel; check(1);
    idle(1); check(0);
    
    // test 2 (D N)
    insert_dime; check(0);
    insert_nickel; check(1);
    idle(1); check(0);

    // test 3 (N D)
    insert_nickel; check(0);
    insert_dime; check(1);
    idle(1); check(0);

    // test 4 (D D)
    insert_dime; check(0);
    insert_dime; check(1);
    idle(1); check(0);

    // test 5 (N ... N N)
    insert_nickel; idle(5); check(0);
    insert_nickel; insert_nickel; check(1);
    idle(1); check(0);

    // test 6 (N N reset N)
    insert_nickel; insert_nickel; 
    rst = 1; idle(1); rst = 0; check(0);
    insert_nickel; check(0);
    rst = 1; idle(1); rst = 0;

    // test 7 (inserted while dispensing)
    insert_nickel; insert_nickel; insert_nickel; check(1);
    insert_nickel_now; check(0);
    insert_nickel; insert_nickel; check(1);
    idle(1); check(0);

    if (errors == 0) $display("PASSED");
    else $display("FAILED: %0d errors", errors);
    $finish;
end

initial begin
    $dumpfile("tb_vending_fsm.vcd");
    $dumpvars(0, tb_vending_fsm);
end

endmodule