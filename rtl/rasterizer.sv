typedef struct packed{logic signed[15:0] x, y;} point_t;
typedef struct packed{logic[5:0] red, green, blue;} colour_t;
typedef struct packed{point_t a, b, c; colour_t colour;} triangle_t;

module rasterizer(
    input logic[15:0] vcount, hcount,
    input logic clk,
    input triangle_t trig,
    output colour_t vga_colour
);

logic signed[2:0][35:0] w;
logic signed[35:0] d;

point_t p;

logic[2:0] same;
logic beamInTriangle;

always_ff @(posedge clk) begin
    d <= (trig.b.y - trig.c.y) * (trig.a.x - trig.c.x) + (trig.c.x - trig.b.x) * (trig.a.y - trig.c.y);
    w[0] <= (trig.b.y - trig.c.y) * (p.x - trig.c.x) + (trig.c.x - trig.b.x) * (p.y - trig.c.y);
    w[1] <= (trig.c.y - trig.a.y) * (p.x - trig.c.x) + (trig.a.x - trig.c.x) * (p.y - trig.c.y);
    w[2] <= (trig.a.y - trig.b.y) * (p.x - trig.a.x) + (trig.b.x - trig.a.x) * (p.y - trig.a.y);
end

always_comb begin
    p = '{x: hcount, y: vcount};
    for(int i = 0; i < 3; i++) same[i] = ~(d[35] ^ w[i][35]);
    beamInTriangle = &same;

    if(beamInTriangle) vga_colour = trig.colour;
    else vga_colour = '0;
end


endmodule