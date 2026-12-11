// Controls:
//   KEY1      start a game / play again
//   KEY3      dive LEFT   (only while the ball is flying, once per kick)
//   KEY0      dive RIGHT
//   SW0       reset (up = reset)
//   SW1       two-player mode: a friend aims with SW9 (left) / SW8 (right)
// Displays:
//   HEX5 HEX4 = "r" + round number (1..5)
//   HEX3      = saves      HEX2 = "-"      HEX1 = goals
//   HEX0      = best number of saves since the board was switched on
//   LEDR8..4  = which of the 5 kicks you saved   LEDR9 = two-player mode
//   LEDR0     = heartbeat (should blink if the video is good and runniong on second screen)
module penalty_top #(
    parameter DEBOUNCE_BITS = 18
)(
    input  wire       CLOCK_50,
    input  wire [3:0] KEY,          
    input  wire [9:0] SW,
    output wire [9:0] LEDR,
    output wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5,
    output wire [7:0] VGA_R, VGA_G, VGA_B,
    output wire       VGA_HS, VGA_VS,
    output wire       VGA_CLK,
    output wire       VGA_BLANK_N,
    output wire       VGA_SYNC_N
);
    localparam S_IDLE = 3'd0, S_READY = 3'd1, S_FLIGHT = 3'd2,
               S_SAVE = 3'd3, S_GOAL  = 3'd4, S_OVER   = 3'd5;

    wire reset = SW[0];

    //Clocks
    wire clk_25;
    clk_div u_clk (.clk_50(CLOCK_50), .clk_25(clk_25));

    //VGA 
    wire [9:0] x, y;
    wire       video_on, frame_end;
    vga_controller u_vga (
        .clk_25(clk_25), .reset(reset),
        .hsync(VGA_HS), .vsync(VGA_VS),
        .video_on(video_on), .frame_end(frame_end),
        .x(x), .y(y)
    );

    //Buttons
    wire start_p, left_p, right_p;
    debounce #(.CNT_BITS(DEBOUNCE_BITS)) u_btn_start (.clk(clk_25), .btn_n(KEY[1]), .pressed(start_p));
    debounce #(.CNT_BITS(DEBOUNCE_BITS)) u_btn_left  (.clk(clk_25), .btn_n(KEY[3]), .pressed(left_p));
    debounce #(.CNT_BITS(DEBOUNCE_BITS)) u_btn_right (.clk(clk_25), .btn_n(KEY[0]), .pressed(right_p));

    //Game
    wire [2:0] state, round;
    wire [3:0] saves, goals, best;
    wire [1:0] shot_dir;
    wire [9:0] keeper_x, ball_x, ball_y;

    game_core u_game (
        .clk(clk_25), .reset(reset), .frame_tick(frame_end),
        .start_pulse(start_p), .left_pulse(left_p), .right_pulse(right_p),
        .two_player(SW[1]), .manual_dir(SW[9:8]),
        .state(state), .round(round), .saves(saves), .goals(goals), .best(best),
        .shot_dir(shot_dir), .keeper_x(keeper_x), .ball_x(ball_x), .ball_y(ball_y)
    );

     
    reg [5:0] frames = 6'd0;
    always @(posedge clk_25)
        if (frame_end) frames <= frames + 6'd1;
    wire flash = frames[3];       

     
    reg [2:0]  msg;
    reg [23:0] stands_rgb;
    always @(*) begin
        case (state)
            S_IDLE:  begin msg = 3'd1; stands_rgb = 24'h1A2A4A; end            
            S_READY: begin msg = 3'd2; stands_rgb = 24'h1A2A4A; end            
            S_SAVE:  begin msg = 3'd3; stands_rgb = flash ? 24'h0F7A2A : 24'h1A2A4A; end // SAVE!  green flash
            S_GOAL:  begin msg = 3'd4; stands_rgb = flash ? 24'hB01818 : 24'h1A2A4A; end // GOAL!  red flash
            S_OVER:  begin msg = 3'd5; stands_rgb = (saves >= 4'd3) ? 24'h8A6A00 : 24'h3A1A1A; end // gold if you wijn
            default: begin msg = 3'd0; stands_rgb = 24'h1A2A4A; end            
        endcase
    end

    wire text_on;
    text_overlay u_text (.x(x), .y(y), .msg(msg), .on(text_on));

    
    wire [23:0] rgb;
    renderer u_draw (
        .video_on(video_on), .x(x), .y(y),
        .keeper_x(keeper_x), .keeper_y(10'd180),
        .ball_x(ball_x), .ball_y(ball_y), .ball_show(1'b1),
        .text_on(text_on), .stands_rgb(stands_rgb),
        .rgb(rgb)
    );

    assign VGA_R       = rgb[23:16];
    assign VGA_G       = rgb[15:8];
    assign VGA_B       = rgb[7:0];
    assign VGA_CLK     = ~clk_25;  
    assign VGA_BLANK_N = 1'b1;     
    assign VGA_SYNC_N  = 1'b0;     

    // Keep the Save history on the LEDs
    reg [4:0] history = 5'd0;
    always @(posedge clk_25) begin
        if (reset || state == S_IDLE || (state == S_READY && round == 3'd0))
            history <= 5'd0;
        else if (state == S_SAVE)
            history[round] <= 1'b1;
    end

    assign LEDR = {SW[1], history[0], history[1], history[2], history[3], history[4],
                   3'b000, frames[5]};

   
    seven_seg u_h5 (.value(4'd11),           .seg(HEX5));  
    seven_seg u_h4 (.value({1'b0, round} + 4'd1), .seg(HEX4));
    seven_seg u_h3 (.value(saves),           .seg(HEX3));
    seven_seg u_h2 (.value(4'd10),           .seg(HEX2));  
    seven_seg u_h1 (.value(goals),           .seg(HEX1));
    seven_seg u_h0 (.value(best),            .seg(HEX0));
endmodule
