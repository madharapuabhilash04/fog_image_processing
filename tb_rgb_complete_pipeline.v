`timescale 1ns / 1ps

module tb_rgb_complete_pipeline;

    parameter IMAGE_SIZE = 65536;

    reg clk;
    reg rst;
    reg start;

    wire [23:0] pixel_out;
    wire        output_valid;
    wire        image_done;

    integer output_count;
    integer output_file;

    rgb_complete_pipeline #(
        .IMAGE_SIZE(65536),
        .IMAGE_WIDTH(256),
        .IMAGE_HEIGHT(256)
    ) dut (
        .clk(clk),
        .rst(rst),
        .start(start),

        .pixel_out(pixel_out),
        .output_valid(output_valid),
        .image_done(image_done)
    );

    always #5 clk = ~clk;

    // Save every processed RGB pixel
    always @(posedge clk) begin
        if (!rst && output_valid) begin
            output_count = output_count + 1;

            // Write 24-bit RGB value as 6 hexadecimal characters
            $fwrite(output_file, "%06h\n", pixel_out);
        end
    end

    initial begin

        clk = 1'b0;
        rst = 1'b1;
        start = 1'b0;

        output_count = 0;

        // Open output file
        output_file = $fopen("output_pixels.mem", "w");

        if (output_file == 0) begin
            $display("ERROR: Could not open output_pixels.mem");
            $finish;
        end

        // Reset
        repeat (5)
            @(posedge clk);

        rst = 1'b0;

        // Start image processing
        @(negedge clk);
        start = 1'b1;

        // Wait until complete image has been processed
        wait(image_done == 1'b1);

        // Allow final output pixel to be counted
        repeat (5)
            @(posedge clk);

        start = 1'b0;

        // Close output file
        $fclose(output_file);

        // Display results
        $display("");
        $display("==========================================");
        $display("       COMPLETE RGB PIPELINE TEST");
        $display("==========================================");

        $display("Expected pixels : %0d", IMAGE_SIZE);
        $display("Output pixels   : %0d", output_count);

        $display("Output file     : output_pixels.mem");

        $display("==========================================");

        if (output_count == IMAGE_SIZE) begin

            $display("SUCCESS!");
            $display("All 65,536 RGB pixels passed through");
            $display("fog enhancement + 3x3 sharpening.");
            $display("RGB pixel data saved successfully.");

        end
        else begin

            $display("ERROR!");
            $display("Output pixel count does not match.");

        end

        $display("==========================================");

        $finish;

    end

endmodule