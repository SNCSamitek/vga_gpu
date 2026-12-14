module sweeper import types_pkg::*;
(
    input logic clk,
    input triangle_t trig,
    output logic[9:0] xcount = '0, ycount = '0
);

function automatic logic[9:0] maxOrMin3(
    input logic[9:0] a,b,c, input logic findMax
);
    logic[9:0] val; logic comp;
    comp = findMax ? (a > b) : (a < b); 
    val = comp ? a : b;

    comp = findMax ? (val > c): (val < c);
    return comp ? val : c;
endfunction

logic[9:0] X_MIN, X_MAX;
logic[8:0] Y_MIN, Y_MAX;
always_comb begin
    X_MIN = maxOrMin3(trig.a.x, trig.b.x, trig.c.x, 0);
    X_MAX = maxOrMin3(trig.a.x, trig.b.x, trig.c.x, 1);

    Y_MIN = maxOrMin3(trig.a.y, trig.b.y, trig.c.y, 0);
    Y_MAX = maxOrMin3(trig.a.y, trig.b.y, trig.c.y, 1);
end

always_ff @(posedge clk) begin
    xcount <= xcount + 1;
    if(xcount >= X_MAX) begin 
        xcount <= X_MIN; ycount <= ycount + 1; 
        if(ycount >= Y_MAX) ycount <= Y_MIN;
    end
end
endmodule