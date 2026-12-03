// -----------------------------------------------------------------------------
// imm_gen_tb
// Author: Aneesh Poddutur
//
// Test plan (in order):
//  1. Test the largest and smallest values possible for each immediate type
//  2. Test four patterns for each immediate type (all 1s, all 0s, 0101, 1010)
//  3. 10000 random checks
// -----------------------------------------------------------------------------

module imm_gen_tb;

    import sc_pkg::*;

    // create signals
    imm_type_t imm_type_tb;
    instr_t instr_tb;
    word_t imm_tb;

    imm_gen dut (
        .imm_type(imm_type_tb),
        .instr(instr_tb),
        .imm(imm_tb)
    );

    function automatic word_t clean_imm(input imm_type_t imm_type, input word_t raw);

        int w;          // immediate field width
        longint value;  // signed 64-bit

        case (imm_type)
            IMM_I, IMM_S:   begin value = raw[11:0];            w = 12; end
            IMM_B:          begin value = {raw[12:1], 1'b0};    w = 13; end
            IMM_U:          begin value = {raw[31:12], 12'b0};  w = 32; end
            IMM_J:          begin value = {raw[20:1], 1'b0};    w = 21; end
            IMM_NONE:       return '0;
            default:        return '0; 
        endcase
        
        // sign-extend value
        value = value << (64 - w);
        value = value >>> (64 - w);

        return word_t'(value);

    endfunction

    function automatic instr_t gen_instr(input imm_type_t imm_type, input word_t imm);

        // define instruction and randomly initialize it
        instr_t instruction;
        instruction = $urandom;

        case (imm_type)
            IMM_I:      begin
                instruction[31:20] = imm[11:0];
            end
            IMM_S:      begin
                instruction[31:25] = imm[11:5];
                instruction[11:7] = imm[4:0];
            end
            IMM_B:      begin
                instruction[31] = imm[12];
                instruction[30:25] = imm[10:5];
                instruction[11:8] = imm[4:1];
                instruction[7] = imm[11];
            end
            IMM_U:      begin
                instruction[31:12] = imm[31:12];
            end
            IMM_J:      begin
                instruction[31] = imm[20];
                instruction[30:21] = imm[10:1];
                instruction[20] = imm[11];
                instruction[19:12] = imm[19:12];
            end
            IMM_NONE:   ; // do nothing
            default:    ; // do nothing
        endcase

        return instruction;

    endfunction

    task automatic check(input imm_type_t imm_type, input word_t input_imm);

        word_t cleaned_imm;
        instr_t instruction;

        // drop the bits that can't be encoded into the instruction
        cleaned_imm = clean_imm(imm_type, input_imm);

        // generate instruction
        instruction = gen_instr(imm_type, cleaned_imm);

        // pass instruction to DUT
        instr_tb = instruction;
        imm_type_tb = imm_type;

        // wait for input to settle
        #1;

        // check against reference model
        assert (imm_tb == cleaned_imm) else $fatal(1, "Passed immediate type %s and instruction %h to DUT. DUT generated %h, expected %h.", imm_type.name(), instruction, imm_tb, cleaned_imm);
        #1;

    endtask

    initial begin
        
        imm_type_t imm_type;

        // patterns to test: zero, all ones, and two alternating bit patterns
        static word_t patterns [4] = '{'0, '1, 'h55555555, 'hAAAAAAAA};

        // 1. Field boundaries for each format: largest positive, then most negative
        check(IMM_I, 'h7FF);        check(IMM_I, 'h800);
        check(IMM_S, 'h7FF);        check(IMM_S, 'h800);
        check(IMM_B, 'hFFE);        check(IMM_B, 'h1000);
        check(IMM_U, 'h7FFFF000);  check(IMM_U, 'h80000000);
        check(IMM_J, 'hFFFFE);     check(IMM_J, 'h100000);

        // 2. Every pattern on every type, including IMM_NONE (6 x 4 = 24 checks)
        imm_type = imm_type.first();
        repeat (imm_type.num()) begin
            foreach (patterns[i])
                check(imm_type, patterns[i]);
            imm_type = imm_type.next();
        end

        // 3. Random operands and ops
        repeat (10000) begin
            imm_type = imm_type_t'($urandom_range(imm_type.num() - 1, 0));
            check(imm_type, word_t'({$urandom, $urandom}));
        end

        $display("Test passed!");
        $finish;

    end

endmodule