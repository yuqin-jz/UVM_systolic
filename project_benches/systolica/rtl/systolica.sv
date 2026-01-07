// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

module systolic_array #(parameter DIN_WIDTH=8, parameter N = 4 ) (
input logic rst_n, 
input logic clk, 
input logic signed [2*DIN_WIDTH-1:0] c_din[0:N-1], 
input logic signed [DIN_WIDTH-1:0] a_din[0:N-1], 
input logic signed [DIN_WIDTH-1:0] b_din[0:N-1], 
input logic in_valid, 
output logic signed [2*DIN_WIDTH-1:0] c_dout[N-1:0], 
output logic out_valid 
); 
reg [31:0] M_cnt;
always @(posedge clk or negedge rst_n)begin
	if(!rst_n) M_cnt<=0;
	else if (M_cnt==2*N)begin
	    M_cnt<=0;
	end
	else if(in_valid||M_cnt!=0)
	    M_cnt++;
end
assign out_valid=(M_cnt==2*N)? 'b1:'b0;
endmodule
