module uart_top (
    input wire clk,
    input wire btnC,
    input wire RsRx,
    output wire RsTx,
    output reg [7:0] led
);

wire rst, rx_valid, framing_error, tx_busy;
wire [7:0] rx_data;

debouncer #(.N(1_000_000)) btn_db (.clk(clk), .rst(1'b0), .btn_in(btnC), .btn_out(rst), .btn_rise());
uart_rx rx_inst (.rx(RsRx), .clk(clk), .rst(rst), .rx_data(rx_data), .rx_valid(rx_valid), .framing_error(framing_error));
uart_tx tx_inst (. clk(clk), .rst(rst), .tx_data(rx_data), .tx_start(rx_valid), .tx(RsTx));

always @(posedge clk)
    if (rst) led <= 8'd0;
    else if (rx_valid) led <= rx_data;
endmodule