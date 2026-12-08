from PIL import Image, ImageDraw

# Input and output image paths
input_path = r"C:\Users\RGUKT\fog_project\input_256x256.png"

output_path = r"C:\Users\RGUKT\fog_rgb_imageprocessing\output_final.png"

# Open both images
input_image = Image.open(input_path).convert("RGB")
output_image = Image.open(output_path).convert("RGB")

# Resize both to the same dimensions
input_image = input_image.resize((256, 256))
output_image = output_image.resize((256, 256))

# Create comparison canvas
canvas = Image.new("RGB", (512, 290), "white")

# Paste images side by side
canvas.paste(input_image, (0, 34))
canvas.paste(output_image, (256, 34))

# Add labels
draw = ImageDraw.Draw(canvas)

draw.text((80, 10), "INPUT IMAGE", fill="black")
draw.text((330, 10), "FPGA OUTPUT", fill="black")

# Save comparison image
canvas.save("input_vs_output.png")

print("===================================")
print("IMAGE COMPARISON CREATED")
print("===================================")
print("Input resolution :", input_image.size)
print("Output resolution:", output_image.size)
print("Comparison file  : input_vs_output.png")
print("===================================")

# Display both images in one window
canvas.show()