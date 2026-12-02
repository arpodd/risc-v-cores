// -----------------------------------------------------------------------------
// imm_gen: RISC-V Immediate Generator
// Author: Aneesh Poddutur
// -----------------------------------------------------------------------------

module imm_gen import sc_pkg::*; (
    input imm_type_t imm_type,
    input instr_t instr,
    output word_t imm
);

    always_comb begin
        
        // default
        imm = '0;

        // assign bits
        case(imm_type)
            IMM_I:      imm = {{(XLEN-12){instr[31]}}, instr[31:20]};
            IMM_S:      imm = {{(XLEN-12){instr[31]}}, instr[31:25], instr[11:7]};
            IMM_B:      imm = {{(XLEN-13){instr[31]}}, instr[31], instr[7], instr[30:25], instr[11:8], 1'b0};
            IMM_U:      imm = {{(XLEN-32){instr[31]}}, instr[31:12], 12'b0};
            IMM_J:      imm = {{(XLEN-21){instr[31]}}, instr[31], instr[19:12], instr[20], instr[30:21], 1'b0};
            IMM_NONE:   imm = '0;
            default:    imm = '0;
        endcase

    end

endmodule