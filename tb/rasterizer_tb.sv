module rasterizer_tb();
logic clk, beamInTriangle;
triangle_t i_trig;
logic [9:0] h_address, v_address;

rasterizer test_rasterizer(
    .clk(clk), .i_trig(i_trig), 
    .h_address(h_address), .v_address(v_address),
    .beamInTriangle(beamInTriangle)
);

always #5 clk = ~clk;

initial begin
    clk = 0; 

    i_trig.a.x = '0; i_trig.a.y = '0;
    i_trig.b.x = 'd240; i_trig.b.y = '0;
    i_trig.c.x = '0; i_trig.c.y = 'd240;
    i_trig.colour = 'h0A;
    #40;

    for(int i = 0; i < 307200; i++) #20;
    $finish;
end
endmodule