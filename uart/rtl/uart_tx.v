module uart_tx #(parameter CLKS_PER_BIT = 868) (
    input wire  clk,
    input wire  rst,
    input wire  tx_start,
    input wire  [7:0] tx_data,
    output reg tx,
    output wire tx_busy
);

initial tx = 1'b1;

localparam IDLE = 2'd0, START = 2'd1, DATA = 2'd2, STOP = 2'd3;
reg [1:0] state;
reg [7:0] data;
reg [2:0] index;
wire tick;
reg tx_next;

baud_gen #(.CLKS_PER_BIT(CLKS_PER_BIT)) bg (.clk(clk), .rst(rst || state == IDLE), .tick(tick));

always @(posedge clk) begin
    if (rst) begin
        state <= IDLE;
        data <= 8'd0;
        index <= 3'd0;
    end else begin
        case (state)
        IDLE: if (tx_start) begin
            data <= tx_data;
            state <= START;
        end
        START: if (tick) begin
            state <= DATA;
            index <= 0;
        end
        DATA: if (tick) begin
            if (index == 7) state <= STOP;
            else index <= index + 1;
        end
        STOP: if (tick) state <= IDLE;
        endcase
    end
    tx <= rst ? 1'b1 : tx_next;
end

always @(*) begin
    case (state)
    IDLE: tx_next = 1;
    START: tx_next = 0;
    DATA: tx_next = data[index];
    STOP: tx_next = 1;
    endcase
end

assign tx_busy = (state != IDLE);

endmodule