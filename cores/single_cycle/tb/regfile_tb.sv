// -----------------------------------------------------------------------------
// regfile_tb
// Author: Aneesh Poddutur
//
// Timing: inputs are driven and outputs checked on the negedge; every task
// starts and ends on a negedge. The first failure ends the run with $fatal.
//
// Test plan (in order):
//  1. Reset: every register reads zero (both ports reading the same register)
//  2. Unique values: write i to each of x1..x31, read it back on each port
//  3. Aliasing: after ALL writes, read every register back again
//  4. x0: a write is ignored; reads return zero; storage checked directly
//     (dut.registers[0]) so the write guard is tested apart from the read mask
//  5. Overwrite: x1 <- FEEDFACE, then x2 <- DEADBEEF with x1 unchanged
//  6. Write zero: x1 <- 0 reads back as zero; x2 untouched
//  7. Write enable low: an attempted write to x2 is ignored
//  8. Read during write: in the write cycle x3 reads its OLD value on both
//     ports; the new value appears after the clock edge
// -----------------------------------------------------------------------------

module regfile_tb;

    import sc_pkg::*;

    // parameters
    localparam PERIOD = 10;

    // create signals
    logic clk_tb = 0;
    logic n_rst_tb;
    reg_addr_t rs1_tb;
    reg_addr_t rs2_tb;
    reg_addr_t w_addr_tb;
    logic w_en_tb;
    word_t w_dat_tb;
    word_t r_dat_1_tb;
    word_t r_dat_2_tb;

    // create the clock
    always #(PERIOD / 2) clk_tb = ~clk_tb;

    regfile dut (
        .clk(clk_tb),
        .n_rst(n_rst_tb),
        .rs1(rs1_tb),
        .rs2(rs2_tb),
        .w_addr(w_addr_tb),
        .w_en(w_en_tb),
        .w_dat(w_dat_tb),
        .r_dat_1(r_dat_1_tb),
        .r_dat_2(r_dat_2_tb)
    );

    task automatic reset();
        w_en_tb = 0;
        rs1_tb = 0;
        rs2_tb = 0;
        w_addr_tb = 0;
        w_dat_tb = 0;
        n_rst_tb = 0;
        repeat (2) @(negedge clk_tb);
        n_rst_tb = 1;
        @(negedge clk_tb);
    endtask

    task automatic write_reg(input reg_addr_t addr, input word_t data);
        w_addr_tb = addr;
        w_dat_tb = data;
        w_en_tb = 1'b1;
        @(negedge clk_tb);
        w_en_tb = 1'b0;
    endtask

    task automatic false_write_reg(input reg_addr_t addr, input word_t data);
        w_addr_tb = addr;
        w_dat_tb = data;
        w_en_tb = 1'b0;
        @(negedge clk_tb);
    endtask

    task automatic read_and_check_reg(input reg_addr_t addr1, addr2, input word_t expected_data1, expected_data2);
        rs1_tb = addr1;
        rs2_tb = addr2;
        #1; // small delay to allow read data to settle
        assert(r_dat_1_tb == expected_data1) else $fatal(1, "Read data from register %0d on port 1 is incorrect. Expected: %h, Got: %h", addr1, expected_data1, r_dat_1_tb);
        assert(r_dat_2_tb == expected_data2) else $fatal(1, "Read data from register %0d on port 2 is incorrect. Expected: %h, Got: %h", addr2, expected_data2, r_dat_2_tb);
        @(negedge clk_tb);
    endtask

    initial begin

        reset();

        // Check all registers are initialized to 0
        for (int i = 0; i < XREG; i++)
            read_and_check_reg(i, i, '0, '0);

        // Give every register a unique value and read it back on both ports
        for (int i = 1; i < XREG; i++) begin
            write_reg(i, i);
            read_and_check_reg(i, 0, i, '0);
            read_and_check_reg(0, i, '0, i);
        end

        // Read everything back after ALL writes, to catch two registers sharing storage
        for (int i = 1; i < XREG; i++)
            read_and_check_reg(i, XREG - i, i, XREG - i);

        // Test write to register 0 and read it back
        write_reg(0, 'hFEEDFACE);
        read_and_check_reg(0, 0, '0, '0); // x0 should always read as 0
        assert(dut.registers[0] == '0) else $fatal(1, "x0 storage write guard failed: %h", dut.registers[0]); // check to see if x0 write was unsuccessful

        // Test write to register 1 and read it back
        write_reg(1, 'hFEEDFACE);
        read_and_check_reg(1, 0, 'hFEEDFACE, '0);

        // Test write to register 2 and read back register 1 and 2
        write_reg(2, 'hDEADBEEF);
        read_and_check_reg(2, 1, 'hDEADBEEF, 'hFEEDFACE); // x1 should stay as FEEDFACE

        // Write zero to a nonzero register
        write_reg(1, '0);
        read_and_check_reg(1, 2, '0, 'hDEADBEEF);

        // w_en low: the write must be ignored
        false_write_reg(2, 'hCAFEF00D);
        read_and_check_reg(2, 2, 'hDEADBEEF, 'hDEADBEEF);

        // Read during write: old value in the write cycle, new value after the edge
        w_addr_tb = 3;
        w_dat_tb = 'hCAFEF00D;
        w_en_tb = 1'b1;
        rs1_tb = 3;
        rs2_tb = 3;
        #1;
        assert (r_dat_1_tb == 3 && r_dat_2_tb == 3) else $fatal(1, "read during write: expected old value 3, got %h / %h", r_dat_1_tb, r_dat_2_tb);
        @(negedge clk_tb);
        w_en_tb = 1'b0;
        read_and_check_reg(3, 3, 'hCAFEF00D, 'hCAFEF00D);

        $display("Test passed!");
        $finish;

    end

endmodule