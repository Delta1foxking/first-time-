# This creates your FOX icon automatically - no image upload needed
from PIL import Image, ImageDraw

size = 1024
img = Image.new("RGB", (size, size), (5, 5, 16))
draw = ImageDraw.Draw(img)

# Fox face - orange
draw.polygon([(512, 150), (150, 350), (350, 550)], fill=(255, 120, 0))
draw.polygon([(512, 150), (874, 350), (674, 550)], fill=(255, 120, 0))
# Inner ears - white
draw.polygon([(512, 220), (220, 360), (360, 520)], fill=(255, 255, 255))
draw.polygon([(512, 220), (804, 360), (664, 520)], fill=(255, 255, 255))
# Face
draw.ellipse([180, 300, 844, 900], fill=(255, 140, 0))
# White cheeks
draw.ellipse([220, 550, 804, 920], fill=(255, 255, 255))
# Eyes - cyan JARVIS style
draw.ellipse([320, 450, 430, 560], fill=(0, 255, 255))
draw.ellipse([594, 450, 704, 560], fill=(0, 255, 255))
draw.ellipse([350, 480, 400, 530], fill=(0, 0, 0))
draw.ellipse([624, 480, 674, 530], fill=(0, 0, 0))
# Nose
draw.polygon([(512, 650), (450, 730), (574, 730)], fill=(0, 0, 0))

img.save("assets/icon.png")
print("Fox icon created!")