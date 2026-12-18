module vga_display import types_pkg::*;(
	input logic clk, rst, rx,
	output logic hsync, vsync,
	output logic[3:0] red, green, blue
);

localparam int WIDTH = 640;
localparam int HEIGHT = 480;

triangle_t trig;
logic[7:0] command;
logic is_new_trig;
vertex_out vertexBuffer(
	.clk(clk), .rst(rst), 
	.rx(rx), .out_trig(trig), .out_command(command), .is_valid(is_new_trig)
);

logic[9:0] h_address, v_address;
logic beamInTriangle, done_rasterizing;

logic start;
assign start = is_new_trig && (command != 8'h3A);

rasterizer rasterizer_one(
	.clk(clk), .trig(trig), .is_new_trig(start),
	.h_address(h_address), .v_address(v_address), 
	.beamInTriangle((beamInTriangle), .done_rasterizing(done_rasterizing))
);

//vga_beam + hsync/vsync
logic[9:0] hcount, vcount;
sync sync_one(
	.clk(clk), .rst(rst), 
	.hcount(hcount), .vcount(vcount), .hsync(hsync), .vsync(vsync)
);

framebuffer #(.WIDTH(WIDTH), .HEIGHT(HEIGHT)) framebuffer(
	.clk(clk), .done_rasterizing(done_rasterizing), .beamInTriangle(beamInTriangle),
	.hcount(hcount), .vcount(vcount),
	.h_address(h_address), .v_address(v_address),
	.command(command), .colour(trig.colour[3:0]),
	.red(red), .green(green), .blue(blue)
);

endmodule