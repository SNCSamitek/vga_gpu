module mem_dis(
    input logic clk, rst, rx, switch,
    output logic[7:0] mem_dis_out
);

localparam int DEPTH = 196;

//writing
logic[7:0] write_pointer, byte_uart;
logic uart_valid, mem_write;

//reading
logic[7:0] read_pointer, byte_disp;

memory mem_one(
    .clk(clk), .write_en(mem_write),
    .read_pointer(read_pointer), .write_pointer(write_pointer),
    .in_byte(byte_uart), .out_byte(byte_disp)
);

uart uart_one(
    .clk(clk), .rst(rst), .rx(rx), 
    .byte_out(byte_uart), .is_valid(uart_valid)
);

//writing
assign mem_write = uart_valid;

always_ff @(posedge clk or posedge rst) begin
    if(rst) write_pointer <= '0;
    else begin
        if(uart_valid) begin 
            if(write_pointer == DEPTH-1) write_pointer <= 0;
            else write_pointer <= write_pointer + 1;
        end
    end
end

//reading
logic switch_new;
always_ff @(posedge clk) switch_new <= switch;

always_ff @(posedge clk or posedge rst) begin
    if(rst) read_pointer <= '0;
    else if((switch_new ^ switch) && switch) begin
        if(read_pointer == DEPTH-1) read_pointer <= 0;
        else read_pointer <= read_pointer + 1;
    end
end

assign mem_dis_out = byte_disp;

endmodule