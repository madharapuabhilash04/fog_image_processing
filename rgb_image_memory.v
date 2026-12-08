module rgb_image_memory #(
    parameter IMAGE_SIZE = 65536
)(
    input  wire        clk,
    input  wire        rst,
    input  wire        start,

    output reg [23:0]  pixel_out,
    output reg         pixel_valid,
    output reg         image_done
);

    // 24-bit RGB image memory
    reg [23:0] image_mem [0:IMAGE_SIZE-1];

    integer address;

    // Load the automatically generated RGB image
    initial begin
        $readmemh("input_pixels.mem", image_mem);
      

    #1;
    $display("MEMORY CHECK:");
    $display("image_mem[0] = %06h", image_mem[0]);
    $display("image_mem[1] = %06h", image_mem[1]);
    $display("image_mem[2] = %06h", image_mem[2]);

    end

    always @(posedge clk) begin

        if (rst) begin

            address     <= 0;
            pixel_out   <= 24'd0;
            pixel_valid <= 1'b0;
            image_done  <= 1'b0;

        end
        else begin

            pixel_valid <= 1'b0;

            if (start && !image_done) begin

                if (address < IMAGE_SIZE) begin

                    pixel_out   <= image_mem[address];
                    pixel_valid <= 1'b1;

                    if (address == IMAGE_SIZE - 1) begin
                        image_done <= 1'b1;
                    end

                    address <= address + 1;

                end
                else begin

                    pixel_valid <= 1'b0;
                    image_done  <= 1'b1;

                end
            end
        end
    end

endmodule