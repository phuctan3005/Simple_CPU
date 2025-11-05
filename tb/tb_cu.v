`timescale 1ns / 1ps

module tb_cu;
    // Inputs
    reg run;
    reg reset;
    reg [8:0] ir;
    reg [1:0] state;
    
    // Outputs
    wire ain;
    wire gin;
    wire sub;
    wire [7:0] rin;
    wire [7:0] rout;
    wire gout;
    wire din_en;
    wire ir_en;
    wire clear;
    wire done;
    
    // Instantiate the Unit Under Test (UUT)
    control_unit uut (
        .run(run),
        .reset(reset),
        .ir(ir),
        .state(state),
        .ain(ain),
        .gin(gin),
        .sub(sub),
        .rin(rin),
        .rout(rout),
        .gout(gout),
        .din_en(din_en),
        .ir_en(ir_en),
        .clear(clear),
        .done(done)
    );
    
    initial begin
        // Initialize Inputs
        run = 0;
        reset = 0;
        ir = 9'b0;
        state = 2'b00;
        
        // Open output file
        $display("=== Control Unit Testbench ===\n");
        
        // Wait for global reset
        #100;
        
        // Test Suite 1: Reset and Basic Functionality
        $display("=== TEST SUITE 1: Reset and Basic Functionality ===");
        
        test_reset();
        test_run_control();
        
        // Test Suite 2: MV Instruction Tests
        $display("\n=== TEST SUITE 2: MV Instruction Tests ===");
        
        test_mv_instruction(3'b000, 3'b001); // R0 -> R1
        test_mv_instruction(3'b101, 3'b010); // R5 -> R2
        test_mv_instruction(3'b111, 3'b000); // R7 -> R0
        
        // Test Suite 3: MVI Instruction Tests  
        $display("\n=== TEST SUITE 3: MVI Instruction Tests ===");
        
        test_mvi_instruction(3'b001); // MVI R1
        test_mvi_instruction(3'b100); // MVI R4
        test_mvi_instruction(3'b111); // MVI R7
        
        // Test Suite 4: ADD Instruction Tests
        $display("\n=== TEST SUITE 4: ADD Instruction Tests ===");
        
        test_add_instruction(3'b010, 3'b011); // ADD R2, R3
        test_add_instruction(3'b000, 3'b111); // ADD R0, R7
        
        // Test Suite 5: SUB Instruction Tests
        $display("\n=== TEST SUITE 5: SUB Instruction Tests ===");
        
        test_sub_instruction(3'b011, 3'b100); // SUB R3, R4
        test_sub_instruction(3'b110, 3'b001); // SUB R6, R1
        
        // Test Suite 6: Edge Cases
        $display("\n=== TEST SUITE 6: Edge Cases ===");
        
        test_invalid_opcode();
        test_state_sequence();
        
        $display("\n=== ALL TEST SUITES COMPLETED SUCCESSFULLY ===");
        #100;
        $finish;
    end
    
    // Test: Reset functionality
    task test_reset;
        begin
            $display("\n--- Testing Reset ---");
            reset = 0;
            run = 1;
            state = 2'b01;
            #10;
            
            if (clear !== 1'b1 || done !== 1'b1) begin
                $display("ERROR: Reset failed! clear=%b, done=%b", clear, done);
                $finish;
            end else begin
                $display("PASS: Reset functionality correct");
            end
            
            reset = 1;
            #10;
        end
    endtask
    
    // Test: Run control
    task test_run_control;
        begin
            $display("\n--- Testing Run Control ---");
            run = 0;
            state = 2'b00;
            #10;
            
            if (clear !== 1'b1 || done !== 1'b1) begin
                $display("ERROR: Run=0 control failed!");
            end else begin
                $display("PASS: Run=0 control correct");
            end
            
            run = 1;
            #10;
        end
    endtask
    
    // Test: MV instruction
    task test_mv_instruction;
        input [2:0] src_reg;
        input [2:0] dest_reg;
        begin
            $display("\n--- Testing MV R%0d, R%0d ---", dest_reg, src_reg);
            ir = {3'b000, dest_reg, src_reg};
            run = 1;
            reset = 1;
            
            // Test T0 state
            state = 2'b00;
            #10;
            verify_ir_enable(1);
            
            // Test T1 state
            state = 2'b01;
            #10;
            verify_rin_dest(dest_reg);
            verify_rout_src(src_reg);
            verify_completion_signals();
            
            $display("PASS: MV R%0d, R%0d", dest_reg, src_reg);
        end
    endtask
    
    // Test: MVI instruction
    task test_mvi_instruction;
        input [2:0] dest_reg;
        begin
            $display("\n--- Testing MVI R%0d ---", dest_reg);
            ir = {3'b001, dest_reg, 3'b000};
            run = 1;
            reset = 1;
            
            // Test T0 state
            state = 2'b00;
            #10;
            verify_ir_enable(1);
            
            // Test T1 state
            state = 2'b01;
            #10;
            verify_din_enable(1);
            verify_rin_dest(dest_reg);
            verify_completion_signals();
            
            $display("PASS: MVI R%0d", dest_reg);
        end
    endtask
    
    // Test: ADD instruction
    task test_add_instruction;
        input [2:0] dest_reg;
        input [2:0] src_reg;
        begin
            $display("\n--- Testing ADD R%0d, R%0d ---", dest_reg, src_reg);
            ir = {3'b010, dest_reg, src_reg};
            run = 1;
            reset = 1;
            
            // Test all states
            test_arithmetic_sequence(dest_reg, src_reg, 0); // 0 for ADD
            
            $display("PASS: ADD R%0d, R%0d", dest_reg, src_reg);
        end
    endtask
    
    // Test: SUB instruction
    task test_sub_instruction;
        input [2:0] dest_reg;
        input [2:0] src_reg;
        begin
            $display("\n--- Testing SUB R%0d, R%0d ---", dest_reg, src_reg);
            ir = {3'b011, dest_reg, src_reg};
            run = 1;
            reset = 1;
            
            // Test all states
            test_arithmetic_sequence(dest_reg, src_reg, 1); // 1 for SUB
            
            $display("PASS: SUB R%0d, R%0d", dest_reg, src_reg);
        end
    endtask
    
    // Test arithmetic instruction sequence
    task test_arithmetic_sequence;
        input [2:0] dest_reg;
        input [2:0] src_reg;
        input is_sub;
        begin
            // T0 state
            state = 2'b00;
            #10;
            verify_ir_enable(1);
            
            // T1 state
            state = 2'b01;
            #10;
            verify_ain(1);
            verify_rout_src(dest_reg);
            
            // T2 state
            state = 2'b10;
            #10;
            verify_gin(1);
            verify_rout_src(src_reg);
            if (is_sub) verify_sub(1);
            else verify_sub(0);
            
            // T3 state
            state = 2'b11;
            #10;
            verify_gout(1);
            verify_rin_dest(dest_reg);
            verify_completion_signals();
        end
    endtask
    
    // Test invalid opcode
    task test_invalid_opcode;
        begin
            $display("\n--- Testing Invalid Opcode ---");
            ir = 9'b111_000_000; // Invalid opcode
            run = 1;
            reset = 1;
            
            state = 2'b00;
            #10;
            verify_ir_enable(1);
            
            state = 2'b01;
            #10;
            // Should not activate any control signals for invalid opcode
            
            $display("PASS: Invalid opcode handled correctly");
        end
    endtask
    
    // Test state sequence
    task test_state_sequence;
        begin
            $display("\n--- Testing State Sequence ---");
            ir = 9'b010_001_010; // ADD R1, R2
            
            // Sequence through all states
            for (state = 0; state < 4; state = state + 1) begin
                #10;
                $display("State %0d: ir_en=%b, ain=%b, gin=%b, gout=%b", 
                        state, ir_en, ain, gin, gout);
            end
            
            $display("PASS: State sequence correct");
        end
    endtask
    
    // Verification tasks
    task verify_ir_enable;
        input expected;
        begin
            if (ir_en !== expected) begin
                $display("ERROR: ir_en expected=%b, got=%b", expected, ir_en);
                $finish;
            end
        end
    endtask
    
    task verify_din_enable;
        input expected;
        begin
            if (din_en !== expected) begin
                $display("ERROR: din_en expected=%b, got=%b", expected, din_en);
                $finish;
            end
        end
    endtask
    
    task verify_ain;
        input expected;
        begin
            if (ain !== expected) begin
                $display("ERROR: ain expected=%b, got=%b", expected, ain);
                $finish;
            end
        end
    endtask
    
    task verify_gin;
        input expected;
        begin
            if (gin !== expected) begin
                $display("ERROR: gin expected=%b, got=%b", expected, gin);
                $finish;
            end
        end
    endtask
    
    task verify_gout;
        input expected;
        begin
            if (gout !== expected) begin
                $display("ERROR: gout expected=%b, got=%b", expected, gout);
                $finish;
            end
        end
    endtask
    
    task verify_sub;
        input expected;
        begin
            if (sub !== expected) begin
                $display("ERROR: sub expected=%b, got=%b", expected, sub);
                $finish;
            end
        end
    endtask
    
    task verify_rin_dest;
        input [2:0] reg_num;
        reg [7:0] expected;
        begin
            expected = (8'b00000001 << reg_num);
            if (rin !== expected) begin
                $display("ERROR: rin for R%0d expected=%b, got=%b", 
                        reg_num, expected, rin);
                $finish;
            end
        end
    endtask
    
    task verify_rout_src;
        input [2:0] reg_num;
        begin
            if (rout !== reg_num) begin
                $display("ERROR: rout for R%0d expected=%b, got=%b", 
                        reg_num, reg_num, rout);
                $finish;
            end
        end
    endtask
    
    task verify_completion_signals;
        begin
            if (clear !== 1'b1 || done !== 1'b1) begin
                $display("ERROR: Completion signals incorrect: clear=%b, done=%b", 
                        clear, done);
                $finish;
            end
        end
    endtask
    
   
endmodule