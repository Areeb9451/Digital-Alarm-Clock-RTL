`timescale 1ms/1us

module key_event_generator (
    
    input wire clk,
    input wire reset,
    input wire [3:0] key_clean,

    output reg [3:0] key_event,
    output reg key_valid
);

    reg [3:0] key_previous;

    always @(posedge clk or posedge reset) begin
      
      if (reset) begin
          
          key_previous <= 4'd10;
          key_event    <= 4'd10;
          key_valid    <= 1'b0;

    end

    else begin
      
      key_valid <= 1'b0;
      key_event <= 4'd10;

      if ((key_clean != 4'd10) &&
          (key_previous == 4'd10)) begin

              key_event <= key_clean;
              key_valid <= 1'b1;
    end

          key_previous <= key_clean;
    
       end
   
    end
    
endmodule