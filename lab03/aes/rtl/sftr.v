module sftr(
   input      [127:0] si, //state in
   output     [127:0] so  //state out
   );
   

	//row 0
	assign so[127:120] = si[127:120];
	assign so[95:88]   = si[95:88];
	assign so[63:56]   = si[63:56];
	assign so[31:24]   = si[31:24];
	
	//row 1
	assign so[119:112] = si[87:80];
	assign so[87:80]   = si[55:48];
	assign so[55:48]   = si[23:16];
	assign so[23:16]   = si[119:112];
	
	//row 2
	assign so[111:104] = si[47:40];
	assign so[79:72]   = si[15:8];
	assign so[47:40]   = si[111:104];
	assign so[15:8]    = si[79:72];
	
	//row  3
	assign so[103:96]  = si[7:0];
	assign so[71:64]   = si[103:96];
	assign so[39:32]   = si[71:64];
	assign so[7:0]     = si[39:32];

endmodule
