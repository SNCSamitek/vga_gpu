module vga_display(
	input logic clk, rst,
	output logic hsync, vsync,
	output logic[5:0] red, green, blue
);

triangle_t trig = '0;
always_ff @(posedge clk) if(trig_done) trig <= i_trig;

logic[15:0] hcount, vcount;

logic pix_en;
logic[2:0] slower;

//assuming 100MHz fpga clock
always_ff @(posedge clk) slower <= slower + 1;
assign pix_en = (slower == 2'b11);


always_comb begin
	hsync = ~if(hcount >= 656 && hcount < 752);
	vsync = ~if(vcount >= 490 && vcount < 492);
end

always_ff @(posedge vga_clk or negedge rst) begin
	if(rst == 1) begin 
		hcount <= 0; vcount <= 0;
	end
	else if(pix_en) begin
		if(hcount < 800) hcount <= hcount + 1;
		else begin
			hcount <= 0;
			if(vcount < 525) vcount <= vcount + 1;
			else vcount <= 0;
		end
	end
end

endmodule
