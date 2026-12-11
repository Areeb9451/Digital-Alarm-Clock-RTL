`timescale 1ms/1us

module time_generator_tb;

reg clk;
reg reset;

wire one_second;

time_generator uut (
    .clk(clk),
    .reset(reset),
    .one_second(one_second)
);

//1 ms  → unit used for writing delays----->us- micro seconds
//1 us  → smallest time resolution(simulation precision)--------->ns- nano seconds


always begin 
    #1.953125 clk = ~clk;
end


always @(posedge one_second)
begin
  $display("one_second pulse at TIME = %0.3f", $realtime);
end
  
  
initial begin
    clk = 0;
    reset = 1;

    #10;

    reset = 0;

    #1010;

    $finish;
end

initial begin
    $dumpfile("time_generator.vcd"); // Set the name/path of the VCD file that the simulator will use to record value changes."
    $dumpvars(0, time_generator_tb); // → Which signals should I record?
end
/*
$dumpfile + $dumpvars = tell Icarus Verilog to record 
simulation activity so GTKWave can display it.
*/

endmodule