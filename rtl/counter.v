`timescale 1ms/1us

module counter (

    input clk,
    input reset,
    input one_second,
 
 // Control signal for setting current time
    input load_new_c,
    
    input [3:0] new_current_ms_hr,
    input [3:0] new_current_ls_hr,
    input [3:0] new_current_ms_min,
    input [3:0] new_current_ls_min,


    output reg [5:0] seconds,
    output reg [5:0] minutes,
    output reg [4:0] hours
);

always @(posedge clk or posedge reset) 
begin
     
     if (reset) 
     begin
       seconds <= 6'd0;
       minutes <= 6'd0;
       hours   <= 5'd0;
     end

    else if (load_new_c) 
    begin
      
    seconds <= 6'd0;

    minutes <= (new_current_ms_min * 5'd10) + new_current_ls_min;
    
    hours <= (new_current_ms_hr * 5'd10) + new_current_ls_hr;
    
    end 
    
     else
     begin
         
        if (one_second)
        begin

          if(seconds == 6'd59)
          begin
              seconds <= 6'd0;

              if(minutes == 6'd59)
              begin
                  minutes <= 6'd0;

                  if(hours == 5'd23)
                  begin
                      hours <= 5'd0;
                  end 
                  else
                  begin
                      hours <= hours + 1'd1;
                  end

              end  
                  else
                  begin
                      minutes <= minutes + 1'd1;
                  end
                  
          end  
                  else
                  begin
                      seconds <= seconds + 6'd1;
                  end

        end

    end

end


endmodule
