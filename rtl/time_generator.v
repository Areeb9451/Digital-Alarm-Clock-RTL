`timescale 1ms/1us


module time_generator #(
     parameter integer CLK_FREQ_HZ = 256
)(
    input clk,
    input reset,
    output reg one_second
);

localparam integer COUNTER_WIDTH = 
    (CLK_FREQ_HZ <= 1) ? 1 : $clog2(CLK_FREQ_HZ);

reg [COUNTER_WIDTH-1:0] clock_count;


always @(posedge clk or posedge reset)
begin

  if (reset)
  begin
      clock_count <= {COUNTER_WIDTH{1'd0}}; //Take this 1-bit zero, and duplicate it COUNTER_WIDTH times
      one_second <= 1'b0;
  end

  else 
  begin
      if(clock_count == CLK_FREQ_HZ - 1)
      begin
          clock_count <= {COUNTER_WIDTH{1'b0}};
          one_second <= 1'b1;
      end

          else
          begin
              clock_count <= clock_count + 1'b1;
              one_second <= 1'b0;
          end
  end
end

endmodule
