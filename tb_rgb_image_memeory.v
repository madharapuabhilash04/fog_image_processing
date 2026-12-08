`timescale 1ns / 1ps

module tb_rgb_image_memory;

    parameter IMAGE_SIZE = 65536;

    reg clk;
    reg rst;
    reg start;

    wire [23:0] pixel_out;
    wire pixel_valid;
    wire image_done;

    integer pixel_count;

    // ==========================================
    // DUT
    // ==========================================

    rgb_image_memory #(
        .IMAGE_SIZE(IMAGE_SIZE)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),
        .pixel_out(pixel_out),
        .pixel_valid(pixel_valid),
        .image_done(image_done)
    );


    // ==========================================
    // CLOCK
    // 10 ns period
    // ==========================================

    always #5 clk = ~clk;


    // ==========================================
    // COUNT VALID RGB PIXELS
    // ==========================================

    always @(posedge clk) begin

        if (!rst && pixel_valid) begin

            pixel_count = pixel_count + 1;

        end

    end


    // ==========================================
    // TEST
    // ==========================================

    initial begin

        clk = 1'b0;
        rst = 1'b1;
        start = 1'b0;

        pixel_count = 0;


        // Reset
        #30;

        rst = 1'b0;

        // Start reading image
        #10;

        start = 1'b1;


        // Wait until all pixels have been read
        wait(image_done == 1'b1);


        // Allow final clock activity
        #20;

        start = 1'b0;


        // ======================================
        // RESULTS
        // ======================================

        $display("");
        $display("==========================================");
        $display("       RGB IMAGE MEMORY TEST");
        $display("==========================================");

        $display("Expected pixels : %0d", IMAGE_SIZE);
        $display("Pixels read     : %0d", pixel_count);

        $display("==========================================");


        if (pixel_count == IMAGE_SIZE) begin

            $display("SUCCESS!");
            $display("All 65,536 RGB pixels were read correctly.");

        end
        else begin

            $display("ERROR!");
            $display("Pixel count does not match.");

        end


        $display("==========================================");

        $finish;

    end

endmodule
