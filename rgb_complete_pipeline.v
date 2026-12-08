module rgb_complete_pipeline #(
    parameter IMAGE_SIZE   = 65536,
    parameter IMAGE_WIDTH  = 256,
    parameter IMAGE_HEIGHT = 256
)(
    input  wire        clk,
    input  wire        rst,
    input  wire        start,

    output wire [23:0] pixel_out,
    output wire        output_valid,
    output wire        image_done
);

    /*
     * ==========================================
     * Stage 1: RGB image memory
     * ==========================================
     */

    wire [23:0] memory_pixel;
    wire        memory_valid;
    wire        memory_done;

    rgb_image_memory #(
        .IMAGE_SIZE(IMAGE_SIZE)
    ) image_memory (
        .clk(clk),
        .rst(rst),
        .start(start),

        .pixel_out(memory_pixel),
        .pixel_valid(memory_valid),
        .image_done(memory_done)
    );


    /*
     * ==========================================
     * Stage 2: RGB fog / contrast enhancement
     * ==========================================
     */

    wire [23:0] enhanced_pixel;
    wire        enhanced_valid;

    rgb_contrast_enhancement contrast_unit (
        .clk(clk),
        .rst(rst),

        .pixel_valid(memory_valid),
        .pixel_in(memory_pixel),

        .pixel_out(enhanced_pixel),
        .output_valid(enhanced_valid)
    );


    /*
     * ==========================================
     * Stage 3: 3x3 RGB sharpening
     * ==========================================
     */

    wire [23:0] sharpened_pixel;
    wire        sharpened_valid;
    wire        sharpened_done;

    rgb_sharpen_3x3 #(
        .IMAGE_WIDTH(IMAGE_WIDTH),
        .IMAGE_HEIGHT(IMAGE_HEIGHT),
        .IMAGE_SIZE(IMAGE_SIZE)
    ) sharpening_unit (
        .clk(clk),
        .rst(rst),

        .pixel_valid(enhanced_valid),
        .pixel_in(enhanced_pixel),

        .pixel_out(sharpened_pixel),
        .output_valid(sharpened_valid),
        .processing_done(sharpened_done)
    );


    /*
     * ==========================================
     * Final outputs
     * ==========================================
     */

    assign pixel_out    = sharpened_pixel;
    assign output_valid = sharpened_valid;

    /*
     * Important:
     *
     * The image is considered completely finished
     * only after the sharpening stage has processed
     * all 65,536 pixels.
     */

    assign image_done = sharpened_done;

endmodule