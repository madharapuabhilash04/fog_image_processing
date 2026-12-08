`timescale 1ns / 1ps

module tb_rgb_fog_pipeline;

    parameter IMAGE_SIZE = 65536;

    reg clk;
    reg rst;
    reg start;

    wire [23:0] pixel_out;
    wire output_valid;
    wire image_done;

    integer output_count;


    // ==========================================
    // DUT
    // ==========================================

    rgb_fog_pipeline #(
        .IMAGE_SIZE(IMAGE_SIZE)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),

        .pixel_out(pixel_out),
        .output_valid(output_valid),
        .image_done(image_done)
    );


    // ==========================================
    // CLOCK
    // ==========================================

    always #5 clk = ~clk;


    // ==========================================
    // COUNT OUTPUT PIXELS
    // ==========================================

    always @(posedge clk) begin

        if (!rst && output_valid) begin

            output_count = output_count + 1;

        end

    end


    // ==========================================
    // TEST
    // ==========================================

    initial begin

        clk = 1'b0;
        rst = 1'b1;
        start = 1'b0;

        output_count = 0;


        // --------------------------------------
        // Reset
        // --------------------------------------

        #30;

        rst = 1'b0;


        // --------------------------------------
        // Start complete image processing
        // --------------------------------------

        #10;

        start = 1'b1;


        // --------------------------------------
        // Wait for complete image
        // --------------------------------------

    wait(image_done == 1'b1);

// Allow the final pixel to pass through
repeat (3) @(posedge clk);

start = 1'b0;


        // ======================================
        // RESULTS
        // ======================================

        $display("");
        $display("==========================================");
        $display("       FULL RGB FOG PIPELINE TEST");
        $display("==========================================");

        $display("Expected pixels : %0d", IMAGE_SIZE);
        $display("Output pixels   : %0d", output_count);

        $display("==========================================");


        if (output_count == IMAGE_SIZE) begin

            $display("SUCCESS!");
            $display("All 65,536 RGB pixels were enhanced.");

        end
        else begin

            $display("ERROR!");
            $display("Output pixel count does not match.");

        end


        $display("==========================================");

        $finish;

    end

endmodule
