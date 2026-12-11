`timescale 1ms/1us

module aclk_keyreg_tb;

reg clk;
reg reset;
reg [3:0] key;
reg shift;

wire [3:0] key_buffer_ms_hr;
wire [3:0] key_buffer_ls_hr;
wire [3:0] key_buffer_ms_min;
wire [3:0] key_buffer_ls_min;

aclk_keyreg uut (
    .clk(clk),
    .reset(reset),
    .key(key),
    .shift(shift),

    .key_buffer_ms_hr(key_buffer_ms_hr),
    .key_buffer_ls_hr(key_buffer_ls_hr),
    .key_buffer_ms_min(key_buffer_ms_min),
    .key_buffer_ls_min(key_buffer_ls_min)

);

always begin
  #1.953125 clk = ~clk;
end

initial begin
    
    clk = 0;
    reset = 1;
    key = 4'd0;
    shift = 0;

    #10;
    reset = 0;

    // Enter 1
    key = 4'd1;
    shift = 1;
    @(posedge clk);
    #0.1;
    shift = 0;   


    // Enter 2
    key = 4'd2;
    shift = 1;
    @(posedge clk);
    #0.1;
    shift = 0; 


    // Enter 5
    key = 4'd5;
    shift = 1;
    @(posedge clk);
    #0.1;
    shift = 0; 


    // Enter 9
    key = 4'd9;
    shift = 1;
    @(posedge clk);
    #0.1;
    shift = 0; 


    #10;
$finish; 

end

initial begin
    $dumpfile("aclk_keyreg.vcd");
    $dumpvars(0, aclk_keyreg_tb);
end

endmodule