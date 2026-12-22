module data_memory(
input clk,
input wire mem_read,mem_write,
input wire [7:0] addr,
input wire [7:0] write_data,
output [7:0] read_data
);
reg [7:0] RAM [0:255];
integer i;

initial begin
    for(i=0; i<256; i=i+1) begin
        RAM[i]=8'h00;
    end
end
    always@(posedge clk)begin
        if(mem_write) begin
            RAM[addr] <= write_data;
        end
    end
    assign read_data = (mem_read) ? RAM[addr]: 8'h00;
endmodule