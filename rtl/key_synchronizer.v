`timescale 1ms/1us

module key_synchronizer (
    input wire clk,
    input wire reset,
    input wire [3:0] key,
    output reg [3:0] key_sync
);

reg [3:0] key_sync_ff1;

always @(posedge clk or posedge reset)
begin
   
   if (reset) 
   begin
       key_sync_ff1 <= 4'd10;
       key_sync <= 4'd10;
   end

   else begin
       key_sync_ff1 <= key;
       key_sync <= key_sync_ff1;
   end

end
endmodule