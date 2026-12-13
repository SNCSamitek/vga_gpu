module memory(
    input logic clk, write_en,
    input logic[7:0] in_byte, write_pointer, read_pointer,
    output logic[7:0] out_byte);

logic [7:0] data[256];

always_ff @(posedge clk) begin
    if(write_en) data[write_pointer] <= in_byte;
    else out_byte <= data[read_pointer];
end

endmodule