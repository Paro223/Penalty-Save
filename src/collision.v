
module collision #(
    parameter BALL_SIZE = 12,
    parameter KEEP_HALF = 20, KEEP_TOP = 180, KEEP_H = 60,
    parameter NET_Y = 150
)(
    input  wire [9:0] ball_x, ball_y,   
    input  wire [9:0] keeper_x,         
    output wire       saved,
    output wire       in_net
);
    
    
    
    wire overlap_x = (ball_x + BALL_SIZE + KEEP_HALF > keeper_x) &&
                     (ball_x < keeper_x + KEEP_HALF);
    wire overlap_y = (ball_y + BALL_SIZE > KEEP_TOP) &&
                     (ball_y < KEEP_TOP + KEEP_H);

    assign saved  = overlap_x && overlap_y;
    assign in_net = (ball_y <= NET_Y);
endmodule
