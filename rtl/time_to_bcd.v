`timescale 1ms/1us

module time_to_bcd (

    input wire [4:0] hours,
    input wire [5:0] minutes,

    output wire [3:0] current_time_ms_hr,
    output wire [3:0] current_time_ls_hr,
    output wire [3:0] current_time_ms_min,
    output wire [3:0] current_time_ls_min
);

assign current_time_ms_hr = hours / 10;
assign current_time_ls_hr = hours % 10;

assign current_time_ms_min = minutes / 10;
assign current_time_ls_min = minutes % 10;

endmodule