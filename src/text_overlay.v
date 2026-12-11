
module text_overlay (
    input  wire [9:0] x,
    input  wire [9:0] y,
    input  wire [2:0] msg,     
    output wire       on       
);
    localparam MSG_NONE = 3'd0, MSG_PRESS = 3'd1, MSG_READY = 3'd2,
               MSG_SAVE = 3'd3, MSG_GOAL  = 3'd4, MSG_OVER  = 3'd5;

    localparam TEXT_TOP = 10'd24;   

   
    localparam C_SP=5'd0, C_A=5'd1, C_D=5'd2, C_E=5'd3, C_G=5'd4, C_K=5'd5,
               C_L=5'd6, C_M=5'd7, C_O=5'd8, C_P=5'd9, C_R=5'd10, C_S=5'd11,
               C_V=5'd12, C_Y=5'd13, C_1=5'd14, C_EX=5'd15;

   
    function [3:0] msg_len(input [2:0] m);
        case (m)
            MSG_PRESS: msg_len = 4'd10;   // "PRESS KEY1"
            MSG_READY: msg_len = 4'd5;    // "READY"
            MSG_SAVE:  msg_len = 4'd5;    // "SAVE!"
            MSG_GOAL:  msg_len = 4'd5;    // "GOAL!"
            MSG_OVER:  msg_len = 4'd9;    // "GAME OVER"
            default:   msg_len = 4'd0;
        endcase
    endfunction

    
    function [4:0] char_at(input [2:0] m, input [3:0] i);
        case (m)
            MSG_PRESS: case (i)
                0: char_at=C_P; 1: char_at=C_R; 2: char_at=C_E; 3: char_at=C_S; 4: char_at=C_S;
                5: char_at=C_SP; 6: char_at=C_K; 7: char_at=C_E; 8: char_at=C_Y; 9: char_at=C_1;
                default: char_at=C_SP; endcase
            MSG_READY: case (i)
                0: char_at=C_R; 1: char_at=C_E; 2: char_at=C_A; 3: char_at=C_D; 4: char_at=C_Y;
                default: char_at=C_SP; endcase
            MSG_SAVE: case (i)
                0: char_at=C_S; 1: char_at=C_A; 2: char_at=C_V; 3: char_at=C_E; 4: char_at=C_EX;
                default: char_at=C_SP; endcase
            MSG_GOAL: case (i)
                0: char_at=C_G; 1: char_at=C_O; 2: char_at=C_A; 3: char_at=C_L; 4: char_at=C_EX;
                default: char_at=C_SP; endcase
            MSG_OVER: case (i)
                0: char_at=C_G; 1: char_at=C_A; 2: char_at=C_M; 3: char_at=C_E; 4: char_at=C_SP;
                5: char_at=C_O; 6: char_at=C_V; 7: char_at=C_E; 8: char_at=C_R;
                default: char_at=C_SP; endcase
            default: char_at = C_SP;
        endcase
    endfunction

    
    function [4:0] glyph(input [4:0] c, input [2:0] r);
        case (c)
            C_A: case (r) 0:glyph=5'b01110; 1,2:glyph=5'b10001; 3:glyph=5'b11111; default:glyph=5'b10001; endcase
            C_D: case (r) 0,6:glyph=5'b11110; default:glyph=5'b10001; endcase
            C_E: case (r) 0,6:glyph=5'b11111; 3:glyph=5'b11110; default:glyph=5'b10000; endcase
            C_G: case (r) 0:glyph=5'b01110; 1:glyph=5'b10001; 2:glyph=5'b10000; 3:glyph=5'b10111;
                          4,5:glyph=5'b10001; default:glyph=5'b01111; endcase
            C_K: case (r) 0,6:glyph=5'b10001; 1,5:glyph=5'b10010; 2,4:glyph=5'b10100; default:glyph=5'b11000; endcase
            C_L: case (r) 6:glyph=5'b11111; default:glyph=5'b10000; endcase
            C_M: case (r) 1:glyph=5'b11011; 2,3:glyph=5'b10101; default:glyph=5'b10001; endcase
            C_O: case (r) 0,6:glyph=5'b01110; default:glyph=5'b10001; endcase
            C_P: case (r) 0,3:glyph=5'b11110; 1,2:glyph=5'b10001; default:glyph=5'b10000; endcase
            C_R: case (r) 0,3:glyph=5'b11110; 1,2,6:glyph=5'b10001; 4:glyph=5'b10100; default:glyph=5'b10010; endcase
            C_S: case (r) 0:glyph=5'b01111; 1,2:glyph=5'b10000; 3:glyph=5'b01110; 4,5:glyph=5'b00001; default:glyph=5'b11110; endcase
            C_V: case (r) 5:glyph=5'b01010; 6:glyph=5'b00100; default:glyph=5'b10001; endcase
            C_Y: case (r) 0,1:glyph=5'b10001; 2:glyph=5'b01010; default:glyph=5'b00100; endcase
            C_1: case (r) 1:glyph=5'b01100; 6:glyph=5'b01110; default:glyph=5'b00100; endcase
            C_EX: case (r) 5:glyph=5'b00000; default:glyph=5'b00100; endcase
            default: glyph = 5'b00000;
        endcase
    endfunction

    
    
    wire [3:0] len   = msg_len(msg);
    wire [9:0] left  = 10'd326 - {len, 4'b0000};
    wire [9:0] dx    = x - left;            
    wire [9:0] dy    = y - TEXT_TOP;

    wire [3:0] index = dx[8:5];          
    wire [2:0] col   = dx[4:2];            
    wire [2:0] row   = dy[4:2];             

    wire in_text = (msg != MSG_NONE) && (x >= left) && (index < len) &&
                  (y >= TEXT_TOP) && (dy < 10'd28) && (col < 3'd5);

    wire [4:0] bits = glyph(char_at(msg, index), row);
    assign on = in_text && bits[3'd4 - col];
endmodule
