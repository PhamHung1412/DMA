module FIFO(iClk, iReset_n, FF_empty, FF_almostfull, FF_data, FF_q , FF_readrequest, FF_writerequest);
input iClk, iReset_n, FF_readrequest, FF_writerequest;
output FF_empty, FF_almostfull;
input [31:0] FF_data;
output [31:0] FF_q;

reg [31:0] buffer [256:0]; 
reg [7:0] pos_read, pos_write; 
wire fifo_rd, fifo_wr; 
wire compare, equal; 
assign FF_q = buffer[pos_read]; 
assign fifo_wr = (~FF_almostfull) & FF_writerequest; 
assign fifo_rd = (~FF_empty & FF_readrequest); 

always @ (posedge iClk)
begin
if(~iReset_n)
			pos_write <= 8'b00000000;
	if(fifo_wr)
	begin
		buffer[pos_write] <= FF_data;
		pos_write <= pos_write + 1;
	end
	else
		pos_write <= pos_write;
end

always @ (posedge iClk)
	begin
	if(~iReset_n)
			pos_read <= 8'b00000000;
	else if(fifo_rd)
			pos_read <= pos_read + 1;
		else 
			pos_read <= pos_read;
	end
//---------------------------------------
assign compare = pos_write[7] ^ pos_read[7];  
assign equal = (pos_write[6:0] - pos_read[6:0]) ? 0:1;   
assign FF_almostfull =  compare & equal; 
assign FF_empty =  ~compare & equal; 
endmodule









