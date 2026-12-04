module debouncer #(parameter N = 4) (
    input wire clk,
    input wire rst, 
    input wire btn_in, 
    output btn_out);


/* synchronizer
- prevents metastability from reaching circuit
- no reset because the unknown value is replaced by btn_in
*/
reg sync1, sync2;
always @(posedge clk) begin
    sync1 <= btn_in;
end
always @(posedge clk) begin
    sync2 <= sync1;
end
endmodule