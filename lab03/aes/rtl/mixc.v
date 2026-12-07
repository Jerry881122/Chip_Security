module mixc(
   input      [31:0] ci, //column in
   output wire[31:0] co  //column out
   );
   wire [7:0]tmp0,tmp1,tmp2,tmp3,tmp10,tmp11,tmp12,tmp13,tmp20,tmp21,tmp22,tmp23,tmp30,tmp31,tmp32,tmp33;
   wire [7:0]num0,num1,num2,num3;
   assign {num0,num1,num2,num3} = ci;
   
	//calculate first number
		assign tmp0 = (num0[7]==1)?((num0<<1)^8'h1b):(num0<<1);   // 溢位要做處理, 0x1b 為 spec 規範 
		assign tmp1 = (num1[7]==1)?(((num1<<1)^8'h1b)^num1):((num1<<1)^num1);
		assign tmp2 = num2;
		assign tmp3 = num3;
		
		assign co[31:24] = tmp0^tmp1^tmp2^tmp3;
		
	//calculate second number
		assign tmp10 = num0;
		assign tmp11 = (num1[7]==1)?((num1<<1)^8'h1b):(num1<<1);
		assign tmp12 = (num2[7]==1)?(((num2<<1)^8'h1b)^num2):((num2<<1)^num2);
		assign tmp13 = num3;
		
		assign co[23:16] = tmp10^tmp11^tmp12^tmp13;
	//calculate third number
		assign tmp20 = num0;
		assign tmp21 = num1;
		assign tmp22 = (num2[7]==1)?((num2<<1)^8'h1b):(num2<<1);
		assign tmp23 = (num3[7]==1)?(((num3<<1)^8'h1b)^num3):((num3<<1)^num3);
   
		assign co[15:8] = tmp20^tmp21^tmp22^tmp23;
	//calculate forth number
		assign tmp30 = (num0[7]==1)?(((num0<<1)^8'h1b)^num0):((num0<<1)^num0);
		assign tmp31 = num1;
		assign tmp32 = num2;
		assign tmp33 = (num3[7]==1)?((num3<<1)^8'h1b):(num3<<1);
		
		assign co[7:0] = tmp30^tmp31^tmp32^tmp33;
		
endmodule
