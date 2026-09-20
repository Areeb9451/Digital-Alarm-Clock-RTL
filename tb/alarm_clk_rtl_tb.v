`timescale 1ms/1us

module alarm_clk_rtl_tb;

    // ============================================================
    // Testbench Signals
    // ============================================================

    reg clk;
    reg reset;

    reg [3:0] key;
    reg alarm_button;
    reg time_button;

    wire [7:0] display_ms_hr;
    wire [7:0] display_ls_hr;
    wire [7:0] display_ms_min;
    wire [7:0] display_ls_min;

    wire sound_alarm;


    // ============================================================
    // FSM State Values
    // These must match aclk_controller.v
    // ============================================================

    localparam SHOW_TIME         = 3'b000;
    localparam SHOW_ALARM        = 3'b001;
    localparam KEY_STORED        = 3'b010;
    localparam KEY_WAITED        = 3'b011;
    localparam KEY_ENTRY         = 3'b100;
    localparam SET_ALARM_TIME    = 3'b101;
    localparam SET_CURRENT_TIME  = 3'b110;


    // ============================================================
    // DUT - Device Under Test
    // ============================================================

    alarm_clk_rtl dut (

        .clk(clk),
        .reset(reset),

        .key(key),
        .alarm_button(alarm_button),
        .time_button(time_button),

        .display_ms_hr(display_ms_hr),
        .display_ls_hr(display_ls_hr),
        .display_ms_min(display_ms_min),
        .display_ls_min(display_ls_min),

        .sound_alarm(sound_alarm)

    );


    // ============================================================
    // 256 Hz Clock
    //
    // Clock period = 1 / 256 sec
    //               = 3.90625 ms
    //
    // Half period = 1.953125 ms
    // ============================================================

    initial
        clk = 1'b0;

    always #1.953125 clk = ~clk;


    // ============================================================
    // VCD Waveform Dump
    // ============================================================

    initial
    begin
        $dumpfile("alarm_clk_rtl.vcd");
        $dumpvars(0, alarm_clk_rtl_tb);
    end


    // ============================================================
    // Task: Show LCD Outputs
    // ============================================================

    task show_outputs;
    begin

        $display(
            "TIME=%0.3f ms | LCD=%h %h %h %h | sound_alarm=%b",
            $realtime,
            display_ms_hr,
            display_ls_hr,
            display_ms_min,
            display_ls_min,
            sound_alarm
        );

    end
    endtask


    // ============================================================
    // Task: Show Current Key Buffer
    // ============================================================

    task show_key_buffer;
    begin

        $display(
            "KEY BUFFER = %d%d:%d%d",
            dut.key_register.key_buffer_ms_hr,
            dut.key_register.key_buffer_ls_hr,
            dut.key_register.key_buffer_ms_min,
            dut.key_register.key_buffer_ls_min
        );

    end
    endtask


    // ============================================================
    // Task: Enter One Key
    //
    // IMPORTANT:
    //
    // This task is written for your CURRENT controller RTL.
    //
    // First key:
    //
    // SHOW_TIME
    //      |
    //      | key pressed
    //      v
    // KEY_STORED
    //      |
    //      | shift = 1 in your current RTL
    //      v
    // key register shifts
    //      |
    //      | release key
    //      v
    // KEY_WAITED
    //
    //
    // Second key:
    //
    // KEY_WAITED
    //      |
    //      | key pressed
    //      v
    // KEY_ENTRY
    //      |
    //      | shift = 1
    //      v
    // key register shifts
    //
    //
    // Third/Fourth key:
    //
    // Already in KEY_ENTRY
    //      |
    //      | valid key
    //      v
    // key register shifts
    // ============================================================

    task press_key;
        input [3:0] key_value;

    begin

        // ========================================================
        // FIRST KEY
        // ========================================================

        if (dut.controller.state == SHOW_TIME)
        begin

            // Press key
            key = key_value;

            // SHOW_TIME -> KEY_STORED
            @(posedge clk);
            #0.1;

            // Keep key pressed.
            // KEY_STORED has shift = 1.
            // This clock performs the actual shift.
            @(posedge clk);
            #0.1;

            // Release key
            key = 4'd10;

            // KEY_STORED -> KEY_WAITED
            @(posedge clk);
            #0.1;

        end


        // ========================================================
        // SECOND KEY
        // ========================================================

        else if (dut.controller.state == KEY_WAITED)
        begin

            // Press key
            key = key_value;

            // KEY_WAITED -> KEY_ENTRY
            @(posedge clk);
            #0.1;

            // KEY_ENTRY -> shift occurs
            @(posedge clk);
            #0.1;

            // Release key
            key = 4'd10;

            // Allow controller to observe release
            @(posedge clk);
            #0.1;

        end


        // ========================================================
        // THIRD / FOURTH KEY
        // ========================================================

        else if (dut.controller.state == KEY_ENTRY)
        begin

            // Press key
            key = key_value;

            // KEY_ENTRY performs shift
            @(posedge clk);
            #0.1;

            // Release key
            key = 4'd10;

            // Allow controller to observe release
            @(posedge clk);
            #0.1;

        end


        // ========================================================
        // Unexpected State
        // ========================================================

        else
        begin

            $display(
                "ERROR: press_key called in unexpected FSM state = %b",
                dut.controller.state
            );

            $finish;

        end

    end
    endtask


    // ============================================================
    // Task: Press Alarm Button to SET Alarm
    //
    // KEY_ENTRY -> SET_ALARM_TIME
    // SET_ALARM_TIME -> SHOW_TIME
    //
    // Alarm Register loads during SET_ALARM_TIME
    // ============================================================

    task press_alarm_button;
    begin

        // Press alarm button
        alarm_button = 1'b1;

        // KEY_ENTRY -> SET_ALARM_TIME
        @(posedge clk);
        #0.1;

        // SET_ALARM_TIME loads alarm register
        @(posedge clk);
        #0.1;

        // Release button
        alarm_button = 1'b0;

        #0.1;

    end
    endtask


    // ============================================================
    // Task: Press Time Button to SET Current Time
    //
    // KEY_ENTRY -> SET_CURRENT_TIME
    // SET_CURRENT_TIME -> SHOW_TIME
    //
    // Counter loads during SET_CURRENT_TIME
    // ============================================================

    task press_time_button;
    begin

        // Press time button
        time_button = 1'b1;

        // KEY_ENTRY -> SET_CURRENT_TIME
        @(posedge clk);
        #0.1;

        // SET_CURRENT_TIME loads counter
        @(posedge clk);
        #0.1;

        // Release button
        time_button = 1'b0;

        #0.1;

    end
    endtask


    // ============================================================
    // Task: Display Alarm
    //
    // SHOW_TIME -> SHOW_ALARM
    // ============================================================

    task display_alarm;
    begin

    // Press alarm button
    alarm_button = 1'b1;

    // SHOW_TIME -> SHOW_ALARM
    @(posedge clk);
    #0.1;

    // We are now actually displaying the alarm time
    show_outputs;

    // Check alarm display while SHOW_ALARM is active
    if (
        display_ms_hr  == 8'h31 &&
        display_ls_hr  == 8'h32 &&
        display_ms_min == 8'h33 &&
        display_ls_min == 8'h34
    )
    begin
        $display("PASS: LCD displays 12:34");
    end
    else
    begin
        $display("FAIL: LCD alarm display is incorrect");
    end

    // Release alarm button
    alarm_button = 1'b0;

    // SHOW_ALARM -> SHOW_TIME
    @(posedge clk);
    #0.1;

end
endtask


    // ============================================================
    // MAIN TEST SEQUENCE
    // ============================================================

    initial
    begin

        // ========================================================
        // INITIAL CONDITIONS
        // ========================================================

        reset = 1'b1;

        // 10 = no key
        key = 4'd10;

        alarm_button = 1'b0;
        time_button  = 1'b0;


        // ========================================================
        // RESET
        // ========================================================

        #10;

        reset = 1'b0;

        // Allow reset release to settle
        #10;


        // ========================================================
        // RESET COMPLETE
        // ========================================================

        $display("");
        $display("======================================");
        $display(" RESET COMPLETE");
        $display("======================================");

        show_outputs;


        // ========================================================
        // TEST 1
        // SET ALARM TIME = 12:34
        // ========================================================

        $display("");
        $display("======================================");
        $display(" TEST 1: SET ALARM TIME = 12:34");
        $display("======================================");

        // Enter 1
        press_key(4'd1);

        // Enter 2
        press_key(4'd2);

        // Enter 3
        press_key(4'd3);

        // Enter 4
        press_key(4'd4);


        // Show contents of key register
        show_key_buffer;


        // Press alarm button
        // This loads key buffer into alarm register
        press_alarm_button;


        // Display alarm register contents
        $display(
            "Alarm register = %d%d:%d%d",
            dut.alarm_register.alarm_time_ms_hr,
            dut.alarm_register.alarm_time_ls_hr,
            dut.alarm_register.alarm_time_ms_min,
            dut.alarm_register.alarm_time_ls_min
        );

        show_outputs;


        // ========================================================
        // Verify Alarm Register
        // ========================================================

        if (
            dut.alarm_register.alarm_time_ms_hr  == 4'd1 &&
            dut.alarm_register.alarm_time_ls_hr  == 4'd2 &&
            dut.alarm_register.alarm_time_ms_min == 4'd3 &&
            dut.alarm_register.alarm_time_ls_min == 4'd4
        )
        begin
            $display("PASS: Alarm register = 12:34");
        end
        else
        begin
            $display("FAIL: Alarm register is incorrect");
        end


        // ========================================================
        // TEST 2
        // DISPLAY ALARM TIME
        // ========================================================

        $display("");
        $display("======================================");
        $display(" TEST 2: DISPLAY ALARM TIME");
        $display("======================================");

        display_alarm;





        // ========================================================
        // TEST 3
        // SET CURRENT TIME = 12:34
        // ========================================================

        $display("");
        $display("======================================");
        $display(" TEST 3: SET CURRENT TIME = 12:34");
        $display("======================================");

        // Enter 1
        press_key(4'd1);

        // Enter 2
        press_key(4'd2);

        // Enter 3
        press_key(4'd3);

        // Enter 4
        press_key(4'd4);


        // Show key buffer
        show_key_buffer;


        // Press time button
        // This loads the key buffer into counter
        press_time_button;


        // Display counter value
        $display(
            "Counter time = %0d:%0d:%0d",
            dut.core.hours,
            dut.core.minutes,
            dut.core.seconds
        );

        show_outputs;


        // ========================================================
        // Verify Current Time
        // ========================================================

        if (
            dut.core.hours   == 5'd12 &&
            dut.core.minutes == 6'd34 &&
            dut.core.seconds == 6'd0
        )
        begin
            $display("PASS: Counter time = 12:34:00");
        end
        else
        begin
            $display("FAIL: Counter time is incorrect");
        end


        // ========================================================
        // TEST 4
        // CHECK ALARM MATCH
        // ========================================================

        $display("");
        $display("======================================");
        $display(" TEST 4: CHECK ALARM MATCH");
        $display("======================================");

        #5;

        show_outputs;


        if (sound_alarm == 1'b1)
        begin
            $display("PASS: sound_alarm = 1");
        end
        else
        begin
            $display("FAIL: sound_alarm should be 1");
        end


        // ========================================================
        // TEST 5
        // NORMAL TIME COUNTING
        // ========================================================

        $display("");
        $display("======================================");
        $display(" TEST 5: NORMAL TIME COUNTING");
        $display("======================================");


        repeat (3)
        begin

            // Wait for next one-second pulse
            @(posedge dut.core.one_second);

            #0.1;

            $display(
                "Current binary time = %0d:%0d:%0d",
                dut.core.hours,
                dut.core.minutes,
                dut.core.seconds
            );

        end


        // ========================================================
        // FINAL STATUS
        // ========================================================

        $display("");
        $display("======================================");
        $display(" FINAL STATUS");
        $display("======================================");


        show_key_buffer;


        $display(
            "Alarm register = %d%d:%d%d",
            dut.alarm_register.alarm_time_ms_hr,
            dut.alarm_register.alarm_time_ls_hr,
            dut.alarm_register.alarm_time_ms_min,
            dut.alarm_register.alarm_time_ls_min
        );


        $display(
            "Current time = %0d:%0d:%0d",
            dut.core.hours,
            dut.core.minutes,
            dut.core.seconds
        );


        show_outputs;


        // ========================================================
        // END SIMULATION
        // ========================================================

        $display("");
        $display("======================================");
        $display(" INTEGRATION TEST COMPLETE");
        $display("======================================");

        #10;

        $finish;

    end

endmodule