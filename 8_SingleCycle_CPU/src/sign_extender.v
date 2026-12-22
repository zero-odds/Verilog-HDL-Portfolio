module sign_extender(
    input [3:0] imm_in,
    output [7:0] imm_out
);

assign imm_out = {{4{imm_in[3]}},imm_in};

endmodule