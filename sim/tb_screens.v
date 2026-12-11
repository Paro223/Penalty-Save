// tb_screens.v -- draws example screens (no clocks needed: the renderer is
// combinational) and saves them as PPM images for the wiki.
//   iverilog -o sim/screens.vvp sim/tb_screens.v src/*.v && vvp sim/screens.vvp
`timescale 1ns/1ps
module tb_screens;
    reg  [9:0] x, y, keeper_x, ball_x, ball_y;
    reg  [2:0] msg;
    reg  [23:0] stands;
    wire text_on;
    wire [23:0] rgb;
    text_overlay t (.x(x), .y(y), .msg(msg), .on(text_on));
    renderer r (.video_on(1'b1), .x(x), .y(y), .keeper_x(keeper_x), .keeper_y(10'd180),
                .ball_x(ball_x), .ball_y(ball_y), .ball_show(1'b1),
                .text_on(text_on), .stands_rgb(stands), .rgb(rgb));
    integer f, i, j;
    task shot(input [8*40-1:0] name, input [9:0] kx, bx, by, input [2:0] m, input [23:0] s);
        begin
            keeper_x = kx; ball_x = bx; ball_y = by; msg = m; stands = s;
            f = $fopen(name, "w");
            $fwrite(f, "P3\n640 480\n255\n");
            for (j = 0; j < 480; j = j + 1)
                for (i = 0; i < 640; i = i + 1) begin
                    x = i; y = j; #1;
                    $fwrite(f, "%0d %0d %0d\n", rgb[23:16], rgb[15:8], rgb[7:0]);
                end
            $fclose(f);
        end
    endtask
    initial begin
        shot("sim/screen_ready.ppm",  320, 314, 394, 2, 24'h1A2A4A);
        shot("sim/screen_flight.ppm", 259, 250, 270, 0, 24'h1A2A4A);
        shot("sim/screen_save.ppm",   195, 212, 190, 3, 24'h0F7A2A);
        shot("sim/screen_goal.ppm",   445, 188, 142, 4, 24'hB01818);
        shot("sim/screen_over.ppm",   320, 314, 394, 5, 24'h8A6A00);
        $finish;
    end
endmodule
