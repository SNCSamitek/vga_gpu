module memory(
    input logic clk, rst, write_en,
    input logic[7:0] pointer, in_byte
    output logic[7:0] out_byte);

logic [7:0] data[256];

always_ff @(posedge clk or posedge rst) begin
    if(write_en) data[pointer] <= in_byte;
    else out_byte <= data[pointer];
end

endmodule