`timescale 1ns / 1ps

module tb_rgb_contrast_enhancement;

    reg clk;
    reg rst;
    reg pixel_valid;
    reg [23:0] pixel_in;

    wire [23:0] pixel_out;
    wire output_valid;

    // ==========================================
    // DUT
    // ==========================================

    rgb_contrast_enhancement dut (
        .clk(clk),
        .rst(rst),
        .pixel_valid(pixel_valid),
        .pixel_in(pixel_in),
        .pixel_out(pixel_out),
        .output_valid(output_valid)
    );


    // ==========================================
    // CLOCK
    // ==========================================

    always #5 clk = ~clk;


    // ==========================================
    // TEST
    // ==========================================

    initial begin

        clk = 1'b0;
        rst = 1'b1;
        pixel_valid = 1'b0;
        pixel_in = 24'd0;


        // Reset
        #20;

        rst = 1'b0;


        // ======================================
        // TEST 1
        // Black
        // RGB = 0,0,0
        // ======================================

        #10;

        pixel_in = 24'h000000;
        pixel_valid = 1'b1;

        #10;

        pixel_valid = 1'b0;


        // ======================================
        // TEST 2
        // White
        // RGB = 255,255,255
        // ======================================

        #10;

        pixel_in = 24'hFFFFFF;
        pixel_valid = 1'b1;

        #10;

        pixel_valid = 1'b0;


        // ======================================
        // TEST 3
        // Middle value
        // RGB = 128,128,128
        // ======================================

        #10;

        pixel_in = 24'h808080;
        pixel_valid = 1'b1;

        #10;

        pixel_valid = 1'b0;


        // ======================================
        // TEST 4
        // Red
        // ======================================

        #10;

        pixel_in = 24'hFF0000;
        pixel_valid = 1'b1;

        #10;

        pixel_valid = 1'b0;


        // ======================================
        // TEST 5
        // Green
        // ======================================

        #10;

        pixel_in = 24'h00FF00;
        pixel_valid = 1'b1;

        #10;

        pixel_valid = 1'b0;


        // ======================================
        // TEST 6
        // Blue
        // ======================================

        #10;

        pixel_in = 24'h0000FF;
        pixel_valid = 1'b1;

        #10;

        pixel_valid = 1'b0;


        #30;

        $finish;

    end


    // ==========================================
    // DISPLAY RESULTS
    // ==========================================

    always @(posedge clk) begin

        if (output_valid) begin

            $display(
                "Input RGB = %h   Output RGB = %h",
                pixel_in,
                pixel_out
            );

        end

    end

endmodule
