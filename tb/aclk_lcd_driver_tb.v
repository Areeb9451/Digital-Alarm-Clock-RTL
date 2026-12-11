`timescale 1ms/1us

module aclk_lcd_driver_tb;
 
reg [3:0] alarm_time;
reg [3:0] current_time;
reg [3:0] key; 

reg show_a;
reg show_new_time;

wire [7:0] display_time;

aclk_lcd_driver DUT (
     
     .alarm_time(alarm_time),
     .current_time(current_time),
     .key(key),

     .show_a(show_a),
     .show_new_time(show_new_time),

     .display_time(display_time)

);
initial begin
    $dumpfile("aclk_lcd_driver.vcd");
    $dumpvars(0, aclk_lcd_driver_tb);

// Inital values
   alarm_time = 4'b0000;
   current_time = 4'b0000;
   key         = 4'b0000;    
   show_a  = 1'b0;
   show_new_time = 1'b0;

   #10;

    // TEST 1: Display Current Time

    current_time = 4'b0101;

    #10;

    $display("TEST 1: Current Time");
    $display("display_time = %h", display_time);

    //  TEST 2: Display Alarm Time

    alarm_time = 4'b1001;
    show_a = 1'b1;

    #10;
    
    $display("TEST 2: Alarm Time");
    $display("display_time = %h", display_time);

   // TEST 3: Display New Key Time
   
   show_a = 1'b0;
   show_new_time = 1'b1;
   key = 4'b0011;
   
    #10;

    $display("TEST 3: New Key Time");
    $display("display_time = %h", display_time);


    // TEST 4: Test all BCD Values

    show_new_time = 1'b0;


    current_time = 4'b0000;
    #10;
    $display("BCD 0 -> LCD %h", display_time);

    current_time = 4'b0001;
    #10;
    $display("BCD 1 -> LCD %h", display_time);

    current_time = 4'b0010;
    #10;
    $display("BCD 2 -> LCD %h", display_time);

    current_time = 4'b0011;
    #10;
    $display("BCD 3 -> LCD %h", display_time);

    current_time = 4'b0100;
    #10;
    $display("BCD 4 -> LCD %h", display_time);

    current_time = 4'b0101;
    #10;
    $display("BCD 5 -> LCD %h", display_time);

    current_time = 4'b0110;
    #10;
    $display("BCD 6 -> LCD %h", display_time);

    current_time = 4'b0111;
    #10;
    $display("BCD 7 -> LCD %h", display_time);

    current_time = 4'b1000;
    #10;
    $display("BCD 8 -> LCD %h", display_time);

    current_time = 4'b1001;
    #10;
    $display("BCD 9 -> LCD %h", display_time);

    
    #10;

    $finish;
end

endmodule