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

Rom[0] = 16'hA902; // ADDI  R1, R0, +5       -> R1 = 05
Rom[1] = 16'hF206; // ADDI  R2, R1, -2       -> R2 = 03
Rom[2] = 16'h9021; // STORE R1, [R0 + 2]     -> RAM[2] = 05
Rom[3] = 16'h9300; // LOAD  R3, [R0 + 2]     -> R3 = 05
Rom[4] = 16'h044C; // ADD   R4, R3, R2       -> R4 = 08
Rom[5] = 16'h0533; // OR    R5, R4, R1       -> R5 = 0D (08 | 05)
Rom[6] = 16'h0655; // SUB   R6, R5, R2       -> R6 = 0A (0D - 03)
Rom[7] = 16'h0756; // AND   R7, R5, R2       -> R7 = 01 (0D & 03)

end
assign instruction = Rom[addr];
endmodule
