

import "DPI-C" function int evp_aes_ecb_clr(
   input  int    encrypt    ,//const int           encrypt    
   input  int    sizeof_key ,//const int           sizeof_key 
   input  int    sizeof_iv  ,//const int           sizeof_iv  
   input  int    sizeof_din ,//const int           sizeof_din 
   input  int    sizeof_dout,//const int           sizeof_dout
   input  byte   key [16]   ,//const unsigned char *key       
   input  byte   iv  [16]   ,//const unsigned char *iv        
   input  byte   din [16]   ,//const unsigned char *din       
   output byte   dout[16]    //      unsigned char *dout     
);


module testbench;
   //==============================
   // parameters
   //==============================
   `define XMIT BFM_TX
   `define RCVR BFM_RX
   `define CHKR BFM_CHKR
   
   
   `ifndef FL_STPSIM//fail case to stop simulation
   localparam FL_STPSIM = 0;
   `else
   localparam FL_STPSIM = `FL_STPSIM; 
   `endif
   
   localparam TEST_DIN_NUM    = 100;
   localparam TEST_REPEAT_NUM = 100;

   //==============================
   // signals
   //==============================
   event       reset_done;

   reg         rst_n;
   reg         clk;
   
   reg  [31:0] pass_cnt;
   reg  [31:0] fail_cnt;
   
   reg [127:0] test_key;
   reg [127:0] test_din;
   reg [127:0] test_dout;
   
   integer     time_out;

   wire         tx_busy ;
   wire         rx_busy ;
   wire         n_tx_pause;
   wire         n_rx_pause;

   wire         key_ld_p;
   wire [127:0] key     ;
   wire         din_vld ;
   wire [127:0] din     ;
   wire         din_rdy ;
   wire         dout_vld;
   wire [127:0] dout    ;
   wire         dout_rdy;
   
   reg          fst_din_sent;
   wire         n_fst_din_sent;
   always@(posedge clk or negedge rst_n)begin
      if(!rst_n)         fst_din_sent <= 1'b0;
      else               fst_din_sent <= n_fst_din_sent;
    //else if(key_ld_p)  fst_din_sent <= 1'b0;
    //else if(din_vld)   fst_din_sent <= 1'b1;
   end 
   assign n_fst_din_sent = (key_ld_p)? 1'b0:
                           (din_vld )? 1'b1:
                                       fst_din_sent;
   
   //==============================
   // task
   //==============================
   task delay_directly;
      input integer max_cycle;
      begin
         repeat($urandom%max_cycle)@(posedge clk);
      end
   endtask
   
   task tx_delay_until_dout;
      input integer max_cycle;
      begin
         while(!(dout_vld&&dout_rdy) && n_fst_din_sent)begin
            @(posedge clk);
         end 
         repeat($urandom%max_cycle)@(posedge clk);
      end 
   endtask

   task rx_delay_until_dout;
      input integer max_cycle;
      begin
         @(posedge clk);
         while(!(dout_vld))begin
            @(posedge clk);
         end 
         repeat($urandom%max_cycle)@(posedge clk);
      end 
   endtask



   //==============================
   // test pattern
   //==============================
   `include "../bfm/test_case/test_include.v"
   
   
   //==============================
   // bfm
   //==============================
   //TX
   bfm_xmit       BFM_TX
   (
      .tx_busy    (tx_busy ),
      .n_tx_pause (n_tx_pause),
      .key_ld_p   (key_ld_p),
      .key        (key     ),
      .din_vld    (din_vld ),
      .din        (din     ),
      .din_rdy    (din_rdy ),
      .clk        (clk     ),
      .rst_n      (rst_n   )
   );
   //RX
   bfm_rcvr       BFM_RX
   (
      .rx_busy    (rx_busy ),
      .n_rx_pause (n_rx_pause),
      .dout_vld   (dout_vld),
      .dout_rdy   (dout_rdy),
      .clk        (clk     ),
      .rst_n      (rst_n   )
   );
   //checker
   bfm_chkr       BFM_CHKR
   (
      .key_ld_p   (key_ld_p),
      .key        (key     ),
      .din_vld    (din_vld ),
      .din        (din     ),
      .din_rdy    (din_rdy ),
      .dout_vld   (dout_vld),
      .dout       (dout    ),
      .dout_rdy   (dout_rdy),
      .clk        (clk     ),
      .rst_n      (rst_n   ) 
   );
   //==============================
   // dut aes-128-enc
   //==============================
   aes            I_DUT
   (
      .key_ld_p   (key_ld_p),
      .key        (key     ),
      .din_vld    (din_vld ),
      .din        (din     ),
      .din_rdy    (din_rdy ),
      .dout_vld   (dout_vld),
      .dout       (dout    ),
      .dout_rdy   (dout_rdy),
      .clk        (clk     ),
      .rst_n      (rst_n   ) 
   );

   //==============================
   // reset
   //==============================
   initial begin
      #100;
      rst_n = 0;
      #10;
      rst_n = 1;
      ->reset_done;
   end
   //==============================
   // clock
   //==============================
   initial begin
      clk = 0;
      forever #5 clk = ~clk;
   end


   //==============================
   // timeout
   //==============================
   initial begin
      if(!$value$plusargs("time_out=%d",time_out))begin
         time_out = 4_00000;
      end
      repeat(time_out)begin
         #(1_000);//1us
      end   
      $display($time,,"FAILED, timeout...");
      $finish;
   end
   //==============================
   // dump
   //==============================
   initial begin
   `ifdef USE_FSDB
      if($test$plusargs("FSDB"))begin
         $fsdbDumpfile("wave.fsdb");
         $fsdbDumpvars();
      end
   `endif   
   `ifdef USE_VCD
      if($test$plusargs("VCD"))begin
         $dumpfile("wave.vcd");
         $dumpvars();
         //only dump one hierarchy from testbench top
         //$dumpvars(1,testbench);
         //$dumpvars(1,testbench.I_DUT);
         //$dumpvars(1,testbench.BFM_TX);
         //$dumpvars(1,testbench.BFM_RX);
         //$dumpvars(1,testbench.BFM_CHKR);
      end
   `endif   
   end


   //==============================
   // dpi function wrapper
   //==============================
   function void aes128enc_dpi(
      input      [127:0] rkey ,
      input      [127:0] rdin ,
      output reg [127:0] rdout
      );
      byte bkey [16];
      byte biv  [16];
      byte bdin [16];
      byte bdout[16];
      {>>8{bkey}}= rkey  ;
      {>>8{biv }}= 128'b0;
      {>>8{bdin}}= rdin  ;
      evp_aes_ecb_clr(1, 16, 16, 16, 16, bkey, biv, bdin, bdout);
      rdout = {>>8{bdout}};
   endfunction


endmodule
