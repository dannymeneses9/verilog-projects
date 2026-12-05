module alu #(parameter WIDTH = 8) (
    input wire [WIDTH-1:0] a,
    input wire [WIDTH-1:0] b,
    input wire [2:0] op,
    output reg [WIDTH-1:0] result,
    output reg zero,
    output reg negative,
    output reg carry,
    output reg overflow
);

reg [WIDTH:0] sum;
wire [WIDTH-1:0] bnot = ~b;

always @(*) begin
    sum = 0; result = 0; zero = 0; negative = 0; carry = 0; overflow = 0;
    case (op)
    3'b000: begin
        sum = a + b;
        result = sum[WIDTH-1:0];
        carry = sum[WIDTH];
        overflow = ~(a[WIDTH-1] ^ b[WIDTH-1]) & (sum[WIDTH-1] ^ a[WIDTH-1]);
    end
    3'b001: begin
        sum = a + bnot + 1;
        result = sum[WIDTH-1:0];
        carry = sum[WIDTH];
        overflow = (a[WIDTH-1] ^ b[WIDTH-1]) & (sum[WIDTH-1] ^ a[WIDTH-1]);
    end
    3'b010: result = a & b;
    3'b011: result = a | b;
    3'b100: result = a ^ b;
    3'b101: result = a << b[$clog2(WIDTH)-1:0];
    3'b110: result = a >> b[$clog2(WIDTH)-1:0];
    3'b111: result = $signed(a) < $signed(b);
    endcase

    zero = result == 0;
    negative = result[WIDTH-1];
end
endmodule