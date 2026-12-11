// tb_vga.v -- simulation testbench for the VGA output (run with Icarus Verilog)
//   iverilog -o sim/vga.vvp sim/tb_vga.v src/*.v && vvp sim/vga.vvp
// Checks the VGA timing numbers and writes one frame to sim/frame.ppm so
// you can see the picture without a board.
`timescale 1ns/1ps
module tb_vga;
    reg        CLOCK_50 = 0;
    reg  [9:0] SW  = 10'd1;      // start in reset
    reg  [3:0] KEY = 4'hF;
    wire [9:0] LEDR;
    wire [6:0] HEX0, HEX1, HEX2, HEX3, HEX4, HEX5;
    wire [7:0] VGA_R, VGA_G, VGA_B;
    wire VGA_HS, VGA_VS, VGA_CLK, VGA_BLANK_N, VGA_SYNC_N;

    penalty_top dut (.*);

    always #10 CLOCK_50 = ~CLOCK_50;   // 50 MHz

    integer f, errors = 0;
    integer hs_low = 0, hs_period = 0, lines_per_frame = 0;
    integer t_hs_fall = 0, t_prev_hs_fall = 0, pix = 0;
    reg prev_hs = 1, prev_vs = 1;

    initial begin
        #200 SW[0] = 0;               // release reset
        // ---- dump frame 0 as a PPM image ----
        f = $fopen("sim/frame.ppm", "w");
        $fwrite(f, "P3\n640 480\n255\n");
        wait (dut.x == 0 && dut.y == 0);
        while (pix < 640*480) begin
            @(posedge dut.clk_25); #1;
            if (dut.video_on) begin
                $fwrite(f, "%0d %0d %0d\n", VGA_R, VGA_G, VGA_B);
                pix = pix + 1;
            end
        end
        $fclose(f);
        $display("wrote sim/frame.ppm (%0d pixels)", pix);
    end

    // ---- timing checks, measured in pixel clocks ----
    integer clk_count = 0, hs_fall_at = 0, vs_fall_at = 0, hs_count = 0, frames = 0;
    always @(posedge dut.clk_25) begin
        clk_count = clk_count + 1;
        if (prev_hs && !VGA_HS) begin
            if (hs_fall_at != 0 && (clk_count - hs_fall_at) != 800) begin
                $display("ERROR: line length %0d, expected 800", clk_count - hs_fall_at); errors = errors + 1;
            end
            hs_fall_at = clk_count; hs_count = hs_count + 1;
        end
        if (!prev_hs && VGA_HS && hs_fall_at != 0 && (clk_count - hs_fall_at) != 96) begin
            $display("ERROR: hsync width %0d, expected 96", clk_count - hs_fall_at); errors = errors + 1;
        end
        if (prev_vs && !VGA_VS) begin
            if (vs_fall_at != 0 && (clk_count - vs_fall_at) != 800*525) begin
                $display("ERROR: frame length %0d, expected %0d", clk_count - vs_fall_at, 800*525); errors = errors + 1;
            end
            vs_fall_at = clk_count; frames = frames + 1;
            if (frames == 3) begin
                $display("frames=%0d lines=%0d LEDR=%b errors=%0d", frames, hs_count, LEDR, errors);
                if (errors == 0) $display("PASS: VGA timing is 640x480@60"); else $display("FAIL");
                $finish;
            end
        end
        prev_hs = VGA_HS; prev_vs = VGA_VS;
    end
endmodule
