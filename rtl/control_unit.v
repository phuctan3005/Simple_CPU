module control_unit(
    input wire run,
    input wire resetn,
    input wire [8:0]ir,
    input wire [1:0]state,
    output reg ain,
    output reg gin,
    output reg sub,
    output reg [7:0]rin,
    output reg [7:0]rout,
    output reg gout,
    output reg din_en,
    output reg ir_en,
    output reg clear,
    output reg done
);

always @(*) begin
    //default value  
    ain = 0 ;
    gin = 0 ;
    sub  = 0 ;
    rin  = 8'd0 ;
    rout  = 8'd0 ;
    gout  = 0 ;
    din_en  = 0 ;
    ir_en  = 0;
    clear  = 1 ;
    done  = 1;
    if (!resetn) begin
        clear  = 1 ;// reset counter 
        done  = 1;
        ir_en  = 0;
    end else begin
        if (run) begin
            if (ir != 0) begin
                clear  = 0;
                done  = 0;
                //ir_en  = 1;
            end 
        end else begin
            clear  = 1;
            done  = 1;
        end
    end
    case(state)
        2'b00: begin //T0 
            ir_en  = 1;
        end
        2'b01: begin //T1
        ir_en  = 0;
            if (ir[8:6] == 3'b000) begin // mv
                case (ir[5:3])//rx_in 
                    3'b000: rin  = 8'b00000001;
                    3'b001: rin  = 8'b00000010;
                    3'b010: rin  = 8'b00000100;
                    3'b011: rin  = 8'b00001000;
                    3'b100: rin  = 8'b00010000;
                    3'b101: rin  = 8'b00100000;
                    3'b110: rin  = 8'b01000000;
                    3'b111: rin  = 8'b10000000; 
                    default :;                  
                endcase
                case (ir[2:0])//ry_out 
                    3'b000: rout  = 3'b000;
                    3'b001: rout  = 3'b001;
                    3'b010: rout  = 3'b010;
                    3'b011: rout  = 3'b011;
                    3'b100: rout  = 3'b100;
                    3'b101: rout  = 3'b101;
                    3'b110: rout  = 3'b110;
                    3'b111: rout  = 3'b111;                     
                    default :;                  
                endcase
                clear  = 1 ;// reset counter 
                done  = 1;
            end else if (ir[8:6] == 3'b001)begin //mvi
                din_en  = 1; 
                case (ir[5:3])//load in rx_in 
                    3'b000: rin  = 8'b00000001;
                    3'b001: rin  = 8'b00000010;
                    3'b010: rin  = 8'b00000100;
                    3'b011: rin  = 8'b00001000;
                    3'b100: rin  = 8'b00010000;
                    3'b101: rin  = 8'b00100000;
                    3'b110: rin  = 8'b01000000;
                    3'b111: rin  = 8'b10000000; 
                    default :;                  
                endcase
                clear  = 1 ;// reset counter 
                done  = 1;
            end else if (ir[8:6] == 3'b010)begin // add
                case (ir[5:3])//rx_out 
                    3'b000: rout  = 3'b000;
                    3'b001: rout  = 3'b001;
                    3'b010: rout  = 3'b010;
                    3'b011: rout  = 3'b011;
                    3'b100: rout  = 3'b100;
                    3'b101: rout  = 3'b101;
                    3'b110: rout  = 3'b110;
                    3'b111: rout  = 3'b111;                     
                    default :rout  = 3'b000;                 
                endcase
                ain  = 1; // Ain
                done  = 0;
            end else if (ir[8:6] == 3'b011)begin //sub
                case (ir[5:3])//rx_out 
                    3'b000: rout  = 3'b000;
                    3'b001: rout  = 3'b001;
                    3'b010: rout  = 3'b010;
                    3'b011: rout  = 3'b011;
                    3'b100: rout  = 3'b100;
                    3'b101: rout  = 3'b101;
                    3'b110: rout  = 3'b110;
                    3'b111: rout  = 3'b111;                     
                    default :;                  
                endcase     
                ain  = 1; // Ain
                done  = 0;
            end
        end
        2'b10: begin //T2
        ir_en  = 0;
            if (ir[8:6] == 3'b010)begin //add 
                case (ir[2:0])//ry_out 
                    3'b000: rout  = 3'b000;
                    3'b001: rout  = 3'b001;
                    3'b010: rout  = 3'b010;
                    3'b011: rout  = 3'b011;
                    3'b100: rout  = 3'b100;
                    3'b101: rout  = 3'b101;
                    3'b110: rout  = 3'b110;
                    3'b111: rout  = 3'b111;                     
                    default :rout  = 3'b000;                  
                endcase     
                gin  = 1;
                done  = 0;
            end else if (ir[8:6] == 3'b011)begin // sub    
                case (ir[2:0])//ry_out 
                    3'b000: rout  = 3'b000;
                    3'b001: rout  = 3'b001;
                    3'b010: rout  = 3'b010;
                    3'b011: rout  = 3'b011;
                    3'b100: rout  = 3'b100;
                    3'b101: rout  = 3'b101;
                    3'b110: rout  = 3'b110;
                    3'b111: rout  = 3'b111;                     
                    default :;                  
                endcase     
                gin  = 1;
                sub  = 1;
                done  = 0;
            end
        end
        2'b11: begin //T3
        ir_en  = 0;
            if (ir[8:6] == 3'b010)begin //add
                
                gout  = 1;
                case (ir[5:3])//rx_in 
                    3'b000: rin  = 8'b00000001;
                    3'b001: rin  = 8'b00000010;
                    3'b010: rin  = 8'b00000100;
                    3'b011: rin  = 8'b00001000;
                    3'b100: rin  = 8'b00010000;
                    3'b101: rin  = 8'b00100000;
                    3'b110: rin  = 8'b01000000;
                    3'b111: rin  = 8'b10000000; 
                    default :;                  
                endcase
                done  = 1;
                clear  = 1;
                
            end else if (ir[8:6] == 3'b011)begin //sub
                gout  = 1;
                case (ir[5:3])//rx_in 
                    3'b000: rin  = 8'b00000001;
                    3'b001: rin  = 8'b00000010;
                    3'b010: rin  = 8'b00000100;
                    3'b011: rin  = 8'b00001000;
                    3'b100: rin  = 8'b00010000;
                    3'b101: rin  = 8'b00100000;
                    3'b110: rin  = 8'b01000000;
                    3'b111: rin  = 8'b10000000; 
                    default :;                  
                endcase                
                done  = 1;
                clear  = 1;
            end
        end
    endcase
end
endmodule