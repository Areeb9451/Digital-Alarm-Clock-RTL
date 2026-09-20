`timescale 1ms/1us

module aclk_controller_tb;

reg clk;
reg reset;
reg one_second;
reg alarm_button;
reg time_button;
reg [3:0] key;

wire reset_count;
wire load_new_c;
wire show_new_time;
wire show_a;
wire load_new_a;
wire shift;


aclk_controller uut (
    .clk(clk),
    .reset(reset),
    .one_second(one_second),
    .alarm_button(alarm_button),
    .time_button(time_button),
    .key(key),

    .reset_count(reset_count),
    .load_new_c(load_new_c),
    .show_new_time(show_new_time),
    .show_a(show_a),
    .load_new_a(load_new_a),
    .shift(shift)
);
//----------------------------------------- 
//Clock generation
//-------------------------------------------

always begin
    #1.953125 clk = ~clk;
end

//--------------------------
// Test Sequence
//-------------------------


initial
begin
    clk = 0;
    reset = 1;

    one_second = 0;
    alarm_button = 0;
    time_button = 0;
    key = 4'd10;


//--------------------------------
// Test 1 : RESET
//---------------------------------

reset = 1;

#5;

reset = 0;

#5;

//-----------------------------------
// TEST 2 : SHOW TIME -> SHOW ALARM
//---------------------------------

alarm_button = 1;

@(posedge clk);
#0.1;


//-----------------------------------
// TEST 3 : SHOW ALARM -> SHOW TIME
//----------------------------------

alarm_button = 0;

@(posedge clk);
#0.1;

#2;

//---------------------------------
// TEST 4 : SHOW TIME -> KEY_STORED
//--------------------------------

key = 4'd1;

@(posedge clk);
#0.1;

//----------------------------------
// TEST 5: KEY_STORED -> KEY_WAITED
//--------------------------------

key = 4'd10;

@(posedge clk);
#0.1;

//--------------------------------------
// TEST 6 : KEY_WAITED -> KEY_ENTRY
//-------------------------------------

key = 4'd2;
@(posedge clk);
#0.1;

//--------------------------------------
// TEST 7: KEY_ENTRY -> SET_ALARM
//------------------------------------

alarm_button = 1;

@(posedge clk);
#0.1;

alarm_button = 0;
#2;

key = 4'd10;
#2;

//--------------------------------------
// TEST 8 : SHOW_TIME -> KEY_STORED
//---------------------------------

key = 4'd5;
@(posedge clk);
#0.1;


//-----------------------------------
//TEST 9 : KEY_STORED -> KEY_WAITED
//------------------------------------

key = 4'd10;
@(posedge clk);
#0.1;

//-------------------------------------
// TEST 10 : KEY_WAITED -> KEY_ENTRY
//-------------------------------------

key = 4'd9;
@(posedge clk);
#0.1;

//-------------------------------------
// TEST 11 : KEY_ENTRY -> SET_CURRENT_TIME
//---------------------------------------

time_button = 1;
@(posedge clk);
#0.1;

time_button = 0;
#2;

key = 4'd10;
alarm_button = 0;
time_button = 0;
#5;

//--------------------------------------------------
// TEST 12: KEY_WAITED -> SHOW TIME after 10 seconds
//--------------------------------------------------

reset = 1;
#5;
reset = 0;
#5;

key = 4'd1;
@(posedge clk); #0.1; // SHOW_TIME -> KEY_STORED


key = 4'd10;
@(posedge clk); #0.1;  // KEY_STORED -> KEY_WAITED

repeat(10)
begin
  one_second = 1;
  @(posedge clk); #0.1; 
  

  one_second = 0;
  @(posedge clk); #0.1;
  
end

#2;


//------------------------------------------------
// TEST 13: KEY_ENTRY -> SHOW_TIME
//-------------------------------------------------

reset = 1;
#5;
reset = 0;
#5;

key = 4'd2;
@(posedge clk); #0.1;  // SHOW_TIME -> KEY_STORED

key = 4'd10; 
@(posedge clk); #0.1; // KEY_STORED -> KEY_WAITED

key = 4'd3;
@(posedge clk); #0.1; // KEY_WAITED -> KEY_ENTRY

repeat(10) 
begin

  one_second = 1;
  @(posedge clk); #0.1;

  one_second = 0;
  @(posedge clk); #0.1;
end

#2;

$finish;


end
initial begin
    
    $dumpfile("aclk_controller.vcd");
    $dumpvars(0, aclk_controller_tb);
end

endmodule