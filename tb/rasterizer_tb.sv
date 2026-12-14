module rasterizer_tb import types_pkg::*;();
logic clk, beamInTriangle;
triangle_t trig;
logic [9:0] h_address, v_address;

rasterizer test_rasterizer(
    .clk(clk), .trig(trig), 
    .h_address(h_address), .v_address(v_address),
    .beamInTriangle(beamInTriangle)
);

always #5 clk = ~clk;

initial begin
    clk = 0; 

    trig.a.x = '0; trig.a.y = '0;
    trig.b.x = 'd240; trig.b.y = '0;
    trig.c.x = '0; trig.c.y = 'd240;
    trig.colour = 'h0A;
    #40;

    for(int i = 0; i < 307200; i++) #20;
    $finish;
end
endmodule