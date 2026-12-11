// tb_reaction.v -- how late can the keeper dive and still save a side shot?
// Uses ball, keeper and collision directly (no FSM) for each ball speed.
//   iverilog -o sim/reaction.vvp sim/tb_reaction.v src/*.v && vvp sim/reaction.vvp
`timescale 1ns/1ps
module tb_reaction;
    reg clk = 0, tick = 0, new_kick = 1, moving = 0, left = 0;
    reg [4:0] speed;
    wire [9:0] kx, bx, by;
    wire saved, in_net;
    keeper    k (.clk(clk), .reset(1'b0), .frame_tick(tick), .new_kick(new_kick),
                 .dive_allowed(moving), .left_pulse(left), .right_pulse(1'b0), .x(kx));
    ball      b (.clk(clk), .reset(1'b0), .frame_tick(tick), .new_kick(new_kick),
                 .moving(moving), .dir(2'd1), .speed(speed), .x(bx), .y(by));
    collision c (.ball_x(bx), .ball_y(by), .keeper_x(kx), .saved(saved), .in_net(in_net));

    always #5 clk = ~clk;

    task frame; begin @(negedge clk) tick = 1; @(negedge clk) tick = 0; end endtask

    // returns 1 if saved when diving after `delay` frames
    reg result; integer s, d, f, last_ok, flight;
    task kick(input integer delay);
        begin
            new_kick = 1; moving = 0; frame; frame; new_kick = 0; moving = 1;
            result = 0; f = 0;
            while (!result && !in_net) begin
                if (f == delay) begin @(negedge clk) left = 1; @(negedge clk) left = 0; end
                if (saved) result = 1; else begin frame; f = f + 1; end
            end
            moving = 0;
        end
    endtask

    initial begin
        $display("speed  frames to net  latest dive that still saves");
        for (s = 4; s <= 10; s = s + 2) begin
            speed = s; last_ok = -1;
            for (d = 0; d < 70; d = d + 1) begin kick(d); if (result) last_ok = d; end
            flight = (244 + s - 1) / s;
            $display("  %2d      %2d frames        %2d frames = %0d ms", s, flight, last_ok, (last_ok * 1000) / 60);
        end
        $finish;
    end
endmodule
