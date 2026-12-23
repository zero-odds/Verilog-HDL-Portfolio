module cpu_rom_fetch_tb;
    reg clk;
    reg rst;
    wire [15:0] instruction;
    wire [7:0] alu_out;

    cpu_single_cycle uut (
        .clk(clk),
        .rst(rst),
        .instruction(instruction),
        .alu_out(alu_out)
    );

    always #5 clk = ~clk;

    initial begin
        clk = 0;
        rst = 1;

        #20 rst = 0;

        // Backdoor data injection
       /* uut.reg_inst.registers[1] = 8'h0A; // Decimal 10
        uut.reg_inst.registers[2] = 8'h05; // Decimal 5
        uut.reg_inst.registers[5] = 8'hF3; // 1111 0011
        uut.reg_inst.registers[6] = 8'h3C; // 0011 1100 */

        #90 $finish;
    end
endmodule