module bfm_xmit#(
   parameter NAME = "XMIT"
   )(
   output            tx_busy ,
   output            n_tx_pause,
   output            key_ld_p,
   output reg[127:0] key     ,
   output            din_vld ,
   output reg[127:0] din     ,
   input             din_rdy ,
   input             clk     ,
   input             rst_n
   );
   
   
   ////////////////////////////
   //DECLARITION
   ////////////////////////////
   integer     cfg_pause_rate;//din_vld pause rate 0~100;
   
   reg[127:0]  key_vector;
   reg[127:0]  din_vector[];
   integer     din_num;//number of din to send

   reg         start_p;
   reg         pause;
   reg         resume_p;
   integer     st_cnt;
   integer     din_cnt;
   wire[31:0]  n_din_cnt;
   wire        din_done;

   reg [1:0]   state;
   reg [1:0]   n_state;
   parameter   IDLE    = 2'd0; 
   parameter   KEY_P   = 2'd1;
   parameter   DIN_L   = 2'd2;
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

   task set_din_num;
      input integer     num;
      begin
         din_num = num;
         din_vector = new[din_num];
         $display($time,,"[%s] setup din_num = %0d",NAME,din_num);
      end
   endtask

   task set_din_vector;
      input    integer   i;
      input    [127:0]   din_i;
      begin
         din_vector[i] = din_i;
         $display($time,,"[%s] setup din_vector[%0d] = %32h",NAME,i,din_vector[i]);
      end
   endtask

   task set_key_vector;
      input    [127:0]   key_i;
      begin
         key_vector = key_i;
         $display($time,,"[%s] setup key_vector = %32h",NAME,key_vector);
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
         IDLE     :  if(start_p)       n_state = KEY_P  ;
         //----------------------------------------------
         KEY_P    :  if(pause)         n_state = PAUSE_L;
                     else              n_state = DIN_L  ;
         //----------------------------------------------
         DIN_L    :  if(din_rdy)       
                        if(din_done)   n_state = IDLE   ;
                        else if(pause) n_state = PAUSE_L;
         //----------------------------------------------
         PAUSE_L  :  if(resume_p)      n_state = DIN_L  ;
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
      if(!rst_n)                    din_cnt <= 0;
      else                          din_cnt <= n_din_cnt;
   end 
   assign n_din_cnt = (state==IDLE)?      0:
                      (din_vld&&din_rdy)? din_cnt +1:
                                          din_cnt;
   assign din_done = (din_cnt==din_num-1);

   ////////////////////////////
   //IO
   ////////////////////////////
   assign tx_busy    = (  state != IDLE   );
   assign n_tx_pause = (n_state == PAUSE_L);
   assign key_ld_p   = (  state == KEY_P  );
   assign din_vld    = (  state == DIN_L  );
   
   always@(posedge clk or negedge rst_n)begin
      if(!rst_n)              key <= 128'bx;
      else if(n_state!=KEY_P) key <= 128'bx;
      else if(n_state==KEY_P) key <= key_vector;
   end 
   
   reg din_fst_done;
   always@(posedge clk or negedge rst_n)begin
      if(!rst_n)                 din_fst_done <= 1'b0;
      else if(din_vld&&din_rdy)  din_fst_done <= 1'b1;
      else if(state==IDLE)       din_fst_done <= 1'b0;
   end 
   always@(posedge clk or negedge rst_n)begin
      if(!rst_n)                    din <= 128'bx;
      else if(n_state!=DIN_L)       din <= 128'bx;
      else if(n_state==DIN_L)       din <= din_vector[n_din_cnt];
   end 


endmodule
