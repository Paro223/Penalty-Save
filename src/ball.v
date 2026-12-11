
module ball #(
    parameter SPOT_X = 314, SPOT_Y = 394  
)(
    input  wire       clk,
    input  wire       reset,
    input  wire       frame_tick,
    input  wire       new_kick,   
    input  wire       moving,     
    input  wire [1:0] dir,        
    input  wire [4:0] speed,      
    output reg  [9:0] x,          
    output reg  [9:0] y
);
    wire [4:0] side_step = speed >> 1;   

    initial begin x = SPOT_X; y = SPOT_Y; end

    always @(posedge clk) begin
        if (reset || new_kick) begin
            x <= SPOT_X;
            y <= SPOT_Y;
        end else if (frame_tick && moving) begin
            y <= y - speed;
            if (dir == 2'd1)      x <= x - side_step;
            else if (dir == 2'd2) x <= x + side_step;
        end
    end
endmodule
