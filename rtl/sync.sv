module sync(
    input logic clk, rst,
    output logic[9:0] hcount, vcount,
    output logic hsync, vsync
);
assign led = 1;
//clock divider
logic pix_en;
logic[1:0] slower;

always_ff @(posedge clk or posedge rst) begin
	if(rst) slower <= '0;
	else slower <= slower + 1;
end
assign pix_en = (slower == 2'b11);

//hsync/vsync + counts
always_comb begin
	hsync = !(hcount >= 656 && hcount < 752);
	vsync = !(vcount >= 490 && vcount < 492);
end

always_ff @(posedge clk or posedge rst) begin
	if(rst == 1) begin hcount <= 0; vcount <= 0; end
	else if(pix_en) begin
		if(hcount < 799) hcount <= hcount + 1;
		else begin
			hcount <= 0;
			if(vcount < 524) vcount <= vcount + 1;
			else vcount <= 0;
		end
	end
end

endmodule