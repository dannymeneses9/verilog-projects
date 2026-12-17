module vending_fsm (
    input clk,
    input rst,
    input N,
    input D,
    output dispense
);

// name each state; makes it easier to read
localparam S0  = 2'b00,
           S5  = 2'b01,
           S10 = 2'b10,
           S15 = 2'b11;

// 2-bit regs for current and next states
reg [1:0] current, next;

// state register
always @(posedge clk) begin
    if (rst) begin
        current <= S0;
    end else begin
        current <= next;
    end
end

// next-state logic

endmodule