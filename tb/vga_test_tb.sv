
module vga_test_tb();

logic clk, rst, led, hsync, vsync;
logic[3:0] red, green, blue;

always #5 clk = ~clk; //flip every 5, period of 10

vga_test vga_test(.clk(clk), .rst(rst), .led(led), 
    .hsync(hsync), .vsync(vsync), 
    .red(red), .green(green), .blue(blue)
);

initial begin
    clk = 0;
    rst = 1;
    #20 rst = 0;
    #10000000000000 $finish;
end 
endmodule