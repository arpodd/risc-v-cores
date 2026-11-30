module regfile import sc_pkg::*; (
    input logic clk, n_rst,
    input reg_addr_t rs1, rs2, w_addr,
    input logic w_en,
    input word_t w_dat,
    output word_t r_dat_1, r_dat_2
);

    word_t registers [XREG];

    always_ff @ (posedge clk, negedge n_rst)
        if (~n_rst) registers <= '{default: '0};
        else if (w_en && w_addr != 0) registers[w_addr] <= w_dat;   // write only if address is not x0

    // assign read ports
    assign r_dat_1 = (rs1 != 0) ? registers[rs1] : '0;
    assign r_dat_2 = (rs2 != 0) ? registers[rs2] : '0;
    
endmodule
