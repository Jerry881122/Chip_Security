initial begin
   if($test$plusargs("test_all_random"))begin
      #1;
      $display($time,,"===========================");
      $display($time,,"+test_all_random           ");
      $display($time,,"===========================");
      @(reset_done);
      
      
      
      $display("");
      `CHKR.setcfg_fail_stopsim(FL_STPSIM);
      
      //start the test
      for(int t=0 ; t<TEST_REPEAT_NUM ; t++ )begin
         $display("");
         $display("\t\ttest iteration %0d",t);
       
         //setup test vector
         $display();
         `XMIT.set_din_num(TEST_DIN_NUM);
         `CHKR.set_din_num(TEST_DIN_NUM);
         `RCVR.set_dout_num(TEST_DIN_NUM);
         `CHKR.set_dout_num(TEST_DIN_NUM);
         
         test_key = {$urandom,$urandom,$urandom,$urandom};
         `XMIT.set_key_vector(test_key);
         `CHKR.set_key_vector(test_key);
         for(int i=0 ; i<TEST_DIN_NUM ; i++ )begin
            test_din = {$urandom,$urandom,$urandom,$urandom};
            aes128enc_dpi(test_key, test_din, test_dout);
            `XMIT.set_din_vector(i,test_din);
            `CHKR.set_din_vector(i,test_din);
            `CHKR.set_dout_vector(i,test_dout);
         end 
      
         //setup pause rate
         $display("");
         `XMIT.set_cfg_pause_rate(66);
         `RCVR.set_cfg_pause_rate(66);

         //start
         $display();
         fork
            begin
               `XMIT.start();

               @(posedge clk);
               while(tx_busy)begin
                  if(n_tx_pause)begin
                     if($urandom%2) delay_directly(5);     //pause_rate /2
                     else           tx_delay_until_dout(5);//pause_rate /2
                     `XMIT.resume();
                  end 
                  else begin
                     @(posedge clk);
                  end 
               end 
            end 

            begin
               @(posedge clk);
               `RCVR.start();

               @(posedge clk);
               while(rx_busy)begin
                  if(n_rx_pause)begin
                     if($urandom%2) delay_directly(5);     //pause_rate /2
                     else           rx_delay_until_dout(5);//pause_rate /2
                     `RCVR.resume();
                  end 
                  else begin
                     @(posedge clk);
                  end 
               end 
            end 
         join
         
         @(posedge clk);
         @(posedge clk);
         @(posedge clk);
      end //test again
      
      
      //check the result
      $display();
      `CHKR.get_pass_cnt(pass_cnt);
      `CHKR.get_fail_cnt(fail_cnt);
      if(fail_cnt>0 || pass_cnt!=(TEST_DIN_NUM*TEST_REPEAT_NUM))begin
         $display();
         $display($time,,"===========================");
         $display($time,,"TEST is FAILED");
         $display($time,,"===========================");
         $display($time,,"  cnt_ps = %d (should be %0d)", pass_cnt, (TEST_DIN_NUM*TEST_REPEAT_NUM));
         $display($time,,"  cnt_fl = %d (should be 0)", fail_cnt);
         $display($time,,"===========================");
      end
      else begin
         $display();
         $display($time,,"===========================");
         $display($time,,"TEST is PASSED");
         $display($time,,"===========================");
      end

      #100;
      $display();
      $finish;
   end
end

