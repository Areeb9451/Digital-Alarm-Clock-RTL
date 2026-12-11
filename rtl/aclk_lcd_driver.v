
`timescale 1ms/1us

module aclk_lcd_driver (

    input wire [3:0] alarm_time,
    input wire [3:0] current_time,
    input wire [3:0] key,
    input wire show_a,
    input wire show_new_time,
    output reg [7:0] display_time
    
);

reg [3:0] selected_time;

always @(*) begin
    if (show_a == 1'b1 && show_new_time == 1'b0) 
        selected_time = alarm_time;

    else if (show_a == 1'b0 && show_new_time == 1'b0)
         selected_time = current_time;

    else if (show_a == 1'b0 && show_new_time == 1'b1)
         selected_time = key;
    
    else 
       selected_time = 4'b0000;

    // Convert BCD value to LCD/ASCII value

    case (selected_time) 

         4'b0000: display_time = 8'h30;
         4'b0001: display_time = 8'h31;
         4'b0010: display_time = 8'h32;
         4'b0011: display_time = 8'h33;
         4'b0100: display_time = 8'h34;
         4'b0101: display_time = 8'h35;
         4'b0110: display_time = 8'h36;
         4'b0111: display_time = 8'h37;
         4'b1000: display_time = 8'h38;
         4'b1001: display_time = 8'h39;

         default: display_time = 8'h30;

    endcase

end

endmodule