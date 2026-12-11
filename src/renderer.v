

module renderer (
    input  wire        video_on,
    input  wire [9:0]  x,
    input  wire [9:0]  y,
    input  wire [9:0]  keeper_x,   // centre of the GK
    input  wire [9:0]  keeper_y,   // top of theGK
    input  wire [9:0]  ball_x,     // top-left of the ball
    input  wire [9:0]  ball_y,
    input  wire        ball_show,  // draw the ball this frame? check later
    input  wire        text_on,    
    input  wire [23:0] stands_rgb, // stands colour (flashes on SAVE / GOAL)
    output reg  [23:0] rgb         
);
    
    localparam GOAL_L    = 160, GOAL_R   = 480;   // outer edges of the posts
    localparam POST_W    = 8;
    localparam BAR_TOP   = 80,  BAR_BOT  = 88;
    localparam GOAL_LINE = 240, LINE_H   = 4;
    localparam SPOT_X    = 320, SPOT_Y   = 400, SPOT_R = 4;
    localparam KEEP_HALF = 20,  KEEP_H   = 60;    
    localparam BALL_SIZE = 12;

    //Colours 
    localparam C_WHITE  = 24'hFFFFFF;
    localparam C_NET    = 24'hB0B0B0;
    localparam C_NETBG  = 24'h2E6B2E;
    localparam C_GRASS1 = 24'h2E8B2E;
    localparam C_GRASS2 = 24'h3A9E3A;
    localparam C_KEEPER = 24'hFF8C00;   // bright orange keeper kit like tottenham
    localparam C_GLOVES = 24'hFFE000;
    localparam C_BALL   = 24'hF5F5F5;
    localparam C_BLACK  = 24'h000000;

    
    wire in_ball   = ball_show &&
                     (x >= ball_x) && (x < ball_x + BALL_SIZE) &&
                     (y >= ball_y) && (y < ball_y + BALL_SIZE);

    wire in_keeper = (x + KEEP_HALF >= keeper_x) && (x < keeper_x + KEEP_HALF) &&
                     (y >= keeper_y) && (y < keeper_y + KEEP_H);
    
    wire in_gloves = in_keeper && (y < keeper_y + 10) &&
                     ((x + KEEP_HALF < keeper_x + 8) || (x + 8 >= keeper_x + KEEP_HALF));

    wire in_bar    = (x >= GOAL_L) && (x < GOAL_R) && (y >= BAR_TOP) && (y < BAR_BOT);
    wire in_posts  = (y >= BAR_TOP) && (y < GOAL_LINE) &&
                     (((x >= GOAL_L) && (x < GOAL_L + POST_W)) ||
                      ((x >= GOAL_R - POST_W) && (x < GOAL_R)));
    wire in_goal   = (x >= GOAL_L + POST_W) && (x < GOAL_R - POST_W) &&
                     (y >= BAR_BOT) && (y < GOAL_LINE);
    wire net_line  = (x[3:0] == 4'd0) || (y[3:0] == 4'd0);   // grid every 16 px
    wire in_line   = (y >= GOAL_LINE) && (y < GOAL_LINE + LINE_H);
    wire in_spot   = (x + SPOT_R >= SPOT_X) && (x < SPOT_X + SPOT_R) &&
                     (y + SPOT_R >= SPOT_Y) && (y < SPOT_Y + SPOT_R);
    wire in_stands = (y < BAR_TOP) || ((y < GOAL_LINE) && !in_goal && !in_posts);

    
    always @(*) begin
        if (!video_on)       rgb = C_BLACK;     
        else if (text_on)    rgb = C_WHITE;
        else if (in_ball)    rgb = C_BALL;
        else if (in_gloves)  rgb = C_GLOVES;
        else if (in_keeper)  rgb = C_KEEPER;
        else if (in_bar)     rgb = C_WHITE;
        else if (in_posts)   rgb = C_WHITE;
        else if (in_goal)    rgb = net_line ? C_NET : C_NETBG;
        else if (in_stands)  rgb = stands_rgb;
        else if (in_line)    rgb = C_WHITE;
        else if (in_spot)    rgb = C_WHITE;
        else                 rgb = (y[5]) ? C_GRASS1 : C_GRASS2;  
    end
endmodule
