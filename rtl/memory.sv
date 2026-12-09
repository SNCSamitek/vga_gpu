module memory(input logic[7:0] byte);


logic[255:0][7:0] data;
logic[7:0] pointer;

always_ff @(posedge clk or posedge rst) begin
    if(rst) begin
        in_uart <= 0;
        pointer <= 2'h00;
    end
    else if(clk_div) begin
        if(uart_start) in_uart <= 1;
        else if(uart_end) begin 
            in_uart <= 0;
            pointer <= pointer + 1;
        end
    end
end

always_ff @(posedge clk or posedge rst) begin
    if(rst) begin
        uart_counter <= 0;
        pointer <= 0;
        data <= '0;
    end
    else if(clk_div) begin
        if(in_uart) begin
            uart_counter <= uart_counter + 1;

        end
    end
end

endmodule