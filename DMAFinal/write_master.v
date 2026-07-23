module write_master ( iClk, iReset_n, iStart, iWM_startaddress, iLength, iWM_waitrequest, iFF_empty, iFF_q, 
						oFF_readrequest, oWM_done, oWM_write, oWM_writeaddress, oWM_writedata);

input				iClk; 			
input				iReset_n; 			
input				iStart;															
input		[31:0]	iWM_startaddress;	
input		[31:0]	iLength;			
input				iWM_waitrequest;	
input				iFF_empty;			
input		[31:0]	iFF_q;			

output				oFF_readrequest;  	
output reg			oWM_done;			
output reg			oWM_write;			
output reg	[31:0]	oWM_writeaddress;	
output reg	[31:0]	oWM_writedata;		
				
				
		
reg		[1:0]	state;
reg		[31:0]	WM_lastwriteaddress;

wire 			oFF_readrequest;

assign oFF_readrequest = (~iReset_n) ? 1'b0 : (~iFF_empty && ~|state); 

always @ (posedge iClk)				
begin
	if (~iReset_n)
	begin
		state 				<= 2'h0;
		oWM_write			<= 1'b0;
		oWM_done			<= 1'b0;
		oWM_writedata		<= 32'h0;
		oWM_writeaddress	<= 32'h0;
		WM_lastwriteaddress	<= 32'h0;
	end
	
	else
	begin
		if (iStart)
		begin
			oWM_writeaddress 	<= iWM_startaddress; 
			WM_lastwriteaddress	<= iWM_startaddress + iLength;  
		end
			
		else if (~iFF_empty || |state)		
			case (state)
				2'h0: 
				begin 
					state 		<= 2'h1;
					oWM_write 		<= 1'b1; 
					oWM_writedata 	<= iFF_q;
				end
				2'h1: 
				begin
					if (WM_lastwriteaddress == (oWM_writeaddress + 4) )
						begin
							state <= 2'h2;
							oWM_done <= 1'b1;
						end
					if (~iWM_waitrequest) 
						begin
							oWM_writeaddress <= oWM_writeaddress + 3'h4; 
							oWM_write 	<= 1'b0;
							state <= 2'h0;
						end
				end
				2'h2: begin
					oWM_done	<= 1'b0; 
					state 		<= 2'h0;
				end
				
			endcase
	end
end
endmodule
