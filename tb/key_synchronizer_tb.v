
`timescale 1ms/1us

module key_synchronizer_tb;

reg clk;
reg reset;
reg [3:0] key;

wire [3:0] key_sync;

key_synchronizer uut (
    .clk(clk),
    .reset(reset),
    .key(key),
    .key_sync(key_sync)
);

// 256 Hz clock
initial clk = 0;
always #1.953125 clk = ~clk;

initial begin

    $dumpfile("key_synchronizer.vcd");
    $dumpvars(0, key_synchronizer_tb);

    $display("--------------------------------------");
    $display("TEST: KEY SYNCHRONIZER");
    $display("--------------------------------------");

    // TEST 1: Reset
    reset = 1;
    key = 4'd10;

    #1;

    if (key_sync !== 4'd10)
        $fatal(1, "FAIL: Reset value incorrect");

    @(negedge clk);
    reset = 0;

    $display("PASS: Reset initializes key_sync to 10");

    // TEST 2: Synchronize digit 5
    @(negedge clk);
    key = 4'd5;

    @(posedge clk);
    #0.1;

    if (key_sync !== 4'd10)
        $fatal(1, "FAIL: Output changed before two clock edges");

    @(posedge clk);
    #0.1;

    if (key_sync !== 4'd5)
        $fatal(1, "FAIL: Digit 5 not synchronized");

    $display("PASS: Digit 5 synchronized after two clock edges");

    // TEST 3: Synchronize key release
    @(negedge clk);
    key = 4'd10;

    @(posedge clk);
    #0.1;

    if (key_sync !== 4'd5)
        $fatal(1, "FAIL: Release appeared too early");

    @(posedge clk);
    #0.1;

    if (key_sync !== 4'd10)
        $fatal(1, "FAIL: Key release not synchronized");

    $display("PASS: Key release synchronized correctly");

    $display("--------------------------------------");
    $display("ALL KEY SYNCHRONIZER TESTS PASSED");
    $display("--------------------------------------");

    #2;
    $finish;
end

endmodule
