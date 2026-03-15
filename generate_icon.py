#!/usr/bin/env python3
"""
generate_icon.py
Generates a professional 1024x1024 app icon for YogaFire.
Dark background with a stylized flame made of yoga pose figure.
"""

from PIL import Image, ImageDraw, ImageFilter, ImageFont
import math
import os

def create_yogafire_icon(size=1024):
    """Create a yoga fire icon - dark bg with fire/flame motif and yoga figure."""
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    # ---- Background: dark charcoal circle ----
    bg_radius = size // 2
    cx = size // 2
    cy = size // 2

    # Draw rounded square background (iOS icon mask shape)
    corner_r = int(size * 0.22)  # ~225px corner radius for 1024
    bg_color = (18, 18, 24)  # near-black

    draw.rounded_rectangle(
        [0, 0, size - 1, size - 1],
        radius=corner_r,
        fill=bg_color
    )

    # ---- Gradient-like flame layers (bottom to top) ----
    # We'll draw concentric ellipses to simulate a flame glow
    flame_colors = [
        (255, 80, 20, 90),   # deep orange outer glow
        (255, 120, 30, 110),  # orange mid glow
        (255, 160, 40, 100),  # amber mid
        (255, 200, 60, 80),   # golden core
    ]

    # Flame base centered, oval shape pointing upward
    flame_cx = cx
    flame_cy = int(size * 0.62)  # lower center

    for i, color in enumerate(flame_colors):
        scale = 1.0 - (i * 0.12)
        fw = int(size * 0.38 * scale)
        fh = int(size * 0.52 * scale)
        draw.ellipse(
            [flame_cx - fw, flame_cy - fh, flame_cx + fw, flame_cy + fh],
            fill=color
        )

    # ---- Flame tip - teardrop shape using polygon ----
    # Draw a flame lick going upward
    tip_y = int(size * 0.12)
    base_y = int(size * 0.62)
    base_w = int(size * 0.18)

    flame_tip_points = [
        (flame_cx, tip_y),                          # tip top
        (flame_cx + base_w, int(size * 0.42)),        # right shoulder
        (flame_cx + int(size * 0.14), base_y),        # right base
        (flame_cx - int(size * 0.14), base_y),        # left base
        (flame_cx - base_w, int(size * 0.42)),        # left shoulder
    ]
    draw.polygon(flame_tip_points, fill=(255, 140, 30, 200))

    # Inner brighter flame
    inner_tip_points = [
        (flame_cx, int(size * 0.19)),
        (flame_cx + int(size * 0.09), int(size * 0.44)),
        (flame_cx + int(size * 0.07), base_y - int(size * 0.05)),
        (flame_cx - int(size * 0.07), base_y - int(size * 0.05)),
        (flame_cx - int(size * 0.09), int(size * 0.44)),
    ]
    draw.polygon(inner_tip_points, fill=(255, 200, 70, 220))

    # Hot white core
    core_tip_points = [
        (flame_cx, int(size * 0.26)),
        (flame_cx + int(size * 0.05), int(size * 0.42)),
        (flame_cx + int(size * 0.04), int(size * 0.52)),
        (flame_cx - int(size * 0.04), int(size * 0.52)),
        (flame_cx - int(size * 0.05), int(size * 0.42)),
    ]
    draw.polygon(core_tip_points, fill=(255, 240, 180, 230))

    # ---- Yoga figure silhouette: Warrior/Tree pose in the flame ----
    # Simple stick figure in lotus/warrior pose, white/light
    fig_color = (255, 255, 255, 240)
    head_color = (255, 255, 255, 255)

    # Figure positioned in center of flame
    fig_cx = flame_cx
    fig_cy = int(size * 0.50)  # torso center

    scale_f = size / 1024.0

    # Head (circle)
    hr = int(38 * scale_f)
    hx = fig_cx
    hy = int(fig_cy - 130 * scale_f)
    draw.ellipse([hx - hr, hy - hr, hx + hr, hy + hr], fill=head_color)

    # Torso
    torso_top = (fig_cx, int(fig_cy - 88 * scale_f))
    torso_bot = (fig_cx, int(fig_cy + 50 * scale_f))
    draw.line([torso_top, torso_bot], fill=fig_color, width=int(12 * scale_f))

    # Arms raised in V (celebration/yoga) - like Warrior II arms
    arm_l = (int(fig_cx - 110 * scale_f), int(fig_cy - 130 * scale_f))
    arm_r = (int(fig_cx + 110 * scale_f), int(fig_cy - 130 * scale_f))
    arm_join = (fig_cx, int(fig_cy - 60 * scale_f))
    draw.line([arm_l, arm_join], fill=fig_color, width=int(11 * scale_f))
    draw.line([arm_r, arm_join], fill=fig_color, width=int(11 * scale_f))

    # Legs in lotus position (crossed legs sitting)
    leg_join = torso_bot
    leg_l = (int(fig_cx - 85 * scale_f), int(fig_cy + 140 * scale_f))
    leg_r = (int(fig_cx + 85 * scale_f), int(fig_cy + 140 * scale_f))
    draw.line([leg_join, leg_l], fill=fig_color, width=int(11 * scale_f))
    draw.line([leg_join, leg_r], fill=fig_color, width=int(11 * scale_f))
    # Foot cross bar for lotus
    draw.line([
        (int(fig_cx - 60 * scale_f), int(fig_cy + 100 * scale_f)),
        (int(fig_cx + 60 * scale_f), int(fig_cy + 100 * scale_f))
    ], fill=fig_color, width=int(9 * scale_f))

    # ---- Subtle radial glow around figure ----
    glow_img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    glow_draw = ImageDraw.Draw(glow_img)
    glow_r = int(size * 0.22)
    glow_draw.ellipse(
        [fig_cx - glow_r, hy - glow_r, fig_cx + glow_r, hy + glow_r + int(200 * scale_f)],
        fill=(255, 160, 40, 50)
    )
    glow_img = glow_img.filter(ImageFilter.GaussianBlur(radius=40))
    img = Image.alpha_composite(img, glow_img)
    draw = ImageDraw.Draw(img)

    # ---- Apply soft outer glow on flame using blur overlay ----
    flame_glow = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    fg_draw = ImageDraw.Draw(flame_glow)
    for i, color in enumerate([(255, 100, 20, 60), (255, 140, 30, 40)]):
        s = 1.0 - i * 0.05
        fw2 = int(size * 0.42 * s)
        fh2 = int(size * 0.56 * s)
        fg_draw.ellipse(
            [flame_cx - fw2, flame_cy - fh2, flame_cx + fw2, flame_cy + fh2],
            fill=color
        )
    flame_glow = flame_glow.filter(ImageFilter.GaussianBlur(radius=30))
    img = Image.alpha_composite(img, flame_glow)

    # ---- App name text: "YF" monogram at bottom ----
    # (Skipped since iOS rounds corners and text at 1024 looks clean without it)

    # Final: apply rounded corner mask to ensure clean iOS icon shape
    mask = Image.new("L", (size, size), 0)
    mask_draw = ImageDraw.Draw(mask)
    mask_draw.rounded_rectangle([0, 0, size - 1, size - 1], radius=corner_r, fill=255)

    # Convert to RGB with black bg (iOS handles the mask)
    final = Image.new("RGB", (size, size), (18, 18, 24))
    final.paste(img.convert("RGB"), mask=img.split()[3])

    return final


if __name__ == "__main__":
    icon = create_yogafire_icon(1024)
    output_path = "/Users/dr.alexmitre/Desktop/yoga_fire/YogaFire/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png"
    icon.save(output_path, "PNG")
    print(f"Icon saved to: {output_path}")
    print(f"Size: {icon.size}")
