`timescale 1ms/1us

module counter_tb;

reg clk;
reg reset;
reg one_second;

wire [5:0] seconds;
wire [5:0] minutes;
wire [4:0] hours;

counter uut (
    .clk(clk),
    .reset(reset),
    .one_second(one_second),
    .seconds(seconds),
    .minutes(minutes),
    .hours(hours)
);

always begin
    #1.953125 clk = ~clk;      //No Risk of Race Conditions: The primary reason to use <= is to prevent race conditions when multiple registers update simultaneously on a clock edge (e.g., inside an always @(posedge clk) block).                                
end

initial begin

    clk = 0;
    reset = 1;
    one_second = 0;

    #10;
    reset = 0;

uut.seconds = 6'd58;
uut.minutes = 6'd59;
uut.hours = 5'd23;

repeat (5)
begin
  
    @(posedge clk);
    #0.001;
    one_second = 1;

    @(posedge clk);
    #0.001;
    one_second = 0;
end

#10;
$finish;

end

initial begin
    $dumpfile("counter.vcd");
    $dumpvars(0, counter_tb);
end

endmodule