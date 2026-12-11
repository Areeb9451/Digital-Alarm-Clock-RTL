`timescale 1ms/1us

module alarm_clk_rtl (

    input wire clk,
    input wire reset,

    input wire [3:0] key,
    
    input wire alarm_button,
    input wire time_button,

    output wire [7:0] display_ms_hr,
    output wire [7:0] display_ls_hr,
    output wire [7:0] display_ms_min,
    output wire [7:0] display_ls_min,

    output wire sound_alarm

);

wire [3:0] key_sync;
wire [3:0] key_to_store;
wire [3:0] key_clean;
wire [3:0] key_event;
wire key_valid;


// Internal Control Signals

wire one_second;

wire reset_count;
wire load_new_c;
wire show_new_time;
wire show_a;
wire load_new_a;
wire shift;
wire alarm_enabled;


// Key Register Signals

wire [3:0] key_buffer_ms_hr;
wire [3:0] key_buffer_ls_hr;
wire [3:0] key_buffer_ms_min;
wire [3:0] key_buffer_ls_min;


// Alarm Register Signals

wire [3:0] alarm_time_ms_hr;
wire [3:0] alarm_time_ls_hr;
wire [3:0] alarm_time_ms_min;
wire [3:0] alarm_time_ls_min;



// Current Time Signals

wire [5:0] seconds;
wire [5:0] minutes;
wire [4:0] hours;


// Current Time BCD Signals

wire [3:0] current_time_ms_hr;
wire [3:0] current_time_ls_hr;
wire [3:0] current_time_ms_min;
wire [3:0] current_time_ls_min;


// Added in project 2.0
key_synchronizer key_sync_inst (
    .clk(clk),
    .reset(reset),
    .key(key),
    .key_sync(key_sync)
);

key_debouncer #(
    .CLK_FREQ_HZ(256),
    .DEBOUNCE_MS(40)
) key_debounce_inst (
    .clk(clk),
    .reset(reset),
    .key_sync(key_sync),
    .key_clean(key_clean)
);

key_event_generator key_event_inst (
    .clk(clk),
    .reset(reset),
    .key_clean(key_clean),
    .key_event(key_event),
    .key_valid(key_valid)
);




// Controller


aclk_controller controller (
    .clk(clk),
    .reset(reset),
    .one_second(one_second),
    .alarm_button(alarm_button),
    .time_button(time_button),

    .key_clean(key_clean),
    .key_event(key_event),
    .key_valid(key_valid),

    .reset_count(reset_count),
    .load_new_c(load_new_c),
    .show_new_time(show_new_time),
    .show_a(show_a),
    .load_new_a(load_new_a),
    .shift(shift),
    .key_to_store(key_to_store)
);


// Key Register

aclk_keyreg key_register (

    .clk(clk),
    .reset(reset),
    .key(key_to_store),
    .shift(shift),

    .key_buffer_ms_hr(key_buffer_ms_hr),
    .key_buffer_ms_min(key_buffer_ms_min),
    .key_buffer_ls_hr(key_buffer_ls_hr),
    .key_buffer_ls_min(key_buffer_ls_min)

);


// Alarm Register

aclk_areg alarm_register (

    .clk(clk),
    .reset(reset),
    .load_new_a(load_new_a),

    .new_alarm_ms_hr(key_buffer_ms_hr),
    .new_alarm_ls_hr(key_buffer_ls_hr),
    .new_alarm_ms_min(key_buffer_ms_min),
    .new_alarm_ls_min(key_buffer_ls_min),

    .alarm_time_ms_hr(alarm_time_ms_hr),
    .alarm_time_ls_hr(alarm_time_ls_hr),
    .alarm_time_ms_min(alarm_time_ms_min),
    .alarm_time_ls_min(alarm_time_ls_min),
    .alarm_enabled(alarm_enabled)

);


// Time Generator + Counter

alarm_clock_core core (

    .clk(clk),
    .reset(reset),

    .load_new_c(load_new_c),

    .new_current_ms_hr(key_buffer_ms_hr),
    .new_current_ls_hr(key_buffer_ls_hr),
    .new_current_ms_min(key_buffer_ms_min),
    .new_current_ls_min(key_buffer_ls_min),

    .one_second(one_second),

    .seconds(seconds),
    .minutes(minutes),
    .hours(hours)

);


// Binary Time -> BCD Digits

time_to_bcd converter (

    .hours(hours),
    .minutes(minutes),

    .current_time_ms_hr(current_time_ms_hr),
    .current_time_ls_hr(current_time_ls_hr),
    .current_time_ms_min(current_time_ms_min),
    .current_time_ls_min(current_time_ls_min)

);


// LCD Display

aclk_lcd_display lcd_display (

    // Current time
    .current_time_ms_hr(current_time_ms_hr),
    .current_time_ls_hr(current_time_ls_hr),
    .current_time_ms_min(current_time_ms_min),
    .current_time_ls_min(current_time_ls_min),

    // Alarm time
    .alarm_time_ms_hr(alarm_time_ms_hr),
    .alarm_time_ls_hr(alarm_time_ls_hr),
    .alarm_time_ms_min(alarm_time_ms_min),
    .alarm_time_ls_min(alarm_time_ls_min),

    // Key buffer
    .key_ms_hr(key_buffer_ms_hr),
    .key_ls_hr(key_buffer_ls_hr),
    .key_ms_min(key_buffer_ms_min),
    .key_ls_min(key_buffer_ls_min),

    // Display control
    .show_a(show_a),
    .show_new_time(show_new_time),

    .alarm_enabled(alarm_enabled),

    // LCD outputs
    .display_ms_hr(display_ms_hr),
    .display_ls_hr(display_ls_hr),
    .display_ms_min(display_ms_min),
    .display_ls_min(display_ls_min),

    // Alarm
    .sound_alarm(sound_alarm)

);

endmodule