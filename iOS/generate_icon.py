from PIL import Image, ImageDraw

SIZE = 1024
img = Image.new("RGB", (SIZE, SIZE), "#251622")
draw = ImageDraw.Draw(img)

cx, cy = SIZE // 2, SIZE // 2

# Flat speech-bubble shape filling ~70% of tile, gold on cool-violet backdrop.
bubble_w, bubble_h = 620, 460
left = cx - bubble_w // 2
top = cy - bubble_h // 2 - 40
draw.rounded_rectangle([left, top, left + bubble_w, top + bubble_h], radius=90, fill="#EFBC45")

# Speech tail (flat triangle).
draw.polygon([
    (cx - 60, top + bubble_h - 10),
    (cx - 160, top + bubble_h + 130),
    (cx + 40, top + bubble_h - 10),
], fill="#EFBC45")

# Repeat/echo rings inside bubble (flat concentric arcs suggesting "again").
for i, r in enumerate([150, 100, 50]):
    color = "#9D8BE5" if i % 2 == 0 else "#251622"
    draw.ellipse([cx - r, cy - 60 - r, cx + r, cy - 60 + r], outline=color, width=22)

img.save("/tmp/echo_icon.png")
print("saved")
