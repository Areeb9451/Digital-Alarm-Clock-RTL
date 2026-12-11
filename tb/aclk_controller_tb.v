
`timescale 1ms/1us

module aclk_controller_tb;

reg clk;
reg reset;
reg one_second;
reg alarm_button;
reg time_button;
reg [3:0] key_clean;
reg [3:0] key_event;
reg key_valid;

wire reset_count;
wire load_new_c;
wire show_new_time;
wire show_a;
wire load_new_a;
wire shift;
wire [3:0] key_to_store;

aclk_controller uut (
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

// Clock: 256 Hz
initial clk = 0;
always #1.953125 clk = ~clk;

// Reset task
task reset_dut;
begin
    @(negedge clk);
    reset = 1;
    key_clean = 4'd10;
    key_event = 4'd10;
    key_valid = 0;
    one_second = 0;
    alarm_button = 0;
    time_button = 0;

    @(negedge clk);
    reset = 0;
    @(posedge clk);
    #0.1;
end
endtask

// Enter KEY_ENTRY from SHOW_TIME using one digit
task enter_key_entry;
    input [3:0] digit;
begin
    // New key press
    @(negedge clk);
    key_clean = digit;
    key_event = digit;
    key_valid = 1;

    @(posedge clk);
    #0.1;

    if (uut.state !== 3'b010 || !shift)
        $fatal(1, "FAIL: Expected KEY_STORED");

    if (key_to_store !== digit)
        $fatal(1, "FAIL: Incorrect key capture");

    // End key-valid pulse
    @(negedge clk);
    key_valid = 0;

    @(posedge clk);
    #0.1;

    if (uut.state !== 3'b011 || shift)
        $fatal(1, "FAIL: Expected KEY_WAITED with shift low");

    // Release key
    @(negedge clk);
    key_clean = 4'd10;

    @(posedge clk);
    #0.1;

    if (uut.state !== 3'b100)
        $fatal(1, "FAIL: Expected KEY_ENTRY after key release");
end
endtask

// Generate one one-second pulse
task pulse_second;
begin
    @(negedge clk);
    one_second = 1;

    @(posedge clk);
    #0.1;

    @(negedge clk);
    one_second = 0;
end
endtask

initial begin
    $dumpfile("aclk_controller.vcd");
    $dumpvars(0, aclk_controller_tb);

    // Initial values
    reset = 1;
    one_second = 0;
    alarm_button = 0;
    time_button = 0;
    key_clean = 4'd10;
    key_event = 4'd10;
    key_valid = 0;

    $display("--------------------------------------");
    $display("TEST: CONTROLLER FSM");
    $display("--------------------------------------");

    // TEST 1: RESET
    reset_dut();

    if (uut.state !== 3'b000)
        $fatal(1, "FAIL: Reset state is not SHOW_TIME");

    $display("PASS: Reset -> SHOW_TIME");

    // TEST 2: SHOW_TIME -> SHOW_ALARM
    @(negedge clk);
    alarm_button = 1;

    @(posedge clk);
    #0.1;

    if (uut.state !== 3'b001 || !show_a)
        $fatal(1, "FAIL: SHOW_ALARM transition");

    $display("PASS: SHOW_TIME -> SHOW_ALARM");

    // TEST 3: SHOW_ALARM -> SHOW_TIME
    @(negedge clk);
    alarm_button = 0;

    @(posedge clk);
    #0.1;

    if (uut.state !== 3'b000 || show_a)
        $fatal(1, "FAIL: Return to SHOW_TIME");

    $display("PASS: SHOW_ALARM -> SHOW_TIME");

    // TEST 4: SHOW_TIME -> KEY_STORED -> KEY_WAITED -> KEY_ENTRY
    enter_key_entry(4'd5);

    $display("PASS: Key press, capture, and release sequence");

    // TEST 5: KEY_ENTRY -> KEY_STORED with another digit
    @(negedge clk);
    key_clean = 4'd6;
    key_event = 4'd6;
    key_valid = 1;

    @(posedge clk);
    #0.1;

    if (uut.state !== 3'b010 || !shift)
        $fatal(1, "FAIL: Second digit did not enter KEY_STORED");

    if (key_to_store !== 4'd6)
        $fatal(1, "FAIL: Second digit was not captured");

    $display("PASS: Second digit captured correctly");

    // Return to KEY_ENTRY
    @(negedge clk);
    key_valid = 0;

    @(posedge clk);
    #0.1;

    @(negedge clk);
    key_clean = 4'd10;

    @(posedge clk);
    #0.1;

    if (uut.state !== 3'b100)
        $fatal(1, "FAIL: Did not return to KEY_ENTRY");

    // TEST 6: KEY_ENTRY -> SET_ALARM_TIME
    @(negedge clk);
    alarm_button = 1;

    @(posedge clk);
    #0.1;

    if (uut.state !== 3'b101 || !load_new_a)
        $fatal(1, "FAIL: SET_ALARM_TIME transition");

    $display("PASS: KEY_ENTRY -> SET_ALARM_TIME");

    // TEST 7: SET_ALARM_TIME -> SHOW_TIME
    @(negedge clk);
    alarm_button = 0;

    @(posedge clk);
    #0.1;

    if (uut.state !== 3'b000)
        $fatal(1, "FAIL: SET_ALARM_TIME -> SHOW_TIME");

    $display("PASS: SET_ALARM_TIME -> SHOW_TIME");

    // TEST 8: KEY_ENTRY -> SET_CURRENT_TIME
    enter_key_entry(4'd7);

    @(negedge clk);
    time_button = 1;

    @(posedge clk);
    #0.1;

    if (uut.state !== 3'b110 || !load_new_c)
        $fatal(1, "FAIL: SET_CURRENT_TIME transition");

    $display("PASS: KEY_ENTRY -> SET_CURRENT_TIME");

    // TEST 9: SET_CURRENT_TIME -> SHOW_TIME
    @(negedge clk);
    time_button = 0;

    @(posedge clk);
    #0.1;

    if (uut.state !== 3'b000)
        $fatal(1, "FAIL: SET_CURRENT_TIME -> SHOW_TIME");

    $display("PASS: SET_CURRENT_TIME -> SHOW_TIME");

    // TEST 10: KEY_ENTRY timeout after 10 seconds
    enter_key_entry(4'd2);

    repeat (10)
        pulse_second();

    // Counter reaches 10 on the tenth pulse.
    // FSM evaluates time_out on the following clock.
    @(posedge clk);
    #0.1;

    if (uut.state !== 3'b000)
        $fatal(1, "FAIL: KEY_ENTRY timeout");

    $display("PASS: KEY_ENTRY -> SHOW_TIME after 10 seconds");

    $display("--------------------------------------");
    $display("ALL CONTROLLER TESTS PASSED");
    $display("--------------------------------------");

    #2;
    $finish;
end

endmodule
