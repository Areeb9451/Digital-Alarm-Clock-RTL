`timescale 1ms/1us

module aclk_areg_tb;

reg clk;
reg reset;
reg load_new_a;

reg [3:0] new_alarm_ms_hr;
reg [3:0] new_alarm_ms_min;
reg [3:0] new_alarm_ls_hr;
reg [3:0] new_alarm_ls_min;

wire [3:0] alarm_time_ms_hr;
wire [3:0] alarm_time_ms_min;
wire [3:0] alarm_time_ls_hr;
wire [3:0] alarm_time_ls_min;


aclk_areg uut (

    .clk(clk),
    .reset(reset),
    .load_new_a(load_new_a),

    .new_alarm_ms_hr(new_alarm_ms_hr),
    .new_alarm_ms_min(new_alarm_ms_min),
    .new_alarm_ls_hr(new_alarm_ls_hr),
    .new_alarm_ls_min(new_alarm_ls_min),

    .alarm_time_ms_hr(alarm_time_ms_hr),
    .alarm_time_ms_min(alarm_time_ms_min),
    .alarm_time_ls_hr(alarm_time_ls_hr),
    .alarm_time_ls_min(alarm_time_ls_min)

);


// Clock generation

always begin
    #1.953125 clk = ~clk;
end


initial begin

    clk = 0;

    reset = 1;
    load_new_a = 0;

    new_alarm_ms_hr = 4'd0;
    new_alarm_ls_hr = 4'd0;
    new_alarm_ms_min = 4'd0;
    new_alarm_ls_min = 4'd0;


    // Reset

    #10;

    reset = 0;


    // Load alarm = 07:30

    new_alarm_ms_hr = 4'd0;
    new_alarm_ls_hr = 4'd7;
    new_alarm_ms_min = 4'd3;
    new_alarm_ls_min = 4'd0;

    load_new_a = 1;

    @(posedge clk);
    #0.1;

    load_new_a = 0;


    // Test HOLD

    // Change input to 12:45
    // But do NOT load it.

    new_alarm_ms_hr = 4'd1;
    new_alarm_ls_hr = 4'd2;
    new_alarm_ms_min = 4'd4;
    new_alarm_ls_min = 4'd5;

    repeat (4)
        @(posedge clk);


    // Load new alarm = 12:45

    load_new_a = 1;

    @(posedge clk);
    #0.1;

    load_new_a = 0;


    #10;

    $finish;

end


initial begin

    $dumpfile("aclk_areg.vcd");
    $dumpvars(0, aclk_areg_tb);

end

endmodule