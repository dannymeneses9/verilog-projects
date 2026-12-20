module baud_gen #(parameter CLKS_PER_BIT = 868) (
    input wire clk,
    input wire rst,
    output wire tick
);

reg [$clog2(CLKS_PER_BIT)-1 : 0] count;

always @(posedge clk) begin
    if (rst || count == CLKS_PER_BIT - 1) count <= 0;
    else count <= count + 1;
end

assign tick = (count == CLKS_PER_BIT - 1);

endmodule