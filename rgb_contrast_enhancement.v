module rgb_contrast_enhancement #(
    parameter LOW_LIMIT  = 30,
    parameter HIGH_LIMIT = 220
)(
    input  wire        clk,
    input  wire        rst,

    input  wire        pixel_valid,
    input  wire [23:0] pixel_in,

    output reg  [23:0] pixel_out,
    output reg         output_valid
);

    reg [7:0] red_in;
    reg [7:0] green_in;
    reg [7:0] blue_in;

    reg [15:0] red_enhanced;
    reg [15:0] green_enhanced;
    reg [15:0] blue_enhanced;

    always @(posedge clk) begin

        if (rst) begin

            pixel_out    <= 24'd0;
            output_valid <= 1'b0;

        end
        else begin

            output_valid <= 1'b0;

            if (pixel_valid) begin

                // =================================
                // Separate RGB channels
                // =================================

                red_in   = pixel_in[23:16];
                green_in = pixel_in[15:8];
                blue_in  = pixel_in[7:0];


                // =================================
                // RED enhancement
                // =================================

                if (red_in <= LOW_LIMIT)
                    red_enhanced = 16'd0;

                else if (red_in >= HIGH_LIMIT)
                    red_enhanced = 16'd255;

                else
                    red_enhanced =
                        ((red_in - LOW_LIMIT) * 16'd255) /
                        (HIGH_LIMIT - LOW_LIMIT);


                // =================================
                // GREEN enhancement
                // =================================

                if (green_in <= LOW_LIMIT)
                    green_enhanced = 16'd0;

                else if (green_in >= HIGH_LIMIT)
                    green_enhanced = 16'd255;

                else
                    green_enhanced =
                        ((green_in - LOW_LIMIT) * 16'd255) /
                        (HIGH_LIMIT - LOW_LIMIT);


                // =================================
                // BLUE enhancement
                // =================================

                if (blue_in <= LOW_LIMIT)
                    blue_enhanced = 16'd0;

                else if (blue_in >= HIGH_LIMIT)
                    blue_enhanced = 16'd255;

                else
                    blue_enhanced =
                        ((blue_in - LOW_LIMIT) * 16'd255) /
                        (HIGH_LIMIT - LOW_LIMIT);


                // =================================
                // Recombine RGB
                // =================================

                pixel_out[23:16] <= red_enhanced[7:0];
                pixel_out[15:8]  <= green_enhanced[7:0];
                pixel_out[7:0]   <= blue_enhanced[7:0];

                output_valid <= 1'b1;

            end
        end
    end

endmodule
