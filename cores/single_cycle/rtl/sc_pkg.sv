package sc_pkg;

    // Define parameters for the design
    localparam int unsigned XLEN = 32; // register width
    localparam int unsigned XREG = 32; // number of registers in the register file

    // Define types
    typedef logic [XLEN-1:0] word_t;
    typedef logic [$clog2(XREG)-1:0] reg_addr_t; // register address type
    typedef logic [31:0] instr_t;

    // alu operations
    typedef enum logic [3:0] { 
        ALU_ADD,
        ALU_SUB,
        ALU_SLT,
        ALU_SLTU,
        ALU_SLL,
        ALU_SRL,
        ALU_SRA,
        ALU_XOR,
        ALU_OR,  
        ALU_AND
    } alu_op_t;

    // immediate types
    typedef enum logic [2:0] { 
        IMM_I,
        IMM_S,
        IMM_B,
        IMM_U,
        IMM_J,
        IMM_NONE
    } imm_type_t;


endpackage