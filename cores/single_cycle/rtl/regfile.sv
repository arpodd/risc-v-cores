// -----------------------------------------------------------------------------
// regfile: RISC-V Register File
// Author: Aneesh Poddutur
//
// - XREG registers of XLEN bits (from sc_pkg), 2 read ports, 1 write port
// - Reads are combinational; writes happen on the rising clock edge
//
// Design decisions:
// - Reset: n_rst clears every register. This is for deterministic simulation;
//   the RISC-V spec leaves registers undefined at reset. Revisit for synthesis
//   (area, and it prevents LUTRAM inference on FPGAs).
// - x0: protected on both sides. Writes to address 0 are ignored, and reads of
//   index 0 return zero, so x0 reads as zero even before reset.
// - Read during write: reading the register being written returns the OLD
//   value; the new value is visible after the clock edge. There is no bypass.
//   The pipelined core will need write-before-read or forwarding here.
// -----------------------------------------------------------------------------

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
