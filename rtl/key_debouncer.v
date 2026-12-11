`timescale 1ms/1us

module key_debouncer #(
    parameter integer CLK_FREQ_HZ = 256,
    parameter integer DEBOUNCE_MS = 40
)(
    input  wire       clk,
    input  wire       reset,
    input  wire [3:0] key_sync,

    output reg  [3:0] key_clean
);

 
    localparam integer DEBOUNCE_CYCLES =
        (CLK_FREQ_HZ * DEBOUNCE_MS + 999) / 1000;

   
    localparam integer COUNTER_WIDTH =
        (DEBOUNCE_CYCLES <= 1) ? 1 : $clog2(DEBOUNCE_CYCLES + 1);

    reg [COUNTER_WIDTH-1:0] debounce_count;

    reg [3:0] candidate_key;

    always @(posedge clk or posedge reset) begin

        if (reset) begin
            debounce_count <= 0;
            key_clean      <= 4'd10;
            candidate_key  <= 4'd10;
        end
        
        else begin

            if (key_sync != candidate_key) begin
                
                candidate_key <= key_sync;
                debounce_count <= 0;

            end

            else if (candidate_key == key_clean) begin

                    debounce_count <= 0;

                end

                else begin

                    if(debounce_count == DEBOUNCE_CYCLES -1) begin
                      
                      key_clean <= candidate_key;
                      debounce_count <= 0;
                    end

                    else begin

                      debounce_count <= debounce_count + 1'b1;

                    end

                end

            end

        end


endmodule