module cpu_self_check_tb;
    reg         clk;
    reg         rst;
    wire [15:0] instruction;
    wire [7:0]  alu_out;
    integer     errors;

    cpu_single_cycle uut (
        .clk(clk),
        .rst(rst),
        .instruction(instruction),
        .alu_out(alu_out)
    );

    always #5 clk = ~clk;

    task check_val;
        input [63:0] name;
        input [7:0]  actual;
        input [7:0]  expected;
        begin
            if (actual === expected)
                $display("PASS: %0s = 0x%02h", name, actual);
            else begin
                $display("FAIL: %0s = 0x%02h (expected 0x%02h)", name, actual, expected);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        clk    = 1'b0;
        rst    = 1'b1;
        errors = 0;

        #20 rst = 1'b0;
        repeat (8) @(posedge clk);
        #1;

        // Verify your array name inside src/register_file.v matches `registers`
        check_val("R0",     uut.reg_inst.registers[0], 8'h00); // confirms STORE kept reg_write = 0
        check_val("R1",     uut.reg_inst.registers[1], 8'h05);
        check_val("R2",     uut.reg_inst.registers[2], 8'h03);
        check_val("R3",     uut.reg_inst.registers[3], 8'h05);
        check_val("R4",     uut.reg_inst.registers[4], 8'h08);
        check_val("R5",     uut.reg_inst.registers[5], 8'h0D);
        check_val("R6",     uut.reg_inst.registers[6], 8'h0A);
        check_val("R7",     uut.reg_inst.registers[7], 8'h01);
        check_val("RAM[2]", uut.data_inst.RAM[2],      8'h05);

        if (errors == 0)
            $display("ALL TESTS PASSED");
        else
            $display("TESTS FAILED (%0d errors)", errors);

        $finish;
    end
endmodule
