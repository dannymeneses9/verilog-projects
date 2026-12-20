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
always @(*) begin
    next = current;
    case (current)
    S0: begin
        if (N) next = S5;
        else if (D) next = S10;
    end
    S5: begin
        if (N) next = S10;
        else if (D) next = S15;
    end
    S10: begin
        if (N) next = S15;
        else if (D) next = S15;
    end
    S15: begin
        // coin inserted while dispensing counts toward next purchase
        if (N) next = S5;
        else if (D) next = S10;
        else next = S0;
    end
    default: next = S0;
    endcase
end

// output logic
assign dispense = (current == S15);
endmodule