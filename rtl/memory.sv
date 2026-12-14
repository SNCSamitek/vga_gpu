module memory #(
    parameter int DEPTH,
    parameter int WORD
)  
(
    input logic clk, write_en,
    input logic[7:0] in_byte, 
    input logic [7:0] write_pointer, read_pointer,
    output logic[7:0] out_byte
);

logic [WORD-1:0] data[DEPTH];

always_ff @(posedge clk) begin
    if(write_en) data[write_pointer] <= in_byte;
    else out_byte <= data[read_pointer];
end

endmodule