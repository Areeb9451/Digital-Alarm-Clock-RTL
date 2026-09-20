`timescale 1ms/1us

module aclk_controller (
    input clk,
    input reset,
    input one_second,
    input alarm_button,
    input time_button,
    input [3:0] key,

    output reg reset_count,
    output reg load_new_c,
    output reg show_new_time,
    output reg show_a,
    output reg load_new_a,
    output reg shift
);


parameter SHOW_TIME  = 3'b000;
parameter SHOW_ALARM = 3'b001;
parameter KEY_STORED = 3'b010;
parameter KEY_WAITED = 3'b011;
parameter KEY_ENTRY  = 3'b100;
parameter SET_ALARM_TIME  = 3'b101;
parameter SET_CURRENT_TIME = 3'b110;





reg [2:0] state;
reg [2:0] next_state;

reg [3:0] timeout_count;


wire time_out;
assign time_out = (timeout_count == 4'd10); // Time_out becomes 1 when 10 seconds have elapsed.

always @(posedge clk or posedge reset)
begin

  if (reset)
     timeout_count <= 4'd0;

  else if (reset_count)
     timeout_count <= 4'd0;

  else if (one_second)
      timeout_count <= timeout_count + 1'd1;

end


always @(posedge clk or posedge reset) 
begin
  
  if (reset)
    state <= SHOW_TIME;

  else
      state <= next_state;
end


//always @(*)--> Run this block whenever any signal used inside the block changes.
//This is normally used for combinational logic.


// Next-state Logic

always @(*) 
begin

next_state = state;

case(state)
     
     SHOW_TIME:
       begin
         
        if (alarm_button)
            next_state = SHOW_ALARM;
        
        else if (key != 4'd10)
            next_state = KEY_STORED;
        
        else
            next_state = SHOW_TIME;
// Here we use else if statement instead of if statements twice because we wnat to give priority to the alarm_button over key.
//(if both key and alarm_button is presseed then priority is given to alarm_button)
       end


       SHOW_ALARM:
       begin
          
          if(!alarm_button)
             next_state = SHOW_TIME;

           else
              next_state = SHOW_ALARM;   
       end



       KEY_STORED:
       begin
   
        if(key == 4'd10)
           next_state = KEY_WAITED;

        else 
           next_state = KEY_STORED; 
       
       end



       KEY_WAITED:
       begin

         if (time_out)
             next_state = SHOW_TIME;

         else if (key != 4'd10)
           next_state = KEY_ENTRY;

         else 
           next_state = KEY_WAITED;
       end

       KEY_ENTRY:

       begin
         
        if(time_out) 
           next_state = SHOW_TIME;

        else if (alarm_button)
           next_state = SET_ALARM_TIME;

        else if (time_button)
           next_state = SET_CURRENT_TIME;

        else 
           next_state = KEY_ENTRY;

       end


       SET_ALARM_TIME:
       begin

        next_state = SHOW_TIME;
       
       end

       SET_CURRENT_TIME:
       begin
         
         next_state = SHOW_TIME;

       end 

      default:
      
      begin
        next_state = SHOW_TIME;
      
      end
    endcase


end

//Note: The FSM determines: What sate we are in?.....THE Output Logic determines: What should hardware do in this state?
// OUTPUT LOGIC

always @(*) 
begin

   reset_count = 1'b0;
   load_new_c = 1'b0;
   show_new_time = 1'b0;
   show_a = 1'b0;
   load_new_a = 1'b0;
   shift = 1'b0;

   case(state)
       
      SHOW_TIME:
           begin
             // No such special control Signal
           end
      
      SHOW_ALARM:
           begin
             show_a = 1'b1;
           end

       KEY_STORED:
       begin
        if (key != 4'd10)
        shift = 1'b1;

      reset_count = 1'b1;
      show_new_time = 1'b1;
     end

      KEY_WAITED:
           begin
             // No shift while waiting for the next key
            show_new_time = 1'b1;

           end 

      KEY_ENTRY:
        begin
            if(key != 4'd10)
               shift = 1'b1;

            show_new_time = 1'b1;  // ----> Display current key-buffer contents
          
        end   

      SET_ALARM_TIME:
           begin

              load_new_a = 1'b1;
           
           end

      SET_CURRENT_TIME:
           begin
             
             load_new_c = 1'b1;
           
           end


       default:
          begin
            
            reset_count   = 1'b0;
            load_new_c    = 1'b0;
            show_new_time = 1'b0;
            show_a        = 1'b0;
            load_new_a    = 1'b0;
            shift         = 1'b0;
          
          end

   endcase
   
end


endmodule
