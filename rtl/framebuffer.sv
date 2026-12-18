module framebuffer #(
    parameter int WIDTH, parameter int HEIGHT
)
(
    input logic clk, done_rasterizing, beamInTriangle,
    input logic[9:0] vcount, hcount, v_address, h_address,
    input logic[7:0] command,
	input logic [3:0] colour,
    output logic[3:0] red, green, blue
);

localparam int frameBufferDepth = WIDTH*HEIGHT;
localparam int paletteWidth = 4;

//framebuffer
logic[19:0] frame_write, frame_read;
logic[paletteWidth-1:0] vga_colour;
logic front = 0;

logic is_swap, prev_swap = 0, is_swapping = 0;
assign is_swap = (command == 8'h3A);

always_ff @(posedge clk) begin
	prev_swap <= is_swap;
	if((prev_swap ^ is_swap) & is_swap) is_swapping <= 1;
	if(is_swapping & done_rasterizing) begin
		if(vcount == HEIGHT-1 && hcount == WIDTH-1) begin
			front <= ~front;
			is_swapping <= 0;
		end
	end
 end

always_comb begin
	if(front) begin
		frame_read = vcount*WIDTH + hcount;
		frame_write = v_address*WIDTH + h_address + frameBufferDepth;
	end
	else begin
		frame_read = vcount*WIDTH + hcount + frameBufferDepth;
		frame_write = v_address*WIDTH + h_address;
	end
end

memory #(.DEPTH(frameBufferDepth*2), .WORD(paletteWidth)) frameBuffer(
	.clk(clk), .write_en(beamInTriangle & ~done_rasterizing), .in_data(colour), 
	.write_pointer(frame_write), .read_pointer(frame_read),
	.out_data(vga_colour)
);


logic visible;
always_ff @(posedge clk) visible <= ((hcount < WIDTH) & (vcount < HEIGHT));
always_comb begin
	if(visible) begin
		case(vga_colour)
			4'h0: begin red = 0;  green = 0;  blue = 0;  end
			4'h1: begin red = 5;  green = 5;  blue = 5;  end
			4'h2: begin red = 10; green = 10; blue = 10; end
			4'h3: begin red = 15; green = 15; blue = 15; end
			4'h4: begin red = 2;  green = 4;  blue = 13; end
			4'h5: begin red = 1;  green = 6;  blue = 1;  end
			4'h6: begin red = 8;  green = 4;  blue = 1;  end
			4'h7: begin red = 8;  green = 2;  blue = 12; end
			4'h8: begin red = 9;  green = 10; blue = 15; end
			4'h9: begin red = 8;  green = 12; blue = 7;  end
			4'hA: begin red = 14; green = 13; blue = 11; end
			4'hB: begin red = 10; green = 2;  blue = 2;  end
			4'hC: begin red = 2;  green = 13; blue = 13; end
			4'hD: begin red = 15; green = 14; blue = 3;  end
			4'hE: begin red = 15; green = 9;  blue = 3;  end
			4'hF: begin red = 15; green = 12; blue = 15; end
			default begin red = '0; green = '0; blue = '0; end
		endcase
	end
	else begin red = '0; green = '0; blue = '0; end
end
endmodule