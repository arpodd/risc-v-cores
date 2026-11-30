package sc_pkg;

    // Define parameters for the design
    localparam int unsigned XLEN = 32; // register width
    localparam int unsigned XREG = 32; // number of registers in the register file

    // Define a type for a word of XLEN bits
    typedef logic [XLEN-1:0] word_t;
    typedef logic [$clog2(XREG)-1:0] reg_addr_t; // register address type

endpackage