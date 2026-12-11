
`timescale 1ms/1us

module key_hold_tb;

    reg clk;
    reg reset;
    reg [3:0] key;
    reg alarm_button;
    reg time_button;

    wire [7:0] display_ms_hr;
    wire [7:0] display_ls_hr;
    wire [7:0] display_ms_min;
    wire [7:0] display_ls_min;
    wire sound_alarm;

    integer shift_count;

    // DUT
    alarm_clk_rtl dut (
        .clk(clk),
        .reset(reset),
        .key(key),
        .alarm_button(alarm_button),
        .time_button(time_button),
        .display_ms_hr(display_ms_hr),
        .display_ls_hr(display_ls_hr),
        .display_ms_min(display_ms_min),
        .display_ls_min(display_ls_min),
        .sound_alarm(sound_alarm)
    );

    // 256 Hz clock
    initial clk = 1'b0;
    always #1.953125 clk = ~clk;

    // Count every rising edge of the shift signal
    always @(posedge dut.shift)
        shift_count = shift_count + 1;

    // Wait for shift, with a timeout
    task wait_for_shift;
        integer cycles;
        begin
            cycles = 0;

            while ((dut.shift !== 1'b1) && (cycles < 100)) begin
                @(posedge clk);
                #0.1;
                cycles = cycles + 1;
            end

            if (dut.shift !== 1'b1)
                $fatal(1, "TIMEOUT: shift was not asserted");
        end
    endtask

    // Wait until the FSM returns to KEY_ENTRY
    task wait_for_key_entry;
        integer cycles;
        begin
            cycles = 0;

            while ((dut.controller.state !== 3'b100) &&
                   (cycles < 100)) begin
                @(posedge clk);
                #0.1;
                cycles = cycles + 1;
            end

            if (dut.controller.state !== 3'b100)
                $fatal(1, "TIMEOUT: FSM did not return to KEY_ENTRY");
        end
    endtask

    // Overall simulation watchdog
    initial begin
        #2000;
        $fatal(1, "TIMEOUT: testbench watchdog expired");
    end

    initial begin
        // Initial conditions
        reset = 1'b1;
        key = 4'd10;       // No key pressed
        alarm_button = 1'b0;
        time_button = 1'b0;
        shift_count = 0;

        // Reset
        #20;
        reset = 1'b0;
        #5;

        $display("--------------------------------------");
        $display("TEST: LONG KEY HOLD");
        $display("--------------------------------------");

        // Press digit 5
        key = 4'd5;

        // Wait for the controller to assert shift
        wait_for_shift;

        // Allow the key register to capture the digit
        @(posedge clk);
        #0.1;

        // Keep the key pressed for 500 ms
        #500;

        // Verify only one shift occurred
        if (shift_count != 1)
            $fatal(1, "FAIL: Expected 1 shift, observed %0d",
                   shift_count);

        if (dut.key_register.key_buffer_ls_min !== 4'd5)
            $fatal(1, "FAIL: Digit 5 was not stored correctly");

        $display("PASS: Holding digit 5 for 500 ms caused exactly one shift.");

        // Release digit 5
        key = 4'd10;

        // Wait for the debouncer and FSM to recognize release
        wait_for_key_entry;

        // Press digit 6
        key = 4'd6;

        wait_for_shift;

        // Allow the key register to capture digit 6
        @(posedge clk);
        #0.1;

        // Verify the second key caused exactly one additional shift
        if (shift_count != 2)
            $fatal(1, "FAIL: Expected 2 total shifts, observed %0d",
                   shift_count);

        if ((dut.key_register.key_buffer_ms_min !== 4'd5) ||
            (dut.key_register.key_buffer_ls_min !== 4'd6))
            $fatal(1, "FAIL: Key buffer does not contain the expected digits");

        $display("PASS: Digit 6 caused exactly one additional shift.");
        $display("PASS: Key buffer contains the expected digits 5 and 6.");
        $display("--------------------------------------");
        $display("ALL LONG-KEY-HOLD TESTS PASSED");
        $display("--------------------------------------");

        $finish;
    end

endmodule
