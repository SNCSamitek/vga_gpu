module memory #(
    parameter int DEPTH,
    parameter int WORD
)  
(
    input logic clk, write_en,
    input logic[WORD-1:0] in_data, 
    input logic [$clog2(DEPTH)-1:0] write_pointer, read_pointer,
    output logic[WORD-1:0] out_data
);

logic [WORD-1:0] data[DEPTH];

always_ff @(posedge clk) begin
    if(write_en) data[write_pointer] <= in_data;
    out_data <= data[read_pointer];
end


endmodule