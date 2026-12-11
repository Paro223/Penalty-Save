// GK position. The keeper stands in the centre of the goal until the player dives with a button. A dive is only allowed while the ball is, in the air, and only once per kick.

module keeper #(
    parameter KEEPER_SPEED = 8,
    parameter X_CENTER = 320, X_LEFT = 195, X_RIGHT = 445
)(
    input  wire       clk,
    input  wire       reset,
    input  wire       frame_tick,    
    input  wire       new_kick,      
    input  wire       dive_allowed,  
    input  wire       left_pulse,    
    input  wire       right_pulse,
    output reg  [9:0] x              
);
    reg [9:0] target;
    reg       committed;

    initial begin
        x = X_CENTER; target = X_CENTER; committed = 1'b0;
    end

    always @(posedge clk) begin
        if (reset || new_kick) begin
            x         <= X_CENTER;
            target    <= X_CENTER;
            committed <= 1'b0;
        end else begin
            
            if (dive_allowed && !committed) begin
                if (left_pulse)       begin target <= X_LEFT;  committed <= 1'b1; end
                else if (right_pulse) begin target <= X_RIGHT; committed <= 1'b1; end
            end
            
            if (frame_tick) begin
                if (x + KEEPER_SPEED <= target)      x <= x + KEEPER_SPEED;
                else if (x >= target + KEEPER_SPEED) x <= x - KEEPER_SPEED;
                else                                 x <= target;   
            end
        end
    end
endmodule
