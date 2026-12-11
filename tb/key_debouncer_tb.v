
`timescale 1ms/1us

module key_debouncer_tb;

reg clk;
reg reset;
reg [3:0] key_sync;

wire [3:0] key_clean;

key_debouncer #(
    .CLK_FREQ_HZ(256),
    .DEBOUNCE_MS(40)
) uut (
    .clk(clk),
    .reset(reset),
    .key_sync(key_sync),
    .key_clean(key_clean)
);

// 256 Hz clock
initial clk = 0;
always #1.953125 clk = ~clk;

initial begin

    $dumpfile("key_debouncer.vcd");
    $dumpvars(0, key_debouncer_tb);

    $display("--------------------------------------");
    $display("TEST: KEY DEBOUNCER");
    $display("--------------------------------------");

    // TEST 1: Reset
    reset = 1;
    key_sync = 4'd10;

    #1;

    if (key_clean !== 4'd10)
        $fatal(1, "FAIL: Reset value incorrect");

    @(negedge clk);
    reset = 0;

    $display("PASS: Reset initializes key_clean to 10");

    // TEST 2: Short bouncing
    @(negedge clk);
    key_sync = 4'd5;

    repeat (2) @(negedge clk);
    key_sync = 4'd10;

    repeat (2) @(negedge clk);
    key_sync = 4'd5;

    repeat (2) @(negedge clk);
    key_sync = 4'd10;

    repeat (2) @(negedge clk);
    key_sync = 4'd5;

    // Check that short bouncing was not accepted
    repeat (3) @(negedge clk);

    if (key_clean !== 4'd10)
        $fatal(1, "FAIL: Debouncer accepted bouncing input");

    $display("PASS: Short bouncing was rejected");

    // TEST 3: Stable key press
    // Allow 11 stable clock cycles
    repeat (12) @(negedge clk);

    if (key_clean !== 4'd5)
        $fatal(1, "FAIL: Stable key press was not accepted");

    $display("PASS: Stable key press accepted");

    // TEST 4: Stable key release
    key_sync = 4'd10;

    repeat (12) @(negedge clk);

    if (key_clean !== 4'd10)
        $fatal(1, "FAIL: Stable key release was not accepted");

    $display("PASS: Stable key release accepted");

    $display("--------------------------------------");
    $display("ALL DEBOUNCER TESTS PASSED");
    $display("--------------------------------------");

    #2;
    $finish;
end

endmodule
