module bfm_rcvr#(
   parameter NAME = "RCVR"
   )(
   output            rx_busy ,
   output            n_rx_pause,
   input             dout_vld,
   output reg        dout_rdy,
   input             clk     ,
   input             rst_n
   );

   
   ////////////////////////////
   //DECLARITION
   ////////////////////////////
   integer     cfg_pause_rate;//dout_vld pause rate 0~100;
   
   integer     dout_num;//number of dout to send

   reg         start_p;
   reg         pause;
   reg         resume_p;
   integer     st_cnt;
   integer     dout_cnt;
   wire[31:0]  n_dout_cnt;
   wire        dout_done;

   reg [1:0]   state;
   reg [1:0]   n_state;
   parameter   IDLE    = 2'd0; 
   parameter   DOUT_L  = 2'd2;
   parameter   PAUSE_L = 2'd3;


   ////////////////////////////
   //TASK: SETUP CONFIGURATION
   ////////////////////////////
   task set_cfg_pause_rate;
      input integer     pause_rate;
      begin
         cfg_pause_rate = pause_rate;
         $display($time,,"[%s] setup cfg_pause_rate = %0d",NAME,cfg_pause_rate);
      end
   endtask

   task set_dout_num;
      input integer     num;
      begin
         dout_num = num;
         $display($time,,"[%s] setup dout_num = %0d",NAME,dout_num);
      end
   endtask
   
   always@(posedge clk or negedge rst_n)begin
      if(!rst_n)  start_p <= 1'b0;
   end 
   task start;
      @(posedge clk);
      start_p <= 1'b1;
      @(posedge clk);
      start_p <= 1'b0;
   endtask
   
   always@(posedge clk or negedge rst_n)begin
      if(!rst_n)  resume_p <= 1'b0;
   end 
   task resume;
      resume_p <= 1'b1;
      @(posedge clk);
      resume_p <= 1'b0;
   endtask
   

   
   ////////////////////////////
   //State Machine
   ////////////////////////////
   always@(posedge clk or negedge rst_n)begin
      if(!rst_n)  state <= IDLE;
      else        state <= n_state;
   end 
   always@*begin
      n_state = state;
      case(state)
         IDLE     :  if(start_p)
                        if(pause)         n_state = PAUSE_L;
                        else              n_state = DOUT_L ;
         //----------------------------------------------
         DOUT_L    :  if(dout_vld)       
                        if(dout_done)     n_state = IDLE   ;
                        else if(pause)    n_state = PAUSE_L;
         //----------------------------------------------
         PAUSE_L  :  if(resume_p)
                        if(!dout_vld)     n_state = DOUT_L ;
                        else if(dout_done)n_state = IDLE   ;
                        else if(!pause)   n_state = DOUT_L ;
       //default  :
      endcase 
   end 
   
   always@(posedge clk or negedge rst_n)begin
      if(!rst_n)                 st_cnt <= 0;
      else if(n_state != state)  st_cnt <= 0;
      else                       st_cnt <= st_cnt +1;
   end 

   always@(posedge clk or negedge rst_n)begin
      if(!rst_n)  pause <= 0;
      else        pause <= {($urandom%100) <  cfg_pause_rate};
   end 
   
   always@(posedge clk or negedge rst_n)begin
      if(!rst_n)                    dout_cnt <= 0;
      else                          dout_cnt <= n_dout_cnt;
   end 
   assign n_dout_cnt = (state==IDLE)? 0:
                       (dout_vld&&dout_rdy)? dout_cnt +1:
                                             dout_cnt;
   assign dout_done = (dout_cnt==dout_num-1);

   ////////////////////////////
   //IO
   ////////////////////////////
   assign rx_busy    = (  state != IDLE   );
   assign n_rx_pause = (n_state == PAUSE_L);
   assign dout_rdy   = (  state == DOUT_L )? 1'b1:
                       (  state == PAUSE_L)? resume_p:
                                             1'b0;
endmodule

