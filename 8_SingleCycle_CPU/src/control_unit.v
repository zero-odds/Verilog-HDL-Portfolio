module control_unit (
    input [2:0] opcode,
    output reg reg_write,
    output reg [2:0] alu_control,
    output reg mem_read,mem_write,
    output reg alu_src,
    output reg mem_to_reg
);
always@(*) begin
    reg_write = 1'b1;
    alu_control = 3'b000;
    mem_read = 1'b0;
    mem_write = 1'b0;
    alu_src = 1'b0;
    mem_to_reg = 1'b0;

    case (opcode)
     3'b000: alu_control = 3'b000;
     3'b001: alu_control = 3'b001;
     3'b010: alu_control = 3'b010;
     3'b011: alu_control = 3'b011;

     3'b100:begin
      alu_control = 3'b000;
      alu_src=1'b1;
     mem_read = 1'b1;
     mem_to_reg = 1'b1;
     end

     3'b101: begin
        alu_src=1'b1;
        mem_write=1'b1;
        reg_write = 1'b0;
        alu_control = 3'b000;
     end
     3'b110:begin
        alu_src = 1'b1;
         alu_control = 3'b000;
     end
     default : begin
        reg_write = 0;
     alu_control = 3'b000;
     end
endcase
end
endmodule


