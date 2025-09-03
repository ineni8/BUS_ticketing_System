module bus_ticketing_system(
  input clk,reset,stage_next,trip_toggle,reset_revenue,passenger_boarded,payment_done,cancel,
  input [1:0]arrival_stage,drop_stage,
  input [63:0]passenger_name,
  input [3:0]seat_chosen,
  output reg [639:0]seat_names,
  output reg [1:0]current_stage,
  output reg trip_state,door_sgnl,
  output reg [15:0]total_revenue,
  output reg [9:0]seat_occupied,
  output reg [9:0]kms,
  output reg [3:0]seat_no
 );
  reg block=0;
  reg [1:0]ticket_state;
  parameter idle=2'b00,payment=2'b01,approve=2'b10;
  //internal memory
  reg [1:0]seat_arrival[0:9];
  reg [1:0]seat_drop[0:9];
  reg [9:0]fare_mem[0:2][0:2];
  reg [9:0]stop_km[0:2][0:2];
  reg passenger_dropped=1'b0,door_pulse,passenger_dropped_reg;
  integer i,j;
  //initializing ticket price between stages
  initial
    begin
      total_revenue=16'd0;
      fare_mem[0][1]=10'd200;fare_mem[1][0]=10'd200;stop_km[0][1]=10'd100;stop_km[1][0]=10'd100;
      fare_mem[1][2]=10'd200;fare_mem[2][1]=10'd200;stop_km[1][2]=10'd59;stop_km[2][1]=10'd59;
      fare_mem[0][2]=10'd400;fare_mem[2][0]=10'd400;stop_km[0][2]=10'd159;stop_km[2][0]=10'd159;
    end
  always @(posedge clk or posedge reset) begin
  if (reset) begin
    door_sgnl <= 0;
    door_pulse <= 0;
    passenger_dropped<=0;
  end else begin
    if (door_pulse || passenger_dropped) begin
      door_sgnl <= 1;
      door_pulse <= 0;
      passenger_dropped<=0;//Clear the pulse after 1 cycle
    end else begin
      door_sgnl <= 0;//Otherwise keep door closed
    end
  end
end
  //reset logic
  always @(posedge clk or posedge reset)begin
    if(reset) begin
      current_stage<=2'd0;//starting at vijayavada
      trip_state<=1'b0;//going trip (vijayavada->kakinada)
      ticket_state<=idle;
      //clear all seat allocations
      for(i=0;i<10;i=i+1) begin
        seat_occupied[i]<=1'b0;
        seat_arrival[i]<=2'd0;
        seat_drop[i]<=2'd0; 
        seat_names[i*64+:64]<=64'd32;
      end
    end
  end
  //trip fsm->handle trip direction change
  always @(posedge clk)begin
    if(trip_toggle)begin
      trip_state<=~trip_state;
      for(i=0;i<10;i=i+1)begin
          seat_occupied[i]<=1'b0;
          seat_arrival[i]<=2'd0;
          seat_drop[i]<=2'd0;
        seat_names[i*64+:64]<=64'd32;//clear all names
            end
        end
    if(reset_revenue)begin
            total_revenue<=16'd0;
        end
    end
  //it used to approving ticket to the passenger
  always @(posedge clk)begin
    case(ticket_state)
      idle:ticket_state<=(passenger_boarded)?payment:idle;
      payment:ticket_state<=(payment_done)?approve:(cancel)?idle:payment;
      approve:ticket_state<=idle;
      default:ticket_state<=idle;
    endcase
  end
  //stage fsm Handling Passenger drop off when reaching their stop
 always @(posedge clk) begin
    if(stage_next && !block)begin
      block=1;
    end
    if(block) 
      begin
        if(!trip_state && current_stage<2)
            current_stage<=current_stage+1;
        else if(trip_state && current_stage>0)
            current_stage<=current_stage-1;
      end
      //remove passenger when reaching their drop stage
  end
  always @(posedge clk)begin
    for(i=0;i<10;i=i+1)
          begin
            block=0;
            if(seat_occupied[i] && seat_drop[i]==current_stage) 
            begin
              passenger_dropped<=1'b1;
                seat_occupied[i]<=1'b0;
                seat_arrival[i]<=2'd0;
                seat_drop[i]<=2'd0;
              seat_names[i*64+:64]<=64'd32;
            end
          end
  end
  always @(posedge clk)begin
   if(ticket_state==approve)begin
    //allocating passenger seat correctly
        for(i=0;i<10;i=i+1)begin
          if(!seat_occupied[i] && seat_chosen==i)begin
            seat_occupied[i]<=1'b1;
            seat_arrival[i]<=arrival_stage;
            seat_drop[i]<=drop_stage;
            seat_names[i*64+:64]<=passenger_name;
            total_revenue<=total_revenue+fare_mem[arrival_stage][drop_stage];
            kms<=stop_km[arrival_stage][drop_stage];
            seat_no<=seat_chosen;
            door_pulse<=1'b1;
            break;
          end
        end
    end
//     else
//       door_pulse=1'b0;
  end
endmodule
