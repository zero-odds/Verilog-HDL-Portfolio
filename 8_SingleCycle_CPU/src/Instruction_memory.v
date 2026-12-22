module instruction_memory(
    input [7:0] addr,
    output [15:0] instruction
);
reg [15:0] Rom [0:255];
integer i;

initial begin
    for(i=0; i<256; i= i+1) begin
        Rom[i] = 16'h0000;
    end
     Rom[0] = 16'h0344;
     Rom[1] =  16'h044D;
     Rom[2] =  16'h07BA;
     Rom[3] =  16'h00BB;
end
assign instruction = Rom[addr];
endmodule
