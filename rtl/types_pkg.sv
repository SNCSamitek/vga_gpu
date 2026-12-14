package types_pkg;
    typedef struct packed {logic signed [15:0] x, y;} point_t;
    typedef struct packed {point_t a, b, c; logic [7:0] colour;} triangle_t;
endpackage