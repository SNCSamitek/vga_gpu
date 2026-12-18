module vertex_out import types_pkg::*; (
    input logic clk, rst, rx,
    output logic[7:0] out_command,
    output triangle_t out_trig,
    output logic is_valid
);

localparam int vertexDepth = 14;
localparam int vertexWord = 8;

logic[7:0] uart_out, vertex_byte;
logic [$clog2(vertexDepth)-1:0] read_vertex_p, write_uart_p;
logic uart_done;

uart uart_one(
	.clk(clk), .rst(rst), .rx(rx), 
	.byte_out(uart_out), .is_valid(uart_done)
);

memory #(.DEPTH(vertexDepth), .WORD(vertexWord)) vertexBuffer(
	.clk(clk), .write_en(uart_done), .in_data(uart_out), 
	.read_pointer(read_vertex_p), .write_pointer(write_uart_p),
	.out_data(vertex_byte)
);

always_ff @(posedge clk or posedge rst) begin
    if(rst) write_uart_p <= '0;
    else begin
        if(uart_done) begin 
            if(write_uart_p == vertexDepth-1) write_uart_p <= 0;
            else write_uart_p <= write_uart_p + 1;
        end
    end
end

//reading to vertexBuffer
always_ff @(posedge clk or posedge rst) begin
    if(rst) read_vertex_p <= '0;
    else if(read_vertex_p != write_uart_p) begin
        if(read_vertex_p == vertexDepth-1) read_vertex_p <= 0;
        else read_vertex_p <= read_vertex_p + 1;
    end
end


typedef enum logic[3:0] {COMMAND, POINT_ONE_XL, POINT_ONE_XH, POINT_ONE_YL, POINT_ONE_YH,
    POINT_TWO_XL, POINT_TWO_XH, POINT_TWO_YL, POINT_TWO_YH,
    POINT_THREE_XL, POINT_THREE_XH, POINT_THREE_YL, POINT_THREE_YH, COLOUR} read_state_t;

read_state_t read_state;
assign read_state = read_state_t'(read_vertex_p[3:0]);

read_state_t state_aligned;
always_ff @(posedge clk) state_aligned <= read_state;

triangle_t trig;
logic[7:0] command;
always_ff @(posedge clk) begin
    case (state_aligned)
        COMMAND: command <= vertex_byte;

        POINT_ONE_XL:   trig.a.x[7:0]   <= vertex_byte;
        POINT_ONE_XH:   trig.a.x[15:8]  <= vertex_byte;
        POINT_ONE_YL:   trig.a.y[7:0]   <= vertex_byte;
        POINT_ONE_YH:   trig.a.y[15:8]  <= vertex_byte;

        POINT_TWO_XL:   trig.b.x[7:0]   <= vertex_byte;
        POINT_TWO_XH:   trig.b.x[15:8]  <= vertex_byte;
        POINT_TWO_YL:   trig.b.y[7:0]   <= vertex_byte;
        POINT_TWO_YH:   trig.b.y[15:8]  <= vertex_byte;

        POINT_THREE_XL: trig.c.x[7:0]   <= vertex_byte;
        POINT_THREE_XH: trig.c.x[15:8]  <= vertex_byte;
        POINT_THREE_YL: trig.c.y[7:0]   <= vertex_byte;
        POINT_THREE_YH: trig.c.y[15:8]  <= vertex_byte;

        COLOUR: trig.colour <= vertex_byte;

        default: ;
    endcase
end

logic last_byte, delay_read_done, read_done;
assign last_byte = (read_vertex_p == vertexDepth-1) && (read_vertex_p != write_uart_p);
always_ff @(posedge clk) 
    {is_valid, read_done, delay_read_done} <= {read_done, delay_read_done, last_byte};

always_ff @(posedge clk) if(read_done) {out_command, out_trig} <= {command, trig};
endmodule