//testbench for bus ticketing system
module bus_ticketing_system_tb;
    reg clk=0,reset=1,reset_revenue=0;
    reg stage_next=0,trip_toggle=0;
    reg [3:0]seat_chosen;
    reg passenger_boarded=0,payment_done=0,cancel=0;
    reg [1:0] arrival_stage=2'd0,drop_stage=2'd0;
    reg [63:0] passenger_name;
    wire [639:0] seat_names;
    wire [1:0] current_stage;
    wire trip_state,door_sgnl;
    wire [15:0] total_revenue;
    wire [9:0] seat_occupied;
    wire [9:0]kms;
    wire [3:0]seat_no;
    bus_ticketing_system dut(.clk(clk),.reset(reset),.reset_revenue(reset_revenue),.stage_next(stage_next),.trip_toggle(trip_toggle),.passenger_boarded(passenger_boarded),.payment_done(payment_done),.cancel(cancel),.arrival_stage(arrival_stage),.drop_stage(drop_stage),.passenger_name(passenger_name),.seat_names(seat_names),.current_stage(current_stage),.trip_state(trip_state),.total_revenue(total_revenue),.seat_occupied(seat_occupied),.seat_chosen(seat_chosen),.kms(kms),.seat_no(seat_no),.door_sgnl(door_sgnl));
    initial
      begin
        forever #5 clk=~clk;
      end
    //displaying seat status
    task display_seat_status;
        integer i,j;
        begin
          $display("current_stage=%0d",current_stage);
            $display("Current Seat Status:");
            for(i=0;i<10;i=i+1)begin
              $write("Seat %0d:%s",i,seat_names[i*64+:64]);
              $display("|Status:%s",(seat_occupied[i])? "Occupied":"Vacant");
            end
          $display("total rvenue:%0d\n",total_revenue);
        end
    endtask
    initial
      begin
        #10 reset=0;
        display_seat_status();
        $display("Door Signal = %b", door_sgnl);
        //passenger booking(prasad)
        passenger_name="prasad";
        seat_chosen=4'd4;
        arrival_stage=2'd0;//vijayawada
        drop_stage=2'd1;//rajahmundry
        passenger_boarded=1;#10;
        passenger_boarded=0;
        payment_done = 1;#10;
        payment_done = 0;
        $display("passenger=prasad-from vijayawada to rajahmundry.");#10;
        $display("kms:%0d seat no:%0d",kms,seat_no);#10;
        $display("Door Signal: %s\n",(door_sgnl)?"OPEN":"CLOSED");#10;
        display_seat_status();
        $display("Door Signal = %s",(door_sgnl)? "OPEN":"CLOSED");
        //passenger booking(varshini)
        passenger_name="varshini";
        seat_chosen=4'd7;
        arrival_stage=2'd0;//vijayawada
        drop_stage=2'd2;//kakinada
        passenger_boarded=1;#10;
        passenger_boarded=0;
        payment_done=1;#10;
        payment_done=0;
        $display("passenger=varshini-from vijayawada to kakinada");#10;
        $display("kms=%0d seat no:%0d",kms,seat_no);#10;
        $display("Door Signal: %s\n",(door_sgnl)? "OPEN":"CLOSED");#10;
        display_seat_status();
        $display("Door Signal=%s", (door_sgnl)? "OPEN":"CLOSED");
        stage_next=1;#10;
        stage_next=0;
        #20  $display("Door Signal=%s", (door_sgnl)? "OPEN":"CLOSED");#10;
        $display("prasad dropped at rajamundry");
        $display("Door Signal=%s", (door_sgnl)? "OPEN":"CLOSED");
        //passenger booking(kusuma)
        #10 passenger_name="kusuma";
        seat_chosen=4'd8;
        arrival_stage=2'd1;//rajahmundry
        drop_stage=2'd2;//kakinada
        passenger_boarded=1;#10;
        passenger_boarded=0;
        payment_done=1;#10;
        payment_done=0;
        $display("passenger=kusuma-from rajahmundry to kakinada");#10;
        $display("kms=%0d seat no:%0d",kms,seat_no);#10;
        $display("Door signal: %s\n",(door_sgnl)?"OPEN":"CLOSED");#10;
        display_seat_status();
        $display("Door signal: %s\n",(door_sgnl)?"OPEN":"CLOSED");
        stage_next=1;#10;
        stage_next=0;
        #20 $display("Door signal: %s\n",(door_sgnl)?"OPEN":"CLOSED");#10;
        $display("varshini and kusuma dropped at kakinada");
        $display("Door Signal=%s", (door_sgnl)? "OPEN":"CLOSED");
        display_seat_status();
        //toggle trip direction->return trip
        trip_toggle=1;#10; 
        trip_toggle=0;
        $display("bus started return trip->all passengers are cleared");
        display_seat_status();
        //resetting revenue
        reset_revenue=1;#10;
        reset_revenue=0;
        $display("revenue is resetted");
        display_seat_status();
        $finish;
    end
endmodule
