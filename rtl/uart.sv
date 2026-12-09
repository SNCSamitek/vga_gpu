module uart(input logic clk, rst, rx,
            output logic[7:0] byte_out);

logic in_uart, clk_div;
logic [9:0] div;
logic[3:0] uart_counter;

logic uart_start, uart_end;
assign uart_start = (rx == 0) && (uart_counter == 0);
assign uart_end = (rx == 1) && (uart_counter == 8);

//clock divider
logic rx_s1, rx_s2;
always_ff @(posedge clk) {rx_s2, rx_s1} <= {rx_s1, rx};

always_ff @(posedge clk or posedge rst) begin
    if(rst) begin clk_div <= 0; div <= 0; end
    else begin
        if(uart_start) begin div <= 0; clk_div <= 0; end
        if(rx_s2 == rx) begin
            div <= div + 1; 
            if(div == 867) div <= 0;
            clk_div <= (div == 433);
        end
    end
end

//state machine
always_ff @(posedge clk or posedge rst) begin
    if(rst) in_uart <= 0;
    else if(clk_div) begin
        if(uart_start) in_uart <= 1;
        else if(uart_end) in_uart <= 0;
    end
end

//logic
always_ff @(posedge clk or posedge rst) begin
    if(rst) begin

    end
    else if(clk_div) begin

    end
end
endmodule