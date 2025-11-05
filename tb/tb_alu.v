module tb_alu;
    // Inputs
    reg clock;
    reg ain;
    reg gin;
    reg sub;
    reg [15:0] buswires;
    
    // Outputs
    wire [15:0] aluout;
    wire [15:0]A,G;
    // Instantiate the Unit Under Test (UUT)
    alu uut (
        .clock(clock),
        .ain(ain),
        .gin(gin),
        .sub(sub),
        .buswires(buswires),
        .aluout(aluout),
        .A(A),
        .G(G)
    );
    
    // Clock generation
    initial begin
        clock = 0;
        forever #10 clock = ~clock; // 50MHz clock (20ns period)
    end
    
    // Test sequence
    initial begin
        // Initialize inputs
        ain = 0;
        gin = 0;
        sub = 0;
        buswires = 16'h0000;
        
        // Wait for global reset
        @(posedge clock);
        buswires = 16'd10;
        ain = 1 ;
        @(posedge clock);
        ain = 0 ;
        gin = 1 ;
        buswires = 16'd20;
        @(posedge clock);
        // sub
         @(posedge clock);
        buswires = 16'd50;
        
        ain = 1 ;
        @(posedge clock);
        ain = 0 ;
        gin = 1 ;
        sub = 1;
        buswires = 16'd10;
        @(posedge clock);
        //gin = 0 ;
        $display("\n=== ALU Testbench Complete ===");
        #50;
        $finish;
    end
    
    // Monitor to track signal changes
    initial begin
        $monitor("Time = %0t | Clock=%b | ain=%b, gin=%b, sub=%b | buswires=0x%h | aluout=0x%h", 
                 $time, clock, ain, gin, sub, buswires, aluout);
    end
    
   
endmodule