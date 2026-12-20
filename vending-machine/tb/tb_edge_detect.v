`timescale 1ns/1ps
module tb_edge_detect;

// signals
reg clk, sig_in;
wire pulse;
integer errors;

// instantiate edge detector
edge_detect dut (
    .clk(clk), 
    .sig_in(sig_in),
    .pulse(pulse)
);

// clock generator (100 MHz clk matches Basys 3)
initial clk = 0;
always #5 clk = ~clk;


// tasks
task idle;
input integer n;
begin
    repeat (n) @(negedge clk);
end
endtask

task check;
input exp_pulse;
begin
    if (exp_pulse !== pulse) begin
        errors = errors + 1;
        $display ("FAILED at time %0t: expected pulse = %b, got %b",
                  $time, exp_pulse, pulse);
    end
end
endtask

task press_start;
begin
    @(negedge clk) sig_in = 1; #1;
end
endtask

task press_end;
begin
    @(negedge clk);
    sig_in = 0; #1;
end
endtask

// initial block with tests
initial begin
    errors = 0; sig_in = 0;

    // test 1 (1-cycle press)
    press_start; check(1); press_end; check(0);
    idle(2);

    // test 2 (5-cycle press)
    press_start; check(1); idle(1); check(0); idle(3); press_end; check(0);
    idle(2);

    // test 3 (20-cycle press)
    press_start; check(1); idle(1); check(0); idle(18); press_end; check(0);
    idle(2);

    // test 4 (2 presses)
    press_start; check(1); press_end; check(0);
    idle(3); check(0);
    press_start; check(1); press_end; check(0);
    idle(2);

    // test 5 (no press)
    idle(10); check(0);
    idle(2);

    if (errors == 0) $display("PASSED");
    else $display("FAILED: %0d errors", errors);
    $finish;
end

initial begin
    $dumpfile("build/wave.vcd");
    $dumpvars(0, tb_edge_detect);
end

endmodule