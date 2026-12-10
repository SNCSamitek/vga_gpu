module uart(input logic clk, rst, rx,
            output logic[7:0] byte_out,
            output logic is_valid);


enum {IDLE, IN_UART, START_UART, END_UART} uart_state;
logic[3:0] uart_counter;
logic[7:0] uart_byte;

logic clk_div;
logic [9:0] div;

//bro idk like stabliizing or smth
logic rx_s1, rx_s2;
always_ff @(posedge clk) {rx_s2, rx_s1} <= {rx_s1, rx};

//clock divider
always_ff @(posedge clk or posedge rst) begin
    if(rst) begin clk_div <= 0; div <= 0; end
    else begin
        if(uart_state == IDLE) begin div <= 0; clk_div <= 0; end
        else begin
            div <= div + 1; 
            if(div == 867) div <= 0;
            clk_div <= (div == 433);
        end
    end
end

//state machine
always_ff @(posedge clk or posedge rst) begin
    if(rst) begin uart_state <= IDLE; is_valid <= 0; end
    else begin
        is_valid <= 0;
        case(uart_state)
            IDLE: begin
                uart_counter <= 0;
                uart_state <= rx_s2 ? IDLE : START_UART;
            end
            START_UART: if(clk_div) begin
                uart_counter <= 0;
                uart_state <= rx_s2 ? IDLE : IN_UART;
            end
            IN_UART: if(clk_div) begin
                uart_byte[uart_counter[2:0]] <= rx_s2;
                uart_counter <= uart_counter + 1;
                if(uart_counter == 7) uart_state <= END_UART;
            end
            END_UART: if(clk_div) begin
                uart_state <= IDLE;
                if(rx_s2) begin
                    is_valid <= 1;
                    byte_out <= uart_byte;
                end
            end
        endcase
    end
end

endmodule
