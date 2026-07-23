module control_slave (iClk, iReset_n, iChipselect_n, iWrite, iRead, iMW_done, iAddress, iWritedata,
						oStart, oReaddata, oRM_startaddress, oWM_startaddress, oLength);

input				iClk;				
input				iReset_n;		
input				iChipselect_n;		
input				iWrite;				
input				iRead;				
input				iMW_done;			
input		[2:0]	iAddress;			
input		[31:0]	iWritedata; 		
							
						
output reg	[31:0]	oRM_startaddress; 	
output reg	[31:0]	oWM_startaddress; 	
output reg	[31:0]	oLength;			
reg		[31:0]	control, status;
reg     [1:0] 	state;
reg  enable;
output reg			oStart;				
output reg	[31:0]	oReaddata; 			

wire			GO, WORD, HW, BYTE,	DONE, BUSY;

assign {GO, WORD, HW, BYTE} = control[3:0]; 
assign {BUSY, DONE} = status[1:0]; 


always @ (posedge iClk)
begin
	if (~iReset_n) 
	begin
		oRM_startaddress		<= 32'h0;
		oWM_startaddress		<= 32'h0;
		oLength					<= 32'h0;
		control					<= 32'h0;
		oReaddata				<= 32'h0;					
	end
	
	else if (DONE)
		control 				<= 32'h0;
		
	else if (~iChipselect_n)
	begin
		if (iWrite & ~BUSY)  
			case (iAddress)
				3'h0: oRM_startaddress 		<= iWritedata; 
				3'h1: oWM_startaddress		<= iWritedata; 
				3'h2: oLength			  	<= iWritedata; 
				3'h3: control 	  			<= iWritedata;
			endcase
		
		else if (iRead) 
			case (iAddress)
				3'h7: oReaddata 			<= status;		
			endcase
	end 		
end

always @ (posedge iClk)
begin
	if (~iReset_n) 
	begin
		status 			<= 32'h0;
		oStart			<= 1'b0;
		state 			<= 2'h0;
		enable 			<= 1'b0;
	end
	
	else
		case (state)
			2'h0: begin
				if (GO && ~enable) 
				begin
					status 		<= 32'h2;
					oStart 		<= 1'b1;				
					state 		<= 2'h1;
				end
			end
			2'h1: begin
				oStart			 <= 1'b0;
				enable 			<= 1'b1;
				if (iMW_done) 
				begin
					status 		<= 32'h1;
					state 		<= 2'h2;
				end
			end
				
			2'h2: begin
				status 			<= 32'h0;
				state 			<= 2'h0;
			end
		endcase
end

endmodule
