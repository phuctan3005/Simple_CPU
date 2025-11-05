`timescale 1ns/1ps
module tb_rg;

    // Khai báo tín hiệu kết nối với module DUT (Device Under Test)
    reg r_in;
    reg clock;
    reg [15:0] buswires;
    wire [15:0] r;

    // Gọi module cần kiểm tra
    register uut (
        .r_in(r_in),
        .clock(clock),
        .buswires(buswires),
        .r(r)
    );

    // Tạo xung clock (chu kỳ 10ns)
    initial begin
        clock = 0;
        forever #5 clock = ~clock;
    end

    // Kịch bản mô phỏng
    initial begin
        // Bắt đầu mô phỏng
        $display("Start simulation");
        $monitor("Time=%0t | r_in=%b | buswires=%h | r=%h", $time, r_in, buswires, r);

        // Khởi tạo
        r_in = 0;
        buswires = 16'h0000;
        #10;

        // Reset (r_in = 0)
        r_in = 0;
        #10;

        // Bắt đầu ghi dữ liệu (r_in = 1)
        r_in = 1;
        buswires = 16'h1234;
        #10;

        buswires = 16'hABCD;
        #10;

        // Reset lại thanh ghi
        r_in = 0;
        #10;

        // Ghi tiếp dữ liệu khác
        r_in = 1;
        buswires = 16'h55AA;
        #10;

        // Kết thúc mô phỏng
        #20;
        $display("End simulation");
        $finish;
    end

endmodule
