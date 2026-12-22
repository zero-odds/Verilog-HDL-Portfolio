module cpu_single_cycle(
    input clk,rst,
    output [15:0] instruction,
    output [7:0] alu_out
);
// internal wires 


wire[7:0] sign_imm;
wire[7:0] alu_inb;

// datamemory wires
wire[7:0] read_data;
wire[7:0] regfile_write;

// program counter wires
wire [7:0] current_pc;

//control unit wires
wire reg_write_sig;
wire [2:0] alu_control_sig;
wire alu_src;
wire mem_read;
wire mem_write;
wire mem_to_reg;

//register wires
wire [7:0] read_data1_sig;
wire [7:0] read_data2_sig;

//alu wires
wire [7:0] alu_result_sig;
wire alu_zero_sig;

assign alu_out = alu_result_sig;

wire [2:0] opcode_wire = {instruction[15],instruction[1:0]};
wire [2:0] rs1_wire    = instruction[4:2];
wire [2:0] rs2_wire    = instruction[7:5];
wire [2:0] rd_wire     = instruction[10:8];

program_counter pc_inst (
    .clk(clk),
    .rst(rst),
    .jump(1'b0),
    .jump_addr(8'b0),
    .pc_out(current_pc)
);

control_unit cu_inst (
    .opcode(opcode_wire),
    .reg_write(reg_write_sig),
    .alu_control(alu_control_sig),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .alu_src(alu_src),
    .mem_to_reg(mem_to_reg)
);

register_file reg_inst (
    .clk(clk),
    .rst(rst),
    .reg_write(reg_write_sig),
    .rs1_addr(rs1_wire),
    .rs2_addr(rs2_wire),
    .write_addr(rd_wire),
    .write_data(regfile_write),
    .read_data1(read_data1_sig),
    .read_data2(read_data2_sig)
);

alu alu_inst (
    .a(read_data1_sig),
    .b(alu_inb),
    .opcode(alu_control_sig),
    .result(alu_result_sig),
    .zero(alu_zero_sig)
);

instruction_memory mem_inst (
    .addr(current_pc),
    .instruction(instruction)
);

sign_extender sign_inst(
    .imm_in(instruction[14:11]),
    .imm_out(sign_imm)
);

data_memory data_inst(
    .clk(clk),
    .mem_read(mem_read),
    .mem_write(mem_write),
    .addr(alu_result_sig),
    .write_data(read_data2_sig),
    .read_data(read_data)
);

assign alu_inb = (alu_src) ? sign_imm:read_data2_sig;
assign regfile_write = (mem_to_reg) ? read_data:alu_result_sig;

endmodule
