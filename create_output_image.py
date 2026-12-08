from PIL import Image

IMAGE_WIDTH = 256
IMAGE_HEIGHT = 256
IMAGE_SIZE = IMAGE_WIDTH * IMAGE_HEIGHT

input_file = r"fog_rgb_imageprocessing.sim\sim_1\behav\xsim\output_pixels.mem"
output_file = "output_final.png"

# Read processed RGB pixels
with open(input_file, "r") as f:
    lines = [line.strip() for line in f if line.strip()]

print("Pixels found:", len(lines))

# Verify pixel count
if len(lines) != IMAGE_SIZE:
    raise ValueError(
        f"Expected {IMAGE_SIZE} pixels, but found {len(lines)}"
    )

pixels = []

for i, value in enumerate(lines):

    # Each pixel must contain exactly 6 hexadecimal characters
    if len(value) != 6:
        raise ValueError(
            f"Invalid RGB value at pixel {i}: {value}"
        )

    try:
        rgb_value = int(value, 16)
    except ValueError:
        raise ValueError(
            f"Invalid hexadecimal value at pixel {i}: {value}"
        )

    red = (rgb_value >> 16) & 0xFF
    green = (rgb_value >> 8) & 0xFF
    blue = rgb_value & 0xFF

    pixels.append((red, green, blue))

# Create 256 x 256 RGB image
image = Image.new(
    "RGB",
    (IMAGE_WIDTH, IMAGE_HEIGHT)
)

image.putdata(pixels)

# Save final PNG
image.save(output_file)

print("==========================================")
print("       OUTPUT IMAGE CREATED")
print("==========================================")
print("Resolution :", IMAGE_WIDTH, "x", IMAGE_HEIGHT)
print("Mode       :", image.mode)
print("Pixels     :", len(pixels))
print("Output     :", output_file)
print("==========================================")