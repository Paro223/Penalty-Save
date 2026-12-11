// this is the fsm that runs the game



module game_fsm (
    input  wire       clk,
    input  wire       reset,
    input  wire       frame_tick,
    input  wire       start_pulse, 
    input  wire       saved,         
    input  wire       in_net,        
    input  wire [1:0] random_dir,    
    input  wire       two_player,    
    input  wire [1:0] manual_dir,    
    output reg  [2:0] state,
    output reg  [1:0] shot_dir,      
    output reg  [2:0] round,         
    output reg  [3:0] saves,
    output reg  [3:0] goals,
    output reg  [3:0] best,         
    output reg  [4:0] speed         
);
    
    localparam S_IDLE   = 3'd0,
               S_READY  = 3'd1,
               S_FLIGHT = 3'd2,
               S_SAVE   = 3'd3,
               S_GOAL   = 3'd4,
               S_OVER   = 3'd5;

    localparam READY_FRAMES  = 7'd60;   
    localparam RESULT_FRAMES = 7'd90; 
    localparam LAST_ROUND    = 3'd4;    

    reg [6:0] timer;                    

  
    
    function [4:0] speed_for_round(input [2:0] r);
        case (r)
            3'd0:    speed_for_round = 5'd4;
            3'd1:    speed_for_round = 5'd6;
            3'd2:    speed_for_round = 5'd6;
            3'd3:    speed_for_round = 5'd8;
            default: speed_for_round = 5'd10;
        endcase
    endfunction

    // In the 2 player mode the switches choose; otherwise the LFSR does randomyl
    wire [1:0] chosen_dir = !two_player   ? random_dir :
                            (manual_dir == 2'b10) ? 2'd1 :  
                            (manual_dir == 2'b01) ? 2'd2 :     
                                                    2'd0;      

    initial begin
        state = S_IDLE; timer = 0; shot_dir = 0; round = 0;
        saves = 0; goals = 0; best = 0; speed = 5'd4;
    end

    always @(posedge clk) begin
        if (reset) begin
            state <= S_IDLE;  timer <= 0;  round <= 0;
            saves <= 0;  goals <= 0;  best <= 0;  speed <= 5'd4;  shot_dir <= 0;
        end else begin
            case (state)
                S_IDLE, S_OVER: begin
                    if (start_pulse) begin           
                        round <= 0;  saves <= 0;  goals <= 0;
                        speed <= speed_for_round(3'd0);
                        timer <= 0;
                        state <= S_READY;
                    end
                end

                S_READY: if (frame_tick) begin       
                    if (timer == READY_FRAMES - 1) begin
                        timer    <= 0;
                        shot_dir <= chosen_dir;     
                        state    <= S_FLIGHT;
                    end else
                        timer <= timer + 1'b1;
                end

                S_FLIGHT: if (frame_tick) begin     
                    if (saved) begin
                        saves <= saves + 1'b1;
                        state <= S_SAVE;
                    end else if (in_net) begin
                        goals <= goals + 1'b1;
                        state <= S_GOAL;
                    end
                end

                S_SAVE, S_GOAL: if (frame_tick) begin  
                    if (timer == RESULT_FRAMES - 1) begin
                        timer <= 0;
                        if (round == LAST_ROUND) begin
                            if (saves > best) best <= saves;
                            state <= S_OVER;
                        end else begin
                            round <= round + 1'b1;
                            speed <= speed_for_round(round + 1'b1);
                            state <= S_READY;
                        end
                    end else
                        timer <= timer + 1'b1;
                end

                default: state <= S_IDLE;
            endcase
        end
    end
endmodule
