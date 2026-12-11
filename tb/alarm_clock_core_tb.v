`timescale 1ms/1us

module alarm_clock_core_tb;

reg clk;
reg reset;

reg load_new_c;

reg [3:0] new_current_ms_hr;
reg [3:0] new_current_ls_hr;
reg [3:0] new_current_ms_min;
reg [3:0] new_current_ls_min;


wire [5:0] seconds;
wire [5:0] minutes;
wire [4:0] hours;

alarm_clock_core uut (

    .clk(clk),
    .reset(reset),

    .load_new_c(load_new_c),

    .new_current_ms_hr(new_current_ms_hr),
    .new_current_ls_hr(new_current_ls_hr),
    .new_current_ms_min(new_current_ms_min),
    .new_current_ls_min(new_current_ls_min),

    .seconds(seconds),
    .minutes(minutes),
    .hours(hours)

);

always begin
    #1.953125 clk = ~clk;
end

initial begin

    clk = 0;
    reset = 1;

    load_new_c = 1'b0;
    
    new_current_ms_hr  = 4'd0;
    new_current_ls_hr  = 4'd0;
    new_current_ms_min = 4'd0;
    new_current_ls_min = 4'd0;

    #10;
    reset = 0;

    #1000;

    $finish;

end

initial begin

    $dumpfile("alarm_clock_core.vcd");
    $dumpvars(0, alarm_clock_core_tb);

end

endmodule