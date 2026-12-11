`timescale 1ms/1us

module aclk_lcd_display_tb;

    // Inputs to DUT

    reg [3:0] current_time_ms_hr;
    reg [3:0] current_time_ls_hr;
    reg [3:0] current_time_ms_min;
    reg [3:0] current_time_ls_min;

    reg [3:0] alarm_time_ms_hr;
    reg [3:0] alarm_time_ls_hr;
    reg [3:0] alarm_time_ms_min;
    reg [3:0] alarm_time_ls_min;

    reg [3:0] key_ms_hr;
    reg [3:0] key_ls_hr;
    reg [3:0] key_ms_min;
    reg [3:0] key_ls_min;

    reg show_a;
    reg show_new_time;
    reg alarm_enabled;


  // Output of DUT

    wire [7:0] display_ms_hr;
    wire [7:0] display_ls_hr;
    wire [7:0] display_ms_min;
    wire [7:0] display_ls_min;

    wire sound_alarm;



    aclk_lcd_display dut (

        .current_time_ms_hr(current_time_ms_hr),
        .current_time_ls_hr(current_time_ls_hr),
        .current_time_ms_min(current_time_ms_min),
        .current_time_ls_min(current_time_ls_min),

        .alarm_time_ms_hr(alarm_time_ms_hr),
        .alarm_time_ls_hr(alarm_time_ls_hr),
        .alarm_time_ms_min(alarm_time_ms_min),
        .alarm_time_ls_min(alarm_time_ls_min),
        .alarm_enabled(alarm_enabled),

        .key_ms_hr(key_ms_hr),
        .key_ls_hr(key_ls_hr),
        .key_ms_min(key_ms_min),
        .key_ls_min(key_ls_min),

        .show_a(show_a),
        .show_new_time(show_new_time),

        .display_ms_hr(display_ms_hr),
        .display_ls_hr(display_ls_hr),
        .display_ms_min(display_ms_min),
        .display_ls_min(display_ls_min),

        .sound_alarm(sound_alarm)
    );

    // Test Cases

    initial begin

        // Initialize all inputs
        current_time_ms_hr  = 4'd0;
        current_time_ls_hr  = 4'd0;
        current_time_ms_min = 4'd0;
        current_time_ls_min = 4'd0;

        alarm_time_ms_hr    = 4'd0;
        alarm_time_ls_hr    = 4'd0;
        alarm_time_ms_min   = 4'd0;
        alarm_time_ls_min   = 4'd0;

        key_ms_hr           = 4'd0;
        key_ls_hr           = 4'd0;
        key_ms_min          = 4'd0;
        key_ls_min          = 4'd0;

        show_a              = 1'b0;
        show_new_time       = 1'b0;
        alarm_enabled       = 1'b0;

        #10;


        // TEST 1 : Display current time = 12:34


        current_time_ms_hr  = 4'd1;
        current_time_ls_hr  = 4'd2;
        current_time_ms_min = 4'd3;
        current_time_ls_min = 4'd4;

        #10;


        // TEST 2 : Display alarm time = 08:45


        show_a = 1'b1;

        alarm_time_ms_hr  = 4'd0;
        alarm_time_ls_hr  = 4'd8;
        alarm_time_ms_min = 4'd4;
        alarm_time_ls_min = 4'd5;

        #10;


        // TEST 3 : Display key-entry time = 16:27


        show_a        = 1'b0;
        show_new_time = 1'b1;

        key_ms_hr  = 4'd1;
        key_ls_hr  = 4'd6;
        key_ms_min = 4'd2;
        key_ls_min = 4'd7;

        #10;


        // TEST 4 : Alarm does NOT match current time 

        show_new_time = 1'b0;

        #10;

        // TEST 5 : Make alarm equal to current time ----> alarm_sound = 1
    
        alarm_enabled = 1'b1;

        alarm_time_ms_hr  = 4'd1;
        alarm_time_ls_hr  = 4'd2;
        alarm_time_ms_min = 4'd3;
        alarm_time_ls_min = 4'd4;

        #10;

        // TEST 6
        // Change only one digit

        alarm_time_ls_min = 4'd5;

        #10;


        $finish;

    end


    initial begin

        $dumpfile("aclk_lcd_display.vcd");
        $dumpvars(0, aclk_lcd_display_tb);

    end

endmodule
