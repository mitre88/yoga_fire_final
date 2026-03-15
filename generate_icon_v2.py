#!/usr/bin/env python3
"""
generate_icon_v2.py
YogaFire app icon - v2: cleaner design with proper proportions.
Dark bg, bold orange flame, clear yoga lotus figure, modern look.
"""

from PIL import Image, ImageDraw, ImageFilter
import math

def draw_rounded_rect_mask(size, radius):
    mask = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(mask)
    d.rounded_rectangle([0, 0, size - 1, size - 1], radius=radius, fill=255)
    return mask


def create_icon(size=1024):
    s = size
    cx = s // 2
    cy = s // 2

    # ---- Base: deep dark navy/charcoal ----
    base = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    base_draw = ImageDraw.Draw(base)
    corner_r = int(s * 0.22)

    # Background gradient: dark charcoal to slightly lighter at bottom
    base_draw.rounded_rectangle([0, 0, s - 1, s - 1], radius=corner_r, fill=(14, 14, 20))

    # Subtle warm tint at bottom third
    warm_overlay = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    wo_draw = ImageDraw.Draw(warm_overlay)
    wo_draw.rounded_rectangle([0, s // 2, s - 1, s - 1], radius=corner_r, fill=(60, 20, 5, 40))
    warm_overlay = warm_overlay.filter(ImageFilter.GaussianBlur(radius=80))
    base = Image.alpha_composite(base, warm_overlay)

    # ---- Flame: centered, tall ----
    # Flame occupies roughly 70% of icon height, centered horizontally
    flame_layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    fl_draw = ImageDraw.Draw(flame_layer)

    # Flame center point
    fcx = cx
    # Flame base at 80% down, tip at 8% from top
    f_base_y = int(s * 0.80)
    f_tip_y  = int(s * 0.08)
    f_base_hw = int(s * 0.22)  # half-width at base

    def flame_polygon(base_y, tip_y, half_w_base, w_ratio=0.55):
        """Build a 5-point flame polygon."""
        shoulder_y = int(base_y - (base_y - tip_y) * 0.38)
        hw_shoulder = int(half_w_base * w_ratio)
        return [
            (fcx, tip_y),
            (fcx + hw_shoulder, shoulder_y),
            (fcx + half_w_base, base_y),
            (fcx - half_w_base, base_y),
            (fcx - hw_shoulder, shoulder_y),
        ]

    # Outer flame glow (blurred separately)
    glow_layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow_layer)
    gd.polygon(flame_polygon(f_base_y, f_tip_y, int(s * 0.28)), fill=(255, 90, 10, 130))
    glow_layer = glow_layer.filter(ImageFilter.GaussianBlur(radius=28))
    base = Image.alpha_composite(base, glow_layer)

    # Main flame body - deep orange
    fl_draw.polygon(
        flame_polygon(f_base_y, f_tip_y, f_base_hw),
        fill=(230, 75, 15, 255)
    )

    # Mid flame - orange
    fl_draw.polygon(
        flame_polygon(
            int(f_base_y - s * 0.04),
            int(f_tip_y + s * 0.08),
            int(f_base_hw * 0.72),
        ),
        fill=(255, 130, 25, 255)
    )

    # Inner flame - amber/gold
    fl_draw.polygon(
        flame_polygon(
            int(f_base_y - s * 0.08),
            int(f_tip_y + s * 0.15),
            int(f_base_hw * 0.48),
        ),
        fill=(255, 185, 50, 255)
    )

    # Core flame - bright yellow-white
    fl_draw.polygon(
        flame_polygon(
            int(f_base_y - s * 0.14),
            int(f_tip_y + s * 0.22),
            int(f_base_hw * 0.26),
        ),
        fill=(255, 230, 130, 255)
    )

    base = Image.alpha_composite(base, flame_layer)

    # ---- Lotus/Yoga figure silhouette — white, sitting lotus ----
    fig_layer = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    fig_draw = ImageDraw.Draw(fig_layer)
    fig_color = (255, 255, 255, 255)

    # Scale all figure measurements to icon size
    sc = s / 1024.0

    # Figure is centered, occupying roughly the middle band of the flame
    fig_center_y = int(s * 0.57)  # vertical center of figure

    # Head
    head_r = int(54 * sc)
    head_cx = fcx
    head_cy = int(fig_center_y - 155 * sc)
    fig_draw.ellipse(
        [head_cx - head_r, head_cy - head_r, head_cx + head_r, head_cy + head_r],
        fill=fig_color
    )

    # Torso — wide body for lotus sit, keep it short
    torso_top_y = head_cy + head_r + int(8 * sc)
    torso_bot_y = int(fig_center_y + 30 * sc)
    torso_w = int(40 * sc)

    # Use a rounded rectangle for torso body (more solid look)
    fig_draw.rounded_rectangle(
        [fcx - torso_w // 2, torso_top_y, fcx + torso_w // 2, torso_bot_y],
        radius=int(10 * sc),
        fill=fig_color
    )

    # Arms raised in V shape (Warrior / celebration pose)
    arm_thickness = int(14 * sc)
    # Left arm: from shoulder to raised left hand
    shoulder_y = int(torso_top_y + 20 * sc)
    arm_end_l = (int(fcx - 170 * sc), int(head_cy - 80 * sc))
    arm_end_r = (int(fcx + 170 * sc), int(head_cy - 80 * sc))
    arm_start = (fcx, shoulder_y)
    fig_draw.line([arm_start, arm_end_l], fill=fig_color, width=arm_thickness)
    fig_draw.line([arm_start, arm_end_r], fill=fig_color, width=arm_thickness)
    # Caps on hands
    hand_r = int(arm_thickness * 0.9)
    fig_draw.ellipse([arm_end_l[0]-hand_r, arm_end_l[1]-hand_r, arm_end_l[0]+hand_r, arm_end_l[1]+hand_r], fill=fig_color)
    fig_draw.ellipse([arm_end_r[0]-hand_r, arm_end_r[1]-hand_r, arm_end_r[0]+hand_r, arm_end_r[1]+hand_r], fill=fig_color)

    # Lotus legs: two bent legs forming a diamond/lotus shape
    # Left leg: hip -> knee (out left) -> foot (back center)
    hip_l = (int(fcx - 35 * sc), torso_bot_y)
    hip_r = (int(fcx + 35 * sc), torso_bot_y)
    knee_l = (int(fcx - 145 * sc), int(fig_center_y + 110 * sc))
    knee_r = (int(fcx + 145 * sc), int(fig_center_y + 110 * sc))
    foot_l = (int(fcx - 65 * sc), int(fig_center_y + 165 * sc))
    foot_r = (int(fcx + 65 * sc), int(fig_center_y + 165 * sc))
    foot_cx_l = (int(fcx - 10 * sc), int(fig_center_y + 160 * sc))  # feet near center
    foot_cx_r = (int(fcx + 10 * sc), int(fig_center_y + 160 * sc))

    leg_thickness = int(14 * sc)
    fig_draw.line([hip_l, knee_l], fill=fig_color, width=leg_thickness)
    fig_draw.line([knee_l, foot_l], fill=fig_color, width=leg_thickness)
    fig_draw.line([hip_r, knee_r], fill=fig_color, width=leg_thickness)
    fig_draw.line([knee_r, foot_r], fill=fig_color, width=leg_thickness)

    # Joint dots for clean look
    for pt in [hip_l, hip_r, knee_l, knee_r, foot_l, foot_r]:
        jr = leg_thickness // 2
        fig_draw.ellipse([pt[0]-jr, pt[1]-jr, pt[0]+jr, pt[1]+jr], fill=fig_color)

    # Lotus foot centerline (connecting feet across)
    fig_draw.line([foot_l, foot_r], fill=fig_color, width=int(10 * sc))

    base = Image.alpha_composite(base, fig_layer)

    # ---- Apply rounded corner mask ----
    mask = draw_rounded_rect_mask(s, corner_r)
    final = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    final.paste(base, mask=mask)

    # Convert to RGB (App Store requires no alpha for icon)
    result = Image.new("RGB", (s, s), (14, 14, 20))
    result.paste(final.convert("RGB"), mask=final.split()[3])

    return result


if __name__ == "__main__":
    icon = create_icon(1024)
    output_path = "/Users/dr.alexmitre/Desktop/yoga_fire/YogaFire/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png"
    icon.save(output_path, "PNG", optimize=True)
    print(f"Icon saved: {output_path}")
    print(f"Size: {icon.size}, Mode: {icon.mode}")
