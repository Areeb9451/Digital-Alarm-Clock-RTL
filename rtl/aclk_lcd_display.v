`timescale 1ms/1us

module aclk_lcd_display (

// Current time inputs
  input wire [3:0] current_time_ms_hr,
  input wire [3:0] current_time_ls_hr,
  input wire [3:0] current_time_ms_min,
  input wire [3:0] current_time_ls_min,
  input wire alarm_enabled,

  // Alarm Time inputs

  input wire [3:0] alarm_time_ms_hr,
  input wire [3:0] alarm_time_ls_hr,
  input wire [3:0] alarm_time_ms_min,
  input wire [3:0] alarm_time_ls_min,

  // Key / new time input

  input wire [3:0] key_ms_hr,
  input wire [3:0] key_ls_hr,
  input wire [3:0] key_ms_min,
  input wire [3:0] key_ls_min,

  // Display control signals
  input wire show_a,
  input wire show_new_time,

  //LCD Display outputs
  output wire [7:0] display_ms_hr,
  output wire [7:0] display_ls_hr,
  output wire [7:0] display_ms_min,
  output wire [7:0] display_ls_min,
  
  // Alarm Output
  output wire sound_alarm

);

 // Internal Logic Sound

 assign sound_alarm = alarm_enabled &&
                      (current_time_ms_hr == alarm_time_ms_hr) &&
                      (current_time_ls_hr == alarm_time_ls_hr) &&
                      (current_time_ms_min == alarm_time_ms_min) &&
                      (current_time_ls_min == alarm_time_ls_min); 

 // LCD Driver - Most Siginificant Hour Digit

aclk_lcd_driver lcd_ms_hr (

  .alarm_time(alarm_time_ms_hr),
  .current_time(current_time_ms_hr),
  .key(key_ms_hr),

  .show_a(show_a),
  .show_new_time(show_new_time),
  .display_time(display_ms_hr)

);

// LCD Driver - Least Significant Hour Digit

aclk_lcd_driver lcd_ls_hr (

  .alarm_time(alarm_time_ls_hr),
  .current_time(current_time_ls_hr),
  .key(key_ls_hr),

  .show_a(show_a),
  .show_new_time(show_new_time),
  .display_time(display_ls_hr)

);

// LCD Driver - Most Significant Minute Digit

aclk_lcd_driver lcd_ms_min (

  .alarm_time(alarm_time_ms_min),
  .current_time(current_time_ms_min),
  .key(key_ms_min),

  .show_a(show_a),
  .show_new_time(show_new_time),
  .display_time(display_ms_min)

);

// LCD Driver - Least Significant Minute Digit

aclk_lcd_driver lcd_ls_min (

  .alarm_time(alarm_time_ls_min),
  .current_time(current_time_ls_min),
  .key(key_ls_min),

  .show_a(show_a),
  .show_new_time(show_new_time),
  .display_time(display_ls_min)

);


endmodule