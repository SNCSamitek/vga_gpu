module rasterizer_tb import types_pkg::*;();
logic clk, beamInTriangle, is_new_trig, done_rasterizing;
triangle_t trig;
logic [9:0] h_address, v_address;

rasterizer test_rasterizer(
    .clk(clk), .trig(trig), .is_new_trig(is_new_trig),
    .h_address(h_address), .v_address(v_address),
    .beamInTriangle(beamInTriangle), .done_rasterizing(done_rasterizing)
);

always #5 clk = ~clk;

initial begin
    clk = 0; 

    trig.a.x = '0; trig.a.y = '0;
    trig.b.x = 'd240; trig.b.y = '0;
    trig.c.x = '0; trig.c.y = 'd240;
    trig.colour = 'h0A;
    is_new_trig = 1;
    #40;

    $finish;
end
endmodule