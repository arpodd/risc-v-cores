// -----------------------------------------------------------------------------
// alu: RISC-V Arithmetic Logic Unit
// Author: Aneesh Poddutur
//
// Design decisions:
// - no negative or overflow flag, since they're not part of the spec
// -----------------------------------------------------------------------------

module alu import sc_pkg::*; (
    input word_t a, b,
    input alu_op_t alu_op,
    output word_t alu_out,
    output logic zero_flag
);

    always_comb begin

        // default output values
        alu_out = '0;
        zero_flag = 0;

        case (alu_op)
            ALU_ADD:    alu_out = a + b;
            ALU_SUB:    alu_out = a - b;
            ALU_SLT:    alu_out = ($signed(a) < $signed(b)) ? 1 : 0;
            ALU_SLTU:   alu_out = (a < b) ? 1 : 0;
            ALU_SLL:    alu_out = a << b[$clog2(XLEN)-1:0];
            ALU_SRL:    alu_out = a >> b[$clog2(XLEN)-1:0];
            ALU_SRA:    alu_out = $signed(a) >>> b[$clog2(XLEN)-1:0];
            ALU_XOR:    alu_out = a ^ b;
            ALU_OR:     alu_out = a | b;
            ALU_AND:    alu_out = a & b;
            default:    alu_out = '0;
        endcase

        // flag logic
        if (alu_out == '0) zero_flag = 1;

    end

endmodule