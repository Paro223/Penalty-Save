
module game_core (
    input  wire       clk,
    input  wire       reset,
    input  wire       frame_tick,
    input  wire       start_pulse,
    input  wire       left_pulse,
    input  wire       right_pulse,
    input  wire       two_player,
    input  wire [1:0] manual_dir,
    output wire [2:0] state,
    output wire [2:0] round,
    output wire [3:0] saves, goals, best,
    output wire [1:0] shot_dir,
    output wire [9:0] keeper_x,
    output wire [9:0] ball_x, ball_y
);
    localparam S_READY = 3'd1, S_FLIGHT = 3'd2;

    
    wire [15:0] rnd;
    lfsr u_lfsr (.clk(clk), .reset(reset), .value(rnd));

   
    wire [1:0] random_dir = (rnd[7:0] < 8'd85)  ? 2'd1 :   
                            (rnd[7:0] < 8'd170) ? 2'd0 :  
                                                  2'd2;   

    
    wire saved, in_net;
    collision u_hit (.ball_x(ball_x), .ball_y(ball_y), .keeper_x(keeper_x),
                     .saved(saved), .in_net(in_net));

    
    wire [4:0] speed;
    game_fsm u_fsm (
        .clk(clk), .reset(reset), .frame_tick(frame_tick),
        .start_pulse(start_pulse), .saved(saved), .in_net(in_net),
        .random_dir(random_dir), .two_player(two_player), .manual_dir(manual_dir),
        .state(state), .shot_dir(shot_dir), .round(round),
        .saves(saves), .goals(goals), .best(best), .speed(speed)
    );

    
    
    wire new_kick = (state == S_READY) || (state == 3'd0) || (state == 3'd5);
    wire flying   = (state == S_FLIGHT);

    keeper u_keeper (
        .clk(clk), .reset(reset), .frame_tick(frame_tick),
        .new_kick(new_kick), .dive_allowed(flying),
        .left_pulse(left_pulse), .right_pulse(right_pulse),
        .x(keeper_x)
    );

    ball u_ball (
        .clk(clk), .reset(reset), .frame_tick(frame_tick),
        .new_kick(new_kick), .moving(flying),
        .dir(shot_dir), .speed(speed),
        .x(ball_x), .y(ball_y)
    );
endmodule
