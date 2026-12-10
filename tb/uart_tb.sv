module uart_tb();

logic clk, rst, rx, is_valid;
logic[7:0] byte_out;

always #5 clk = ~clk; //flip every 5, period of 10

uart test_tx(.clk(clk), .rst(rst), .rx(rx), .is_valid(is_valid), .byte_out(byte_out));

logic[7:0] sent;

initial begin
    clk = 0;
    rst = 1; rx = 1;
    #20 rst = 0;

    for(int i = 0; i < 256; i++) begin
        sent = $urandom;
        rx = 0;
        #8680;
        for(int j = 0; j < 8; j++) begin
            rx = sent[j];
            #8680;
        end
        rx = 1;
        #8680;
        if(byte_out !== sent) $display("sad, got i=%0d where byte:%h and sent:%h,",
        i, byte_out, sent);
        #($urandom_range(0, 15000));
    end
    #25620 $finish;
end

endmodule