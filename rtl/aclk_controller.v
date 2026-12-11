
`timescale 1ms/1us

module aclk_controller (
    input wire clk,
    input wire reset,
    input wire one_second,
    input wire alarm_button,
    input wire time_button,

    input wire [3:0] key_clean,
    input wire [3:0] key_event,
    input wire key_valid,

    output reg reset_count,
    output reg load_new_c,
    output reg show_new_time,
    output reg show_a,
    output reg load_new_a,
    output reg shift,
    output reg [3:0] key_to_store
);

    // FSM state encoding
    localparam SHOW_TIME       = 3'b000;
    localparam SHOW_ALARM      = 3'b001;
    localparam KEY_STORED      = 3'b010;
    localparam KEY_WAITED      = 3'b011;
    localparam KEY_ENTRY       = 3'b100;
    localparam SET_ALARM_TIME  = 3'b101;
    localparam SET_CURRENT_TIME = 3'b110;

    reg [2:0] state;
    reg [2:0] next_state;

    // Ten-second timeout counter
    reg [3:0] timeout_count;
    wire time_out;

    assign time_out = (timeout_count == 4'd10);

    // State register
    always @(posedge clk or posedge reset) begin
        if (reset)
            state <= SHOW_TIME;
        else
            state <= next_state;
    end

    // Capture the digit associated with a valid key event
    always @(posedge clk or posedge reset) begin
        if (reset)
            key_to_store <= 4'd10;
        else if (key_valid)
            key_to_store <= key_event;
    end

    // Timeout counter
    always @(posedge clk or posedge reset) begin
        if (reset)
            timeout_count <= 4'd0;
        else if (reset_count)
            timeout_count <= 4'd0;
        else if (one_second && (timeout_count < 4'd10))
            timeout_count <= timeout_count + 1'b1;
    end

    // Next-state logic
    always @(*) begin
        next_state = state;

        case (state)

            SHOW_TIME: begin
                if (alarm_button)
                    next_state = SHOW_ALARM;
                else if (key_valid)
                    next_state = KEY_STORED;
            end

            SHOW_ALARM: begin
                if (!alarm_button)
                    next_state = SHOW_TIME;
            end

            KEY_STORED: begin
                next_state = KEY_WAITED;
            end

            KEY_WAITED: begin
                if (key_clean == 4'd10)
                    next_state = KEY_ENTRY;
            end

            KEY_ENTRY: begin
                if (time_out)
                    next_state = SHOW_TIME;
                else if (alarm_button)
                    next_state = SET_ALARM_TIME;
                else if (time_button)
                    next_state = SET_CURRENT_TIME;
                else if (key_valid)
                    next_state = KEY_STORED;
            end

            SET_ALARM_TIME: begin
                next_state = SHOW_TIME;
            end

            SET_CURRENT_TIME: begin
                next_state = SHOW_TIME;
            end

            default: begin
                next_state = SHOW_TIME;
            end

        endcase
    end

    // Output logic
    always @(*) begin
        reset_count  = 1'b0;
        load_new_c   = 1'b0;
        show_new_time = 1'b0;
        show_a       = 1'b0;
        load_new_a   = 1'b0;
        shift        = 1'b0;

        case (state)

            SHOW_TIME: begin
                if (key_valid)
                    reset_count = 1'b1;
            end

            SHOW_ALARM: begin
                show_a = 1'b1;
            end

            KEY_STORED: begin
                show_new_time = 1'b1;
                shift = 1'b1;
            end

            KEY_WAITED: begin
                show_new_time = 1'b1;
            end

            KEY_ENTRY: begin
                show_new_time = 1'b1;
            end

            SET_ALARM_TIME: begin
                load_new_a = 1'b1;
            end

            SET_CURRENT_TIME: begin
                load_new_c = 1'b1;
            end

            default: begin
                // Default outputs are already inactive
            end

        endcase
    end

endmodule
