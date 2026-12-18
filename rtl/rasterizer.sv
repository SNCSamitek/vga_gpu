module rasterizer import types_pkg::*;
(
    input logic clk, is_new_trig,
    input triangle_t trig,

    output logic[9:0] h_address, v_address,
    output logic beamInTriangle, done_rasterizing
);

logic[9:0] xcount, ycount;

logic sweep_done;                        // goes to .done_sweeping(sweep_done)
initial done_rasterizing = 1;
always_ff @(posedge clk) done_rasterizing <= sweep_done;

sweeper sweeper(
    .trig(trig), .clk(clk), .is_new_trig(is_new_trig),
    .xcount(xcount), .ycount(ycount), .done_sweeping(sweep_done)
);


always_ff @(posedge clk) {h_address, v_address} <= {xcount, ycount};

//barycentric coords
logic signed[2:0][35:0] w;
logic signed[35:0] d;

point_t p;
assign p = '{x: xcount, y: ycount};
logic[2:0] same;

always_ff @(posedge clk) begin
    d <= (trig.b.y - trig.c.y) * (trig.a.x - trig.c.x) + (trig.c.x - trig.b.x) * (trig.a.y - trig.c.y);
    w[0] <= (trig.b.y - trig.c.y) * (p.x - trig.c.x) + (trig.c.x - trig.b.x) * (p.y - trig.c.y);
    w[1] <= (trig.c.y - trig.a.y) * (p.x - trig.c.x) + (trig.a.x - trig.c.x) * (p.y - trig.c.y);
    w[2] <= (trig.a.y - trig.b.y) * (p.x - trig.a.x) + (trig.b.x - trig.a.x) * (p.y - trig.a.y);
end

//send addresses n colour
always_comb begin
    for(int i = 0; i < 3; i++) same[i] = ~(d[35] ^ w[i][35]) | (w[i] == '0);
    beamInTriangle = &same;
end

endmodule