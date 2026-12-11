`timescale 1ms/1us

module alarm_clock_core (

    input clk,
    input reset,

    //Current-time loading control
    input load_new_c,

    // New Current time
    input [3:0] new_current_ms_hr,
    input [3:0] new_current_ls_hr,
    input [3:0] new_current_ms_min,
    input [3:0] new_current_ls_min,
    
    // Outputs

    output one_second,

    output [5:0] seconds,
    output [5:0] minutes,
    output [4:0] hours

);

wire one_second_internal;

assign one_second = one_second_internal;


time_generator tg (

    .clk(clk),
    .reset(reset),
    .one_second(one_second_internal)

);

counter cnt (

    .clk(clk),
    .reset(reset),
    .one_second(one_second_internal),
    
    .load_new_c(load_new_c),

    .new_current_ms_hr(new_current_ms_hr),
    .new_current_ls_hr(new_current_ls_hr),
    .new_current_ms_min(new_current_ms_min),
    .new_current_ls_min(new_current_ls_min),
    
    .seconds(seconds),
    .minutes(minutes),
    .hours(hours)

);

endmodule