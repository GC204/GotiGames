#!/usr/bin/env python3
"""Generate placeholder sprite images for the Godot game using PIL."""
from PIL import Image, ImageDraw
import os

ASSETS_DIR = os.path.join(os.path.dirname(os.path.abspath(__file__)), "assets", "sprites")
os.makedirs(ASSETS_DIR, exist_ok=True)


def draw_circle_sprite(path, size, fill_color, outline_color, outline_width=2):
    """Draw a filled circle sprite."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    margin = outline_width
    draw.ellipse(
        [margin, margin, size - margin - 1, size - margin - 1],
        fill=fill_color,
        outline=outline_color,
        width=outline_width,
    )
    img.save(path, "PNG")
    print(f"Created: {path}")


def draw_rounded_square(path, size, fill_color, outline_color, outline_width=2):
    """Draw a rounded square sprite."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)
    radius = size // 4
    margin = outline_width
    draw.rounded_rectangle(
        [margin, margin, size - margin - 1, size - margin - 1],
        radius=radius,
        fill=fill_color,
        outline=outline_color,
        width=outline_width,
    )
    img.save(path, "PNG")
    print(f"Created: {path}")


# Player sprite — green
draw_circle_sprite(
    os.path.join(ASSETS_DIR, "player.png"),
    size=64,
    fill_color=(0, 200, 100, 255),
    outline_color=(0, 120, 60, 255),
    outline_width=3,
)

# Enemy sprite — red
draw_circle_sprite(
    os.path.join(ASSETS_DIR, "enemy.png"),
    size=48,
    fill_color=(220, 60, 60, 255),
    outline_color=(140, 30, 30, 255),
    outline_width=3,
)

# Background — dark gradient
bg_size = 800
img = Image.new("RGBA", (bg_size, bg_size), (20, 25, 35, 255))
draw = ImageDraw.Draw(img)
for y in range(bg_size):
    alpha = int(30 * (y / bg_size))
    draw.line([(0, y), (bg_size, y)], fill=(10, 12, 18, 255 - alpha // 2))
img.save(os.path.join(ASSETS_DIR, "background.png"), "PNG")
print(f"Created: {os.path.join(ASSETS_DIR, 'background.png')}")

print("\nAll sprites generated!")
