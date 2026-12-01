// -----------------------------------------------------------------------------
// alu_tb
// Author: Aneesh Poddutur
//
// Test plan (in order):
//  1. SRA sign fill (ensure arithmetic shift copies the sign bits)
//  2. SRA by XLEN (ensure only the bottom 5 or 6 bits are used for shifting)
//  3. SLL by XLEN (ensure only the bottom 5 or 6 bits are used for shifting)
//  4. SRL by XLEN + 1 (ensure only shifts by 1)
//  5. SLT negative number with 1 (ensure 1 is greater)
//  6. SLTU negative number with 1 (ensure negative number is greater)
//  7. Test overflow
//  8. SUB 0 - 1 (ensures -1 in two's complement)
//  9. Test zero flag
//  10. 250 checks with all corner values for every op
//  11. 10000 random value checks
// -----------------------------------------------------------------------------

module alu_tb;

    import sc_pkg::*;

    // create signals
    word_t a_tb, b_tb, alu_out_tb;
    alu_op_t alu_op_tb;
    logic zero_flag_tb;

    alu dut (
        .a(a_tb),
        .b(b_tb),
        .alu_op(alu_op_tb),
        .alu_out(alu_out_tb),
        .zero_flag(zero_flag_tb)
    );

    function automatic word_t ref_model(input word_t a, b, input alu_op_t alu_op);

        word_t ref_output;

        int shift_amount = b & (XLEN - 1);

        case(alu_op)
            ALU_ADD:    ref_output = a + b;
            ALU_SUB:    ref_output = a - b;
            ALU_SLT:    if (a[XLEN-1] != b[XLEN-1])
                            ref_output = a[XLEN - 1]; // 1 if a is negative and therefore smaller, 0 if a is positive and larger
                        else
                            ref_output = (a < b) ? 1 : 0;
            ALU_SLL:    ref_output = a << shift_amount;
            ALU_SRL:    ref_output = a >> shift_amount;
            ALU_SRA:    ref_output = word_t'({{XLEN{a[XLEN-1]}}, a} >> shift_amount);
            ALU_SLTU:   ref_output = (a < b) ? 1 : 0;
            ALU_XOR:    ref_output = a ^ b;
            ALU_OR:     ref_output = a | b;
            ALU_AND:    ref_output = a & b;
            default:    ref_output = '0;
        endcase

        return ref_output;

    endfunction

    task automatic check(input word_t a, b, input alu_op_t alu_op);

        word_t expected_value;

        // drive inputs
        a_tb = a;
        b_tb = b;
        alu_op_tb = alu_op;

        // wait for input to settle
        #1;

        // check reference model
        expected_value = ref_model(a, b, alu_op);
        assert (alu_out_tb == expected_value) else $fatal(1, "Performed operation %s with a: %h and b: %h. Expected %h, got %h.", alu_op.name(), a, b, expected_value, alu_out_tb);
        assert (zero_flag_tb == (expected_value == '0)) else $fatal(1, "Performed operation %s with a: %h and b: %h. Zero flag is %b, expected %b.", alu_op.name(), a, b, zero_flag_tb, (expected_value == '0));
        #1;

    endtask

    initial begin

        // corner values: zero, one, largest positive, most negative, all ones
        localparam word_t MAX_POS = {1'b0, {(XLEN-1){1'b1}}};   // largest positive: 0x7FFF...
        localparam word_t MIN_NEG = {1'b1, {(XLEN-1){1'b0}}};   // most negative:    0x8000...
        static word_t corners [5] = '{'0, 1, MAX_POS, MIN_NEG, '1};
        alu_op_t op;

        // 1. Specific case tests for classic bugs
        check(MIN_NEG, 4, ALU_SRA);             // sign fill
        check(MIN_NEG, XLEN, ALU_SRA);          // shift by XLEN = shift by 0
        check('h12345678, XLEN, ALU_SLL);       // shift by XLEN = shift by 0
        check('h12345678, XLEN+1, ALU_SRL);     // shift by XLEN+1 = shift by 1
        check(MIN_NEG, 1, ALU_SLT);             // most negative < 1: result 1
        check(MIN_NEG, 1, ALU_SLTU);            // unsigned: result 0
        check(MAX_POS, 1, ALU_ADD);             // wraps to MIN_NEG
        check(0, 1, ALU_SUB);                   // 0 - 1 = all ones
        check('h12345678, 'h12345678, ALU_SUB); // result 0: zero flag set

        // 2. Every op on every pair of corner values (5 x 5 x 10 = 250 checks)
        op = op.first();
        repeat (op.num()) begin
            foreach (corners[i])
                foreach (corners[j])
                    check(corners[i], corners[j], op);
            op = op.next();
        end

        // 3. Random operands and ops
        repeat (10000) begin
            op = alu_op_t'($urandom_range(op.num() - 1, 0));
            check(word_t'({$urandom, $urandom}), word_t'({$urandom, $urandom}), op);
        end

        $display("Test passed!");
        $finish;

    end

endmodule