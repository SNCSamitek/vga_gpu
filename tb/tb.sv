module tb();

logic clk, rst;
logic rx, tx, we;

uart test_tx(.clk(clk), .rst(rst), .rx(rx), .tx(tx), .we(we));

always #5 clk = ~clk; //flip every 5, period of 10

logic [7:0] b;
logic [7:0] sent[0:255];

//reset is active low!!!
initial begin
    clk = 0;
    rst = 0; we = 1; rx = 1;
    #20 rst = 1;

    for(int i = 0; i < 256; i++) begin
        rx = 0;
        sent[i] = $urandom;
        for(int j = 0; j < 8; j++) #10 rx = sent[i][j];
        #10 rx = 1;
        #10;
    end
    
    if(test_tx.mem == sent) $display("happy");
    else $display("sad");

    #25620 $finish;
end

endmodule