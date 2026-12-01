package sc_pkg;

    // Define parameters for the design
    localparam int unsigned XLEN = 32; // register width
    localparam int unsigned XREG = 32; // number of registers in the register file

    // Define a type for a word of XLEN bits
    typedef logic [XLEN-1:0] word_t;
    typedef logic [$clog2(XREG)-1:0] reg_addr_t; // register address type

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


endpackage