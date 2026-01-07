// Copyright © 2025 <Yuqin Wang>
// All Rights Reserved.
//
// This file was created by the author as part of a take-home interview
// assignment and is provided for evaluation purposes only.

module sub_sys # (parameter DIN_WIDTH = 8, parameter N = 4, parameter BUS_WIDTH = 2*DIN_WIDTH*N) (
input logic rst_n, 
input logic sys_clk, 
input logic sr_clk, 
input logic[7:0] M_minus_one, 
input logic signed [BUS_WIDTH-1:0] din, 
input logic wr_fifo, 
input logic rd_fifo, 
output logic in_fifo_full, 
output logic signed [BUS_WIDTH-1:0] dout, 
output logic out_fifo_empty 
); 
reg [7:0] M_cnt;
reg [7:0] M_reg;
reg [31:0] N_reg;
//no meaing, just for simulation not stuck
always @(posedge sys_clk or negedge rst_n)begin
	if(!rst_n) begin
            in_fifo_full<=0;
            M_cnt<=0;
            M_reg<=0;
            N_reg<=0;
	end else  begin
            in_fifo_full<=0;
	    N_reg<=M_cnt;
	    if(wr_fifo&&!in_fifo_full)begin
	        if(M_minus_one!=0)begin
                    M_reg<=M_minus_one;	
		    M_cnt<=0;
		end else
		    M_cnt++;
	    end
	    else begin
		if(rd_fifo && N_reg>=0)begin
		     N_reg--;
		end  
	    end
	end
end
assign out_fifo_empty=(N_reg==0);
endmodule
