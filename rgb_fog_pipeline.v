module rgb_fog_pipeline #(
    parameter IMAGE_SIZE = 65536
)(
    input  wire        clk,
    input  wire        rst,
    input  wire        start,

    output wire [23:0] pixel_out,
    output wire        output_valid,
    output wire        image_done
);

    // ==========================================
    // Signals between image memory and enhancer
    // ==========================================

    wire [23:0] memory_pixel;
    wire        memory_valid;
    wire        memory_done;


    // ==========================================
    // RGB IMAGE MEMORY
    // ==========================================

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


    // ==========================================
    // RGB CONTRAST / FOG ENHANCEMENT
    // ==========================================

    rgb_contrast_enhancement contrast_unit (

        .clk(clk),
        .rst(rst),

        .pixel_valid(memory_valid),
        .pixel_in(memory_pixel),

        .pixel_out(pixel_out),
        .output_valid(output_valid)
    );


    // ==========================================
    // IMAGE COMPLETE SIGNAL
    // ==========================================

    assign image_done = memory_done;

endmodule
