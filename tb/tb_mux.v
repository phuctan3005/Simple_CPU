module tb_mux;
    // Inputs
    reg [15:0] r0, r1, r2, r3, r4, r5, r6, r7;
    reg [15:0] din;
    reg [15:0] aluout;
    reg [2:0] rout;
    reg din_en;
    reg gout;
    
    // Output
    wire [15:0] buswires;
    
    // Instantiate the Unit Under Test (UUT)
    mux uut (
        .r0(r0),
        .r1(r1),
        .r2(r2),
        .r3(r3),
        .r4(r4),
        .r5(r5),
        .r6(r6),
        .r7(r7),
        .din(din),
        .aluout(aluout),
        .rout(rout),
        .din_en(din_en),
        .gout(gout),
        .buswires(buswires)
    );
    
    // Test sequence
    initial begin
        // Initialize all inputs
        r0 = 16'h0000;
        r1 = 16'h1111;
        r2 = 16'h2222;
        r3 = 16'h3333;
        r4 = 16'h4444;
        r5 = 16'h5555;
        r6 = 16'h6666;
        r7 = 16'h7777;
        din = 16'hDDDD;
        aluout = 16'hAAAA;
        rout = 3'b000;
        din_en = 0;
        gout = 0;
        
        // Wait for initial stabilization
        #10;
        
        $display("=== Starting MUX Testbench ===");
        
        // Test 1: Priority test - gout has highest priority
        $display("\nTest 1: Testing gout priority");
        gout = 1;
        din_en = 1;
        rout = 3'b001;
        #10;
        if (buswires === 16'hAAAA)
            $display("PASS: gout has highest priority - output = 0xAAAA");
        else
            $display("FAIL: Expected 0xAAAA, got 0x%h", buswires);
        
        // Test 2: din_en has medium priority
        $display("\nTest 2: Testing din_en priority");
        gout = 0;
        din_en = 1;
        rout = 3'b010;
        #10;
        if (buswires === 16'hDDDD)
            $display("PASS: din_en has medium priority - output = 0xDDDD");
        else
            $display("FAIL: Expected 0xDDDD, got 0x%h", buswires);
        
        // Test 3: rout selection when gout=0 and din_en=0
        $display("\nTest 3: Testing rout selection");
        gout = 0;
        din_en = 0;
        
        // Test all rout cases
        rout = 3'b000; #10;
        if (buswires === 16'h0000) $display("PASS: rout=000 -> r0 = 0x0000");
        else $display("FAIL: rout=000, Expected 0x0000, got 0x%h", buswires);
        
        rout = 3'b001; #10;
        if (buswires === 16'h1111) $display("PASS: rout=001 -> r1 = 0x1111");
        else $display("FAIL: rout=001, Expected 0x1111, got 0x%h", buswires);
        
        rout = 3'b010; #10;
        if (buswires === 16'h2222) $display("PASS: rout=010 -> r2 = 0x2222");
        else $display("FAIL: rout=010, Expected 0x2222, got 0x%h", buswires);
        
        rout = 3'b011; #10;
        if (buswires === 16'h3333) $display("PASS: rout=011 -> r3 = 0x3333");
        else $display("FAIL: rout=011, Expected 0x3333, got 0x%h", buswires);
        
        rout = 3'b100; #10;
        if (buswires === 16'h4444) $display("PASS: rout=100 -> r4 = 0x4444");
        else $display("FAIL: rout=100, Expected 0x4444, got 0x%h", buswires);
        
        rout = 3'b101; #10;
        if (buswires === 16'h5555) $display("PASS: rout=101 -> r5 = 0x5555");
        else $display("FAIL: rout=101, Expected 0x5555, got 0x%h", buswires);
        
        rout = 3'b110; #10;
        if (buswires === 16'h6666) $display("PASS: rout=110 -> r6 = 0x6666");
        else $display("FAIL: rout=110, Expected 0x6666, got 0x%h", buswires);
        
        rout = 3'b111; #10;
        if (buswires === 16'h7777) $display("PASS: rout=111 -> r7 = 0x7777");
        else $display("FAIL: rout=111, Expected 0x7777, got 0x%h", buswires);
        
        // Test 4: Change inputs dynamically
        $display("\nTest 4: Testing dynamic input changes");
        gout = 0;
        din_en = 0;
        rout = 3'b001;
        r1 = 16'h9999;
        #10;
        if (buswires === 16'h9999)
            $display("PASS: Dynamic input change detected - r1 = 0x9999");
        else
            $display("FAIL: Expected 0x9999, got 0x%h", buswires);
        
        // Test 5: All control signals low
        $display("\nTest 5: Testing all control signals low");
        gout = 0;
        din_en = 0;
        rout = 3'b000;
        #10;
        if (buswires === 16'h0000)
            $display("PASS: All controls low -> r0 = 0x0000");
        else
            $display("FAIL: Expected 0x0000, got 0x%h", buswires);
        
        // Test 6: Mixed priority scenarios
        $display("\nTest 6: Testing mixed priority scenarios");
        
        // Scenario 1: Only gout active
        gout = 1; din_en = 0; rout = 3'b011;
        #10;
        if (buswires === 16'hAAAA) $display("PASS: Only gout active -> aluout");
        else $display("FAIL: Only gout, Expected 0xAAAA, got 0x%h", buswires);
        
        // Scenario 2: Only din_en active  
        gout = 0; din_en = 1; rout = 3'b101;
        #10;
        if (buswires === 16'hDDDD) $display("PASS: Only din_en active -> din");
        else $display("FAIL: Only din_en, Expected 0xDDDD, got 0x%h", buswires);
        
        // Scenario 3: Only rout active
        gout = 0; din_en = 0; rout = 3'b110;
        #10;
        if (buswires === 16'h6666) $display("PASS: Only rout active -> r6");
        else $display("FAIL: Only rout, Expected 0x6666, got 0x%h", buswires);
        
        $display("\n=== MUX Testbench Complete ===");
        #10;
        $finish;
    end
    
    // Monitor to track signal changes
    initial begin
        $monitor("Time = %0t | gout=%b, din_en=%b, rout=%b | buswires=0x%h", 
                 $time, gout, din_en, rout, buswires);
    end
    
   
endmodule