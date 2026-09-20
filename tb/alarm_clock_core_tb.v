`timescale 1ms/1us

module alarm_clock_core_tb;

reg clk;
reg reset;

wire [5:0] seconds;
wire [5:0] minutes;
wire [4:0] hours;

alarm_clock_core uut (

    .clk(clk),
    .reset(reset),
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