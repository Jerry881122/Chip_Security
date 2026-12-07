module aes(
   input              key_ld_p, //key load pulse
   input      [127:0] key     , //cipher key
   input              din_vld , //
   input      [127:0] din     , //data in
   output             reg din_rdy , //
   output             reg dout_vld, //
   output  reg   [127:0] dout    , //data out
   input              dout_rdy, //
   
   input              clk     ,
   input              rst_n     //active low asynchronous reset
   );
   
   
	//module mixc(input [31:0] ci,output wire[31:0] co);
	//module sbox(input  [7:0] bi,output reg [7:0]  bo);
	//module sftr(input[127:0] si,output   [127:0]  so);
	//module kexp(input key_ld_p,input [127:0]key,output reg rk_vld,output reg [127:0]rk,input rk_rdy,input clk,input rst_n);

	parameter [1:0]IDEL  		= 2'd0;
	parameter [1:0]READY   		= 2'd1;
	parameter [1:0]CAL			= 2'd2;
	parameter [1:0]FINISH		= 2'd3;
		

	reg [3:0]state;
	reg [3:0]next_state;
	reg [127:0]plain_text;
	reg [127:0]din_cal;
	reg rk_rdy;
	wire [127:0]rk;
	wire [127:0]dout_next;
	wire [7:0]bi_0,bi_1,bi_2,bi_3,bi_4,bi_5,bi_6,bi_7,bi_8,bi_9,bi_10,bi_11,bi_12,bi_13,bi_14,bi_15;
	wire [7:0]bo_0,bo_1,bo_2,bo_3,bo_4,bo_5,bo_6,bo_7,bo_8,bo_9,bo_10,bo_11,bo_12,bo_13,bo_14,bo_15;
	wire [31:0]ci_0,ci_1,ci_2,ci_3,co_0,co_1,co_2,co_3;
	wire [127:0]si;
	wire [127:0]so;
	wire [127:0]mix_out;
	
	kexp s1(.key_ld_p(key_ld_p),.key(key),
			.rk_vld(rk_vld),.rk(rk),.rk_rdy(rk_rdy),
			.clk(clk),.rst_n(rst_n));
	mixc z0(.ci(ci_0),.co(co_0));
	mixc z1(.ci(ci_1),.co(co_1));
	mixc z2(.ci(ci_2),.co(co_2));
	mixc z3(.ci(ci_3),.co(co_3));
	sftr x1(.si(si),.so(so));
	sbox y0(.bi(bi_0),.bo(bo_0));	sbox y1(.bi(bi_1),.bo(bo_1));	sbox y2(.bi(bi_2),.bo(bo_2));	sbox y3(.bi(bi_3),.bo(bo_3));
	sbox y4(.bi(bi_4),.bo(bo_4));	sbox y5(.bi(bi_5),.bo(bo_5));	sbox y6(.bi(bi_6),.bo(bo_6));	sbox y7(.bi(bi_7),.bo(bo_7));
	sbox y8(.bi(bi_8),.bo(bo_8));	sbox y9(.bi(bi_9),.bo(bo_9));	sbox y10(.bi(bi_10),.bo(bo_10));sbox y11(.bi(bi_11),.bo(bo_11));
	sbox y12(.bi(bi_12),.bo(bo_12));sbox y13(.bi(bi_13),.bo(bo_13));sbox y14(.bi(bi_14),.bo(bo_14));sbox y15(.bi(bi_15),.bo(bo_15));
	
	//counter (0~f)
	reg [3:0]count;
	always@(posedge clk,negedge rst_n)begin
		if(~rst_n)begin
			count <= 4'd0;
		end
		else begin
			if((state==READY||state==FINISH) && din_vld==1'b1)begin
				count <= 4'd0;
			end
			else if(state==CAL) begin
				if(dout_vld==1'b0)begin
					count <= count + 4'b1;
				end
				else begin
					count <= 4'd0;
				end
			end
			else begin
				count <= count;
			end
		end
	end
	
	//update each round
	always@(posedge clk,negedge rst_n)begin
		if(~rst_n)begin
			dout <= 128'b0;
		end
		else if(count>=4'd4 && count<=4'd14)begin
			dout <= dout_next;
		end
		else if(dout_rdy==1'b1&&dout_vld==1'b1)begin
			dout <= 128'b0;
		end
	end
	
	
	//combinational
	assign {bi_0 ,bi_1,bi_2,bi_3,bi_4,bi_5,bi_6,bi_7,bi_8,bi_9,bi_10,bi_11,bi_12,bi_13,bi_14,bi_15}=(count==4'd14)					?dout:
																									(count>=4'd5&&count<=4'd13)		?dout:
																																	128'b0;
	assign si=(count==4'd14)				?{bo_0 ,bo_1 ,bo_2 ,bo_3,bo_4 ,bo_5 ,bo_6 ,bo_7,bo_8 ,bo_9 ,bo_10,bo_11,bo_12,bo_13,bo_14,bo_15}:
			  (count>=4'd5&&count<=4'd13)	?{bo_0 ,bo_1 ,bo_2 ,bo_3,bo_4 ,bo_5 ,bo_6 ,bo_7,bo_8 ,bo_9 ,bo_10,bo_11,bo_12,bo_13,bo_14,bo_15}:
											128'b0;
	assign {ci_0,ci_1,ci_2,ci_3}=(count>=4'd5&&count<=4'd13)?so:128'b0;
	assign mix_out=(count>=4'd5&&count<=4'd13)?{co_0,co_1,co_2,co_3}:128'b0;
	assign dout_next=(count==4'd4)					?plain_text ^ rk:
					 (count>=4'd5 && count<=4'd13)	?mix_out ^ rk:
					(count==4'd14)					?so^rk:
													128'b0;
	/*
	always@*begin
		if(count==4'd4)begin
			dout_next = plain_text ^ rk;
		end
	end
	reg [127:0]mix_out;
	always@*begin
		if(count>=4'd5 && count<=4'd13)begin
			{bi_0 ,bi_1,bi_2,bi_3,bi_4,bi_5,bi_6,bi_7,bi_8,bi_9,bi_10,bi_11,bi_12,bi_13,bi_14,bi_15} = dout;
			si = {bo_0 ,bo_1 ,bo_2 ,bo_3,bo_4 ,bo_5 ,bo_6 ,bo_7,bo_8 ,bo_9 ,bo_10,bo_11,bo_12,bo_13,bo_14,bo_15};
			{ci_0,ci_1,ci_2,ci_3} = so;
			mix_out = {co_0,co_1,co_2,co_3};
			dout_next = mix_out ^ rk;
		end
		else if(count==4'd14)begin
			{bi_0 ,bi_1,bi_2,bi_3,bi_4,bi_5,bi_6,bi_7,bi_8,bi_9,bi_10,bi_11,bi_12,bi_13,bi_14,bi_15} = dout;
			si = {bo_0 ,bo_1 ,bo_2 ,bo_3,bo_4 ,bo_5 ,bo_6 ,bo_7,bo_8 ,bo_9 ,bo_10,bo_11,bo_12,bo_13,bo_14,bo_15};
			dout_next = so ^ rk;
		end
	end
	*/

	
	
	always@(posedge clk,negedge rst_n)begin
		if(~rst_n)begin
			dout_vld <= 1'b0;
		end
        else if(dout==128'b0)begin
            dout_vld <= 1'b0;
        end
		else if(dout_vld==1'b1 && dout_rdy==1'b1)begin
			dout_vld <= 1'b0;
		end
		else if(count==4'd14)begin
			dout_vld <= 1'b1;
		end
		else begin
			dout_vld <= dout_vld;
		end
	end
	
	
	always@(posedge clk , negedge rst_n)begin
		if(~rst_n)begin
			rk_rdy <= 1'b0;
		end
		else if(state==CAL)begin
			rk_rdy <= 1'b1;
			if(count==4'd14||dout_vld==1'b1)begin
				rk_rdy <= 1'b0;
			end
		end
		else begin
			rk_rdy <= 1'b0;
		end
	end
	
	always@(posedge clk)begin
			state <= next_state;
	end
	
	always@(*)begin
		next_state = state;
		case(state)
		IDEL  : if(key_ld_p==1'b1)begin
					next_state = READY;
				end
		READY :	if(din_vld==1'b1)begin
					next_state = CAL;
				end
		CAL   :	if(count==4'd14)begin
					next_state = FINISH;
				end
		FINISH:	if(din_vld==1'b1)begin
					next_state = CAL;
				end
				else if(key_ld_p==1'b1)begin
					next_state = READY;
				end
		default: 	next_state = IDEL;
		endcase
	end
	
    always@(posedge clk or negedge rst_n)begin
		if(~rst_n)begin
			plain_text <= 128'b0;
		end
		else if(din_rdy==1'b1&&(state==READY||state==FINISH))begin
			plain_text <= din;
		end 
		else begin
			plain_text <= plain_text;
		end
	end

	always@(*)begin
		case(state)
		IDEL 	: din_rdy = 1'b0;
		READY  	: din_rdy = 1'b1;
		CAL  	: din_rdy = 1'b0;
		FINISH  : din_rdy = 1'b1;
		endcase
	end
	

	
endmodule
