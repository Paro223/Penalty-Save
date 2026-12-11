// tb_game.v -- plays whole games against game_core in simulation.
//   iverilog -o sim/game.vvp sim/tb_game.v src/*.v && vvp sim/game.vvp
// A fake frame tick every 4 clocks replaces the real 60 Hz video so a
// whole 5-kick game simulates in a fraction of a second.
`timescale 1ns/1ps
module tb_game;
    reg clk = 0, reset = 1, tick = 0;
    reg start = 0, left = 0, right = 0, two_player = 0;
    reg [1:0] manual_dir = 2'b00;
    wire [2:0] state, round;
    wire [3:0] saves, goals, best;
    wire [1:0] shot_dir;
    wire [9:0] keeper_x, ball_x, ball_y;

    game_core dut (.clk(clk), .reset(reset), .frame_tick(tick),
        .start_pulse(start), .left_pulse(left), .right_pulse(right),
        .two_player(two_player), .manual_dir(manual_dir),
        .state(state), .round(round), .saves(saves), .goals(goals), .best(best),
        .shot_dir(shot_dir), .keeper_x(keeper_x), .ball_x(ball_x), .ball_y(ball_y));

    always #5 clk = ~clk;
    integer c = 0;
    always @(posedge clk) begin c = c + 1; tick <= (c % 4 == 0); end

    localparam S_IDLE=0, S_READY=1, S_FLIGHT=2, S_SAVE=3, S_GOAL=4, S_OVER=5;
    integer errors = 0, k, delay_frames;
    integer left_count = 0, centre_count = 0, right_count = 0;

    task press(input integer which);   // 0 start, 1 left, 2 right
        begin
            @(negedge clk);
            if (which == 0) start = 1; else if (which == 1) left = 1; else right = 1;
            @(negedge clk);
            start = 0; left = 0; right = 0;
        end
    endtask

    task wait_frames(input integer n);
        integer i;
        begin for (i = 0; i < n; i = i + 1) @(posedge tick); end
    endtask

    // Play one kick. strategy: 0 = dive the correct way, 1 = dive the wrong
    // way, 2 = never dive. Returns via expect_save what should happen.
    task kick(input integer strategy, input integer react_frames);
        reg expect_save;
        begin
            wait (state == S_FLIGHT);
            wait_frames(react_frames);
            case (strategy)
                0: begin
                    if (shot_dir == 1) press(1); else if (shot_dir == 2) press(2);
                    expect_save = 1;
                   end
                1: begin
                    if (shot_dir == 1) press(2); else press(1);
                    expect_save = 0;
                   end
                default: expect_save = (shot_dir == 0);
            endcase
            wait (state == S_SAVE || state == S_GOAL);
            $display("  round %0d  shot=%s  speed=%0d  strategy=%0d  -> %s  (ball %0d,%0d keeper %0d)",
                     round + 1, shot_dir == 1 ? "LEFT " : shot_dir == 2 ? "RIGHT" : "CENTRE",
                     dut.u_fsm.speed, strategy, state == S_SAVE ? "SAVE" : "GOAL",
                     ball_x, ball_y, keeper_x);
            if ((state == S_SAVE) != expect_save) begin
                $display("  ERROR: expected %s", expect_save ? "SAVE" : "GOAL");
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        repeat (5) @(posedge clk); reset = 0;
        if (state != S_IDLE) begin $display("ERROR: not IDLE after reset"); errors = errors + 1; end

        $display("Game 1: perfect keeper, reacting after 3 frames (50 ms)");
        press(0);
        for (k = 0; k < 5; k = k + 1) kick(0, 3);
        wait (state == S_OVER);
        $display("  final: saves=%0d goals=%0d best=%0d", saves, goals, best);
        if (saves != 5 || goals != 0 || best != 5) begin $display("  ERROR: score"); errors = errors + 1; end

        $display("Game 2: wrong way every time");
        press(0);
        for (k = 0; k < 5; k = k + 1) kick(1, 3);
        wait (state == S_OVER);
        $display("  final: saves=%0d goals=%0d best=%0d", saves, goals, best);
        if (saves != 0 || goals != 5 || best != 5) begin $display("  ERROR: score/best"); errors = errors + 1; end

        $display("Game 3: keeper never moves (only centre shots are saved)");
        press(0);
        for (k = 0; k < 5; k = k + 1) kick(2, 0);
        wait (state == S_OVER);
        $display("  final: saves=%0d goals=%0d", saves, goals);
        if (saves + goals != 5) begin $display("  ERROR: kicks != 5"); errors = errors + 1; end

        $display("Game 4: two-player mode, friend aims RIGHT with SW8");
        two_player = 1; manual_dir = 2'b01;
        press(0);
        wait (state == S_FLIGHT);
        if (shot_dir != 2) begin $display("  ERROR: shot_dir=%0d, expected right", shot_dir); errors = errors + 1; end
        else $display("  shot went RIGHT as chosen");
        two_player = 0;

        $display("Game 5: double-press check (second dive press is ignored)");
        reset = 1; @(posedge clk); reset = 0;
        press(0);
        wait (state == S_FLIGHT);
        press(1); press(2);
        wait_frames(30);
        if (keeper_x != 195) begin $display("  ERROR: keeper_x=%0d, expected 195", keeper_x); errors = errors + 1; end
        else $display("  keeper stayed committed to the left");

        $display("LFSR direction spread over 3000 samples:");
        for (k = 0; k < 3000; k = k + 1) begin
            repeat (7) @(posedge clk);
            case (dut.random_dir) 1: left_count = left_count + 1;
                                  0: centre_count = centre_count + 1;
                                  default: right_count = right_count + 1; endcase
        end
        $display("  left=%0d centre=%0d right=%0d", left_count, centre_count, right_count);

        if (errors == 0) $display("PASS: all game tests passed");
        else             $display("FAIL: %0d errors", errors);
        $finish;
    end

    initial begin #50_000_000 $display("FAIL: timeout"); $finish; end
endmodule
