module bfm_chkr#(
   parameter NAME = "CHKR"
   )(
   
   input             key_ld_p,
   input     [127:0] key     ,
   input             din_vld ,
   input     [127:0] din     ,
   input             din_rdy ,
   input             dout_vld,
   input     [127:0] dout    ,
   input             dout_rdy,
   input             clk     ,
   input             rst_n
   );


   ////////////////////////////
   //DECLARITION
   ////////////////////////////
   reg        cfg_fl_hltsim_en;
   reg [31:0] cnt_ps;//verify data correctness: pass counter
   reg [31:0] cnt_fl;//verify data correctness: fail counter

   reg[127:0]  key_vector;
   reg[127:0]  din_vector[];
   reg[127:0]  dout_vector[];
   integer     din_num;
   integer     dout_num;
   

   integer     din_cnt;
   integer     dout_cnt;

   ////////////////////////////
   //TASK: SETUP CONFIGURATION
   ////////////////////////////
   //fail case to stop simulation
   task setcfg_fail_stopsim;
      input             enable;
      begin
         cfg_fl_hltsim_en = enable;
         $display($time,,"[%s] setup cfg_fl_hltsim_en = %1b ",NAME,enable);
      end
   endtask
   //return pass count
   task get_pass_cnt;
      output reg [31:0] ps_cnt;
      begin
         ps_cnt = cnt_ps;
         $display($time,,"[%s] get back cnt_ps = %1d ",NAME,cnt_ps);
      end
   endtask
   //return fail count
   task get_fail_cnt;
      output reg [31:0] fl_cnt;
      begin
         fl_cnt = cnt_fl;
         $display($time,,"[%s] get back cnt_fl = %1d ",NAME,cnt_fl);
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

   task set_dout_num;
      input integer     num;
      begin
         dout_num = num;
         dout_vector = new[dout_num];
         $display($time,,"[%s] setup dout_num = %0d",NAME,dout_num);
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

   task set_dout_vector;
      input    integer   i;
      input    [127:0]   dout_i;
      begin
         dout_vector[i] = dout_i;
         $display($time,,"[%s] setup dout_vector[%0d] = %32h",NAME,i,dout_vector[i]);
      end
   endtask

   task set_key_vector;
      input    [127:0]   key_i;
      begin
         key_vector = key_i;
         $display($time,,"[%s] setup key_vector = %32h",NAME,key_vector);
      end
   endtask

   ////////////////////////////
   //check reset
   ////////////////////////////
   initial begin
      @(posedge rst_n);
      if(key_ld_p === 1'bx)begin $display($time,,"[%s] FAILED key_ld_p has unknown",NAME); #10; $finish; end 
      if(din_vld  === 1'bx)begin $display($time,,"[%s] FAILED din_vld  has unknown",NAME); #10; $finish; end 
      if(din_rdy  === 1'bx)begin $display($time,,"[%s] FAILED din_rdy  has unknown",NAME); #10; $finish; end 
      if(dout_vld === 1'bx)begin $display($time,,"[%s] FAILED dout_vld has unknown",NAME); #10; $finish; end 
      if(dout_rdy === 1'bx)begin $display($time,,"[%s] FAILED dout_rdy has unknown",NAME); #10; $finish; end 

      if(key_ld_p === 1'bz)begin $display($time,,"[%s] FAILED key_ld_p has high-z",NAME); #10; $finish; end 
      if(din_vld  === 1'bz)begin $display($time,,"[%s] FAILED din_vld  has high-z",NAME); #10; $finish; end 
      if(din_rdy  === 1'bz)begin $display($time,,"[%s] FAILED din_rdy  has high-z",NAME); #10; $finish; end 
      if(dout_vld === 1'bz)begin $display($time,,"[%s] FAILED dout_vld has high-z",NAME); #10; $finish; end 
      if(dout_rdy === 1'bz)begin $display($time,,"[%s] FAILED dout_rdy has high-z",NAME); #10; $finish; end 
   end 


   ////////////////////////////
   //Process Loop
   ////////////////////////////

   initial begin
      //init value
      cfg_fl_hltsim_en = 0;
      cnt_ps           = 0;
      cnt_fl           = 0;
   end 

   //ckeck key value
   always@(posedge clk or negedge rst_n)begin
      if(key_ld_p)begin
         $display($time,,"[%s] get key:    %32h",NAME, key );
         if(^key === 1'bx)begin
            $display($time,,"[%s] FAILED, key has unknown",NAME);
            $finish;
         end 
         else if( key !== key_vector)begin
            $display($time,,"[%s] FAILED, key error",NAME);
            $display($time,,"[%s] key should be %32h",NAME, key_vector);
            $finish;
         end 
      end 
   end 

   //check din value
   always@(posedge clk or negedge rst_n)begin
      if(key_ld_p)begin
         din_cnt <= 0;
      end 
      else if(din_vld && din_rdy)begin
         $display($time,,"[%s] get din [%0d]:    %32h",NAME,din_cnt, din );
         din_cnt <= din_cnt +1;
         if(^din === 1'bx)begin
            $display($time,,"[%s] FAILED, din has unknown",NAME );
            $finish;
         end 
         else if( din !== din_vector[din_cnt])begin
            $display($time,,"[%s] FAILED, din error",NAME);
            $display($time,,"[%s] din should be %32h",NAME, din_vector[din_cnt]);
            $finish;
         end 
      end 
   end 

   //check dout value
   always@(posedge clk or negedge rst_n)begin
      if(key_ld_p)begin
         dout_cnt <= 0;
      end 
      else if(dout_vld && dout_rdy)begin
         $write($time,,"[%s] get dout[%0d]:        %32h",NAME,dout_cnt, dout);
         dout_cnt <= dout_cnt +1;
         if(^dout === 1'bx)begin
            $display("");
            $display($time,,"[%s] FAILED, dout has unknown ",NAME);
            @(posedge clk);
            @(posedge clk);
            $finish;
         end 
         else if(dout !== dout_vector[dout_cnt])begin
            cnt_fl <= cnt_fl +1;
            $display(" FAIL !!!");
            $display($time,,"[%s] dout should be %32h",NAME, dout_vector[dout_cnt]);
            if(cfg_fl_hltsim_en)begin
               @(posedge clk);
               @(posedge clk);
               $finish;
            end 
         end 
         else begin
            cnt_ps <= cnt_ps +1;
            $display(" P");
         end 
      end 
   end

endmodule
