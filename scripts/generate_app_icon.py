import os
from PIL import Image, ImageDraw

def generate_icon():
    # Base size for high-res rendering
    size = 1024
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # 1. Background: Aqua Splash (Pantone 2027 inspired turquoise/aqua gradient or rich solid)
    # Let us draw a rounded rectangle (macOS app icon squircle curve)
    margin = 32
    corner_radius = 220
    bbox = [margin, margin, size - margin, size - margin]

    # Draw background squircle
    draw.rounded_rectangle(bbox, radius=corner_radius, fill="#00A896")

    # Inner subtle shadow / gradient effect (optional, keep it clean & minimalistic)
    # 2. Thin crisp white border
    border_width = 12
    inner_bbox = [margin + border_width//2, margin + border_width//2, size - margin - border_width//2, size - margin - border_width//2]
    draw.rounded_rectangle(inner_bbox, radius=corner_radius - 8, outline="#FFFFFF", width=border_width)

    # 3. Minimalist Center Symbol: Clipboard / Document icon in crisp white
    # Clipboard outer dimensions
    cb_width = 420
    cb_height = 540
    cb_x = (size - cb_width) // 2
    cb_y = (size - cb_height) // 2 + 30
    cb_radius = 48

    # Draw clipboard body
    draw.rounded_rectangle(
        [cb_x, cb_y, cb_x + cb_width, cb_y + cb_height],
        radius=cb_radius,
        fill="#FFFFFF"
    )

    # Draw interior cutout / dark contrast area of the clipboard (Aqua Splash dark)
    cutout_margin = 48
    draw.rounded_rectangle(
        [
            cb_x + cutout_margin,
            cb_y + cutout_margin + 40,
            cb_x + cb_width - cutout_margin,
            cb_y + cb_height - cutout_margin
        ],
        radius=24,
        fill="#02685B"
    )

    # Draw clipboard metal clip at the top center
    clip_width = 180
    clip_height = 70
    clip_x = (size - clip_width) // 2
    clip_y = cb_y - 25
    draw.rounded_rectangle(
        [clip_x, clip_y, clip_x + clip_width, clip_y + clip_height],
        radius=20,
        fill="#FFFFFF"
    )

    # Draw document lines inside clipboard
    line_x1 = cb_x + cutout_margin + 36
    line_x2 = cb_x + cb_width - cutout_margin - 36
    line_y_start = cb_y + cutout_margin + 80
    line_spacing = 45
    for i in range(3):
        ly = line_y_start + (i * line_spacing)
        draw.rounded_rectangle(
            [line_x1, ly, line_x2 if i < 2 else line_x1 + 140, ly + 14],
            radius=7,
            fill="#80E5DC"
        )

    # Save master 1024
    os.makedirs("src/Assets.xcassets/AppIcon.appiconset", exist_ok=True)

    # Generate all required macOS icon sizes
    sizes = [
        (16, "icon_16x16.png"),
        (32, "icon_16x16@2x.png"),
        (32, "icon_32x32.png"),
        (64, "icon_32x32@2x.png"),
        (128, "icon_128x128.png"),
        (256, "icon_128x128@2x.png"),
        (256, "icon_256x256.png"),
        (512, "icon_256x256@2x.png"),
        (512, "icon_512x512.png"),
        (1024, "icon_512x512@2x.png"),
    ]

    for dim, filename in sizes:
        resized = img.resize((dim, dim), Image.Resampling.LANCZOS)
        resized.save(os.path.join("src/Assets.xcassets/AppIcon.appiconset", filename))

    print("App icon generated successfully across all sizes.")

if __name__ == "__main__":
    generate_icon()
