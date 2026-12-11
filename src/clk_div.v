
module clk_div (
    input  wire clk_50,   // 50 MHz board oscillator (CLOCK_50)
    output reg  clk_25    
);
    initial clk_25 = 1'b0;

    always @(posedge clk_50)
        clk_25 <= ~clk_25; 
endmodule
