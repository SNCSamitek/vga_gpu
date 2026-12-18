
module vertex_out_tb import types_pkg::*;();

logic clk, rst, rx, is_valid;
logic[7:0] out_command;
triangle_t out_trig;

always #5 clk = ~clk; //flip every 5, period of 10

vertex_out vertex_out(.clk(clk), .rst(rst), .rx(rx), .out_command(out_command), .out_trig(out_trig),
.is_valid(is_valid));

logic[7:0] sent;

initial begin
    clk = 0;
    rst = 1; rx = 1;
    #20 rst = 0;

    for(int i = 0; i < 140; i++) begin
        sent = $urandom;
        rx = 0;
        #8680;
        for(int j = 0; j < 8; j++) begin
            rx = sent[j];
            #8680;
        end
        rx = 1;
        #8680;
        #($urandom_range(0, 15000));
    end
    #25620 $finish;
end

endmodule