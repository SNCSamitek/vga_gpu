module vga_test(
	input logic clk, rst,
	output logic hsync, vsync, led,
	output logic[3:0] red, green, blue
);

assign led = 1;

//vga_beam + hsync/vsync
logic[9:0] hcount, vcount;
sync sync_one(
	.clk(clk), .rst(rst), 
	.hcount(hcount), .vcount(vcount), .hsync(hsync), .vsync(vsync)
);

always_comb begin
	if(hcount < 640 && vcount < 480) begin
    	if(hcount < 213) begin red = '0; green = '0; blue = 15; end
    	else if (hcount < 426) begin red = 15; green = 15; blue = 15; end
    	else begin red = 15; green = '0; blue = '0; end
	end else begin
		red = '0; green = '0; blue = '0;
	end
end
endmodule