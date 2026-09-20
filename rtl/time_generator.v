`timescale 1ms/1us

module time_generator (
    input clk,
    input reset,
    output reg one_second
);
reg [7:0] clock_count;

always @(posedge clk or posedge reset)
begin
  if (reset)
  begin
      clock_count <= 8'd0;
      one_second <= 1'b0;
  end
  else 
  begin
      if(clock_count == 8'd255)
      begin
          clock_count <= 8'd0;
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
