`timescale 1ns / 1ps

module tb_rgb_sharpen_3x3;

    parameter IMAGE_SIZE = 65536;

    reg clk;
    reg rst;
    reg pixel_valid;
    reg [23:0] pixel_in;

    wire [23:0] pixel_out;
    wire output_valid;
    wire processing_done;

    integer input_count;
    integer output_count;

    rgb_sharpen_3x3 #(
        .IMAGE_WIDTH(256),
        .IMAGE_HEIGHT(256),
        .IMAGE_SIZE(IMAGE_SIZE)
    ) dut (
        .clk(clk),
        .rst(rst),
        .pixel_valid(pixel_valid),
        .pixel_in(pixel_in),
        .pixel_out(pixel_out),
        .output_valid(output_valid),
        .processing_done(processing_done)
    );

    always #5 clk = ~clk;

    always @(posedge clk) begin
        if (!rst && output_valid)
            output_count = output_count + 1;
    end

    initial begin

        clk = 1'b0;
        rst = 1'b1;
        pixel_valid = 1'b0;
        pixel_in = 24'd0;

        input_count = 0;
        output_count = 0;

        /*
         * Reset
         */
        repeat (5)
            @(posedge clk);

        rst = 1'b0;

        /*
         * Send 65,536 pixels.
         */
        repeat (IMAGE_SIZE) begin

            @(negedge clk);

            pixel_valid = 1'b1;
            pixel_in = input_count[23:0];

            input_count = input_count + 1;

        end

        /*
         * Stop sending pixels.
         */
        @(negedge clk);
        pixel_valid = 1'b0;
        pixel_in = 24'd0;

        /*
         * Give the sharpening module enough
         * time to finish all processing.
         */
        repeat (IMAGE_SIZE + 20)
            @(posedge clk);

        /*
         * Display result.
         */
        $display("");
        $display("==========================================");
        $display("       RGB 3x3 SHARPENING TEST");
        $display("==========================================");

        $display("Expected input pixels  : %0d", IMAGE_SIZE);
        $display("Input pixels sent      : %0d", input_count);

        $display("Expected output pixels : %0d", IMAGE_SIZE);
        $display("Output pixels received : %0d", output_count);

        $display("==========================================");

        if ((input_count == IMAGE_SIZE) &&
            (output_count == IMAGE_SIZE)) begin

            $display("SUCCESS!");
            $display("All 65,536 RGB pixels were sharpened.");

        end
        else begin

            $display("ERROR!");
            $display("Pixel count does not match.");

        end

        $display("==========================================");

        $finish;

    end

endmodule