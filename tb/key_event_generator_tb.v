
`timescale 1ms/1us

module key_event_generator_tb;

reg clk;
reg reset;
reg [3:0] key_clean;

wire [3:0] key_event;
wire key_valid;

integer event_count;

key_event_generator uut (
    .clk(clk),
    .reset(reset),
    .key_clean(key_clean),
    .key_event(key_event),
    .key_valid(key_valid)
);

// 256 Hz clock
initial clk = 0;
always #1.953125 clk = ~clk;

// Count valid events
always @(negedge clk) begin
    if (!reset && key_valid)
        event_count = event_count + 1;
end

initial begin

    $dumpfile("key_event_generator.vcd");
    $dumpvars(0, key_event_generator_tb);

    event_count = 0;

    $display("--------------------------------------");
    $display("TEST: KEY EVENT GENERATOR");
    $display("--------------------------------------");

    // TEST 1: Reset
    reset = 1;
    key_clean = 4'd10;

    #1;

    if (key_valid !== 1'b0)
        $fatal(1, "FAIL: key_valid should be zero during reset");

    @(negedge clk);
    reset = 0;

    $display("PASS: Reset initializes event generator");

    // TEST 2: Press digit 5
    @(negedge clk);
    key_clean = 4'd5;

    @(posedge clk);
    #0.1;

    if (key_valid !== 1'b1 || key_event !== 4'd5)
        $fatal(1, "FAIL: Digit 5 event not generated");

    $display("PASS: Digit 5 generates a valid event");

    // Hold key for 50 ms
    repeat (13) @(negedge clk);

    if (event_count !== 1)
        $fatal(1, "FAIL: Held key generated repeated events");

    $display("PASS: Held key generates only one event");

    // TEST 3: Release key
    key_clean = 4'd10;

    repeat (3) @(negedge clk);

    if (key_valid !== 1'b0)
        $fatal(1, "FAIL: Event remains active after key release");

    $display("PASS: Key release clears valid event");

    // TEST 4: Press another digit
    key_clean = 4'd6;

    @(posedge clk);
    #0.1;

    if (key_valid !== 1'b1 || key_event !== 4'd6)
        $fatal(1, "FAIL: Digit 6 event not generated");

    // Wait for falling-edge event counter
    @(negedge clk);
    #0.1;

    if (event_count !== 2)
        $fatal(1, "FAIL: Expected exactly two events");

    $display("PASS: A new press generates a second event");

    $display("--------------------------------------");
    $display("ALL KEY EVENT GENERATOR TESTS PASSED");
    $display("--------------------------------------");

    #2;
    $finish;
end

endmodule
