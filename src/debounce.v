
module debounce #(
    parameter CNT_BITS = 18          //make this a bit smaller than before
)(
    input  wire clk,
    input  wire btn_n,              
    output reg  pressed              
);
    reg sync0 = 1'b0, sync1 = 1'b0;  
    reg stable = 1'b0;               
    reg [CNT_BITS-1:0] count = {CNT_BITS{1'b0}};

    initial pressed = 1'b0;

    always @(posedge clk) begin
        sync0 <= ~btn_n;             
        sync1 <= sync0;
        pressed <= 1'b0;

        if (sync1 == stable)
            count <= {CNT_BITS{1'b0}};          
        else begin
            count <= count + 1'b1;               
            if (&count) begin                   
                stable <= sync1;
                if (sync1) pressed <= 1'b1;   
            end
        end
    end
endmodule
