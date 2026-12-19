module edge_detect (
    input clk, sig_in,
    output pulse
);

reg sig_prev = 0;

always @(posedge clk) begin
    sig_prev <= sig_in;
end

assign pulse = sig_in & ~sig_prev;

endmodule