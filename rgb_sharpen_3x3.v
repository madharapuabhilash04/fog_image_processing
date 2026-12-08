module rgb_sharpen_3x3 #(
    parameter IMAGE_WIDTH  = 256,
    parameter IMAGE_HEIGHT = 256,
    parameter IMAGE_SIZE   = 65536
)(
    input  wire        clk,
    input  wire        rst,

    input  wire        pixel_valid,
    input  wire [23:0] pixel_in,

    output reg  [23:0] pixel_out,
    output reg         output_valid,
    output reg         processing_done
);

    /*
     * Full RGB frame buffer.
     *
     * 65536 pixels × 24 bits
     *
     * This makes the 3×3 neighborhood unambiguous and
     * lets us verify the sharpening algorithm first.
     */

    reg [23:0] frame_mem [0:IMAGE_SIZE-1];

    integer input_count;

    integer process_row;
    integer process_col;
    integer process_count;

    integer red_value;
    integer green_value;
    integer blue_value;

    integer center_address;
    integer top_address;
    integer bottom_address;

    integer left_address;
    integer right_address;

    integer top_left_address;
    integer top_right_address;

    integer bottom_left_address;
    integer bottom_right_address;

    reg [23:0] center_pixel;
    reg [23:0] top_pixel;
    reg [23:0] bottom_pixel;
    reg [23:0] left_pixel;
    reg [23:0] right_pixel;

    reg [23:0] top_left_pixel;
    reg [23:0] top_right_pixel;
    reg [23:0] bottom_left_pixel;
    reg [23:0] bottom_right_pixel;

    reg processing;

    always @(posedge clk) begin

        if (rst) begin

            input_count    <= 0;

            process_row    <= 0;
            process_col    <= 0;
            process_count  <= 0;

            pixel_out      <= 24'd0;
            output_valid   <= 1'b0;
            processing_done <= 1'b0;

            processing     <= 1'b0;

        end
        else begin

            output_valid <= 1'b0;

            /*
             * --------------------------------------------------
             * STEP 1: Capture the complete RGB image
             * --------------------------------------------------
             */

            if (!processing && !processing_done) begin

                if (pixel_valid) begin

                    frame_mem[input_count] <= pixel_in;

                    if (input_count == IMAGE_SIZE - 1) begin

                        input_count <= input_count;

                        processing <= 1'b1;

                        process_row   <= 0;
                        process_col   <= 0;
                        process_count <= 0;

                    end
                    else begin

                        input_count <= input_count + 1;

                    end

                end

            end

            /*
             * --------------------------------------------------
             * STEP 2: Process the complete image
             * --------------------------------------------------
             */

            else if (processing && !processing_done) begin

                /*
                 * Current pixel address
                 */

                center_address =
                    (process_row * IMAGE_WIDTH) + process_col;

                center_pixel = frame_mem[center_address];

                /*
                 * Border pixels:
                 *
                 * We keep the original pixel.
                 *
                 * This avoids undefined 3×3 neighborhoods
                 * at the image boundary.
                 */

                if ((process_row == 0) ||
                    (process_row == IMAGE_HEIGHT - 1) ||
                    (process_col == 0) ||
                    (process_col == IMAGE_WIDTH - 1)) begin

                    pixel_out <= center_pixel;

                end

                /*
                 * Interior pixels:
                 *
                 * Sharpening kernel:
                 *
                 *     0  -1   0
                 *    -1   5  -1
                 *     0  -1   0
                 */

                else begin

                    top_address =
                        ((process_row - 1) * IMAGE_WIDTH)
                        + process_col;

                    bottom_address =
                        ((process_row + 1) * IMAGE_WIDTH)
                        + process_col;

                    left_address =
                        (process_row * IMAGE_WIDTH)
                        + (process_col - 1);

                    right_address =
                        (process_row * IMAGE_WIDTH)
                        + (process_col + 1);

                    top_left_address =
                        ((process_row - 1) * IMAGE_WIDTH)
                        + (process_col - 1);

                    top_right_address =
                        ((process_row - 1) * IMAGE_WIDTH)
                        + (process_col + 1);

                    bottom_left_address =
                        ((process_row + 1) * IMAGE_WIDTH)
                        + (process_col - 1);

                    bottom_right_address =
                        ((process_row + 1) * IMAGE_WIDTH)
                        + (process_col + 1);

                    top_pixel         = frame_mem[top_address];
                    bottom_pixel      = frame_mem[bottom_address];

                    left_pixel        = frame_mem[left_address];
                    right_pixel       = frame_mem[right_address];

                    top_left_pixel    = frame_mem[top_left_address];
                    top_right_pixel   = frame_mem[top_right_address];

                    bottom_left_pixel  = frame_mem[bottom_left_address];
                    bottom_right_pixel = frame_mem[bottom_right_address];

                    /*
                     * RGB sharpening.
                     *
                     * The diagonal pixels are intentionally
                     * not used by this particular kernel.
                     */

                    red_value =
                        (center_pixel[23:16] * 5)
                        - top_pixel[23:16]
                        - bottom_pixel[23:16]
                        - left_pixel[23:16]
                        - right_pixel[23:16];

                    green_value =
                        (center_pixel[15:8] * 5)
                        - top_pixel[15:8]
                        - bottom_pixel[15:8]
                        - left_pixel[15:8]
                        - right_pixel[15:8];

                    blue_value =
                        (center_pixel[7:0] * 5)
                        - top_pixel[7:0]
                        - bottom_pixel[7:0]
                        - left_pixel[7:0]
                        - right_pixel[7:0];

                    /*
                     * Clamp RED.
                     */

                    if (red_value < 0)
                        red_value = 0;
                    else if (red_value > 255)
                        red_value = 255;

                    /*
                     * Clamp GREEN.
                     */

                    if (green_value < 0)
                        green_value = 0;
                    else if (green_value > 255)
                        green_value = 255;

                    /*
                     * Clamp BLUE.
                     */

                    if (blue_value < 0)
                        blue_value = 0;
                    else if (blue_value > 255)
                        blue_value = 255;

                    pixel_out[23:16] <= red_value;
                    pixel_out[15:8]  <= green_value;
                    pixel_out[7:0]   <= blue_value;

                end

                /*
                 * One valid output pixel.
                 */

                output_valid <= 1'b1;

                /*
                 * Move to the next pixel.
                 */

                if (process_col == IMAGE_WIDTH - 1) begin

                    process_col <= 0;

                    if (process_row == IMAGE_HEIGHT - 1) begin

                        process_row <= process_row;

                        processing <= 1'b0;

                        processing_done <= 1'b1;

                    end
                    else begin

                        process_row <= process_row + 1;

                    end

                end
                else begin

                    process_col <= process_col + 1;

                end

                process_count <= process_count + 1;

            end

        end

    end

endmodule