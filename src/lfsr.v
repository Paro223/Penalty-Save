
module lfsr (
    input  wire        clk,
    input  wire        reset,
    output reg  [15:0] value
);
    wire feedback = value[15] ^ value[13] ^ value[12] ^ value[10];

    initial value = 16'hACE1;        

    always @(posedge clk) begin
        if (reset)
            value <= 16'hACE1;       //try to avoid 0s here
        else
            value <= {value[14:0], feedback};
    end
endmodule
