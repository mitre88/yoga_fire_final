#!/usr/bin/env python3
"""
generate_screenshots.py
Creates professional App Store marketing screenshots for YogaFire.
Sizes: iPhone 6.7" (1290x2796), iPhone 6.5" (1284x2778), iPad 12.9" (2048x2732)

Uses the reference frame images to extract the phone screen content,
then composes them into styled marketing screenshots with headlines.
"""

from PIL import Image, ImageDraw, ImageFont, ImageFilter
import os
import math

# ---- Configuration ----
FRAMES_DIR = "/Users/dr.alexmitre/Desktop/yoga_fire"
OUTPUT_DIR = "/Users/dr.alexmitre/Desktop/yoga_fire/screenshots"
os.makedirs(OUTPUT_DIR, exist_ok=True)
for subfolder in ["iPhone_6_7", "iPhone_6_5", "iPad_12_9"]:
    os.makedirs(f"{OUTPUT_DIR}/{subfolder}", exist_ok=True)

# App brand colors
DARK_BG = (12, 12, 16)
ORANGE_PRIMARY = (255, 120, 30)
ORANGE_LIGHT = (255, 165, 70)
WHITE = (255, 255, 255)
GREY_TEXT = (180, 180, 180)
ORANGE_GLOW = (255, 100, 20)

# Screenshot sizes
SIZES = {
    "iPhone_6_7": (1290, 2796),   # iPhone 15 Pro Max / 16 Pro Max
    "iPhone_6_5": (1284, 2778),   # iPhone 11 Pro Max / 14 Plus
    "iPad_12_9":  (2048, 2732),   # iPad Pro 12.9"
}

# Frame files to use (left portion contains phone screenshot)
FRAME_SOURCES = {
    "home":       ("frame_001.jpg", "home"),
    "routine":    ("frame_002.jpg", "routine_detail"),
    "timer":      ("frame_006.jpg", "timer"),
    "butterfly":  ("frame_010.jpg", "butterfly"),
    "completion": ("frame_015.jpg", "completion"),
    "streak":     ("frame_017.jpg", "streak"),
}

# Screenshot definitions
SCREENSHOTS = [
    {
        "id": 1,
        "frame": "frame_001.jpg",
        "headline": "Wake Up & Move",
        "subline": "Daily yoga routines in 5 minutes",
        "accent": ORANGE_PRIMARY,
    },
    {
        "id": 2,
        "frame": "frame_002.jpg",
        "headline": "Target Your Body",
        "subline": "Hips, back, neck & more",
        "accent": (50, 160, 220),
    },
    {
        "id": 3,
        "frame": "frame_006.jpg",
        "headline": "Guided Poses",
        "subline": "Step-by-step with timer",
        "accent": (180, 80, 180),
    },
    {
        "id": 4,
        "frame": "frame_010.jpg",
        "headline": "Feel the Stretch",
        "subline": "30+ expert-designed exercises",
        "accent": (60, 180, 120),
    },
    {
        "id": 5,
        "frame": "frame_015.jpg",
        "headline": "Build Your Streak",
        "subline": "Stay consistent, stay flexible",
        "accent": ORANGE_PRIMARY,
    },
]


def extract_phone_screen(frame_path: str, output_size: tuple) -> Image.Image:
    """Extract just the phone screen area from a frame image."""
    frame = Image.open(frame_path).convert("RGB")
    fw, fh = frame.size

    # The phone occupies roughly the left 40% of each frame image
    # Based on visual inspection of frame_001.jpg etc.
    # The phone screen content (inside the phone bezel) is roughly:
    # x: 3% to 38% of frame width, y: 3% to 97% of frame height
    phone_region = (
        int(fw * 0.03),   # left
        int(fh * 0.04),   # top
        int(fw * 0.39),   # right
        int(fh * 0.97),   # bottom
    )

    phone_crop = frame.crop(phone_region)
    # Resize to match target screen area proportions (iPhone portrait)
    phone_crop = phone_crop.resize(output_size, Image.LANCZOS)
    return phone_crop


def get_font(size: int, bold: bool = False) -> ImageFont.FreeTypeFont:
    """Get a system font at the given size."""
    font_paths = [
        "/System/Library/Fonts/SFNS.ttf",
        "/System/Library/Fonts/SFNSDisplay.ttf",
        "/System/Library/Fonts/Helvetica.ttc",
        "/System/Library/Fonts/HelveticaNeue.ttc",
        "/Library/Fonts/Arial.ttf",
    ]
    if bold:
        bold_paths = [
            "/System/Library/Fonts/SFNS.ttf",  # SF Pro Display
            "/System/Library/Fonts/Helvetica.ttc",
        ]
        font_paths = bold_paths + font_paths

    for fp in font_paths:
        if os.path.exists(fp):
            try:
                # For .ttc files, try index 1 for bold
                if fp.endswith(".ttc") and bold:
                    return ImageFont.truetype(fp, size, index=1)
                return ImageFont.truetype(fp, size)
            except Exception:
                continue
    return ImageFont.load_default()


def draw_gradient_bg(draw, w, h, color1=DARK_BG, color2=(20, 15, 25)):
    """Draw a gradient background."""
    for y in range(h):
        t = y / h
        r = int(color1[0] * (1 - t) + color2[0] * t)
        g = int(color1[1] * (1 - t) + color2[1] * t)
        b = int(color1[2] * (1 - t) + color2[2] * t)
        draw.line([(0, y), (w, y)], fill=(r, g, b))


def draw_glow_circle(img, cx, cy, radius, color, alpha=60):
    """Draw a soft glow circle."""
    glow = Image.new("RGBA", img.size, (0, 0, 0, 0))
    gd = ImageDraw.Draw(glow)
    for r in range(radius, 0, -1):
        a = int(alpha * (r / radius) ** 2)
        gd.ellipse([cx - r, cy - r, cx + r, cy + r], fill=(*color[:3], a))
    glow = glow.filter(ImageFilter.GaussianBlur(radius=radius // 8))
    img_rgba = img.convert("RGBA")
    result = Image.alpha_composite(img_rgba, glow)
    return result.convert("RGB")


def create_iphone_screenshot(screenshot_def: dict, size: tuple, device_type: str) -> Image.Image:
    """Create a single marketing screenshot."""
    w, h = size
    is_ipad = device_type == "iPad_12_9"

    # Create base image with dark gradient
    img = Image.new("RGB", (w, h), DARK_BG)
    draw = ImageDraw.Draw(img)
    draw_gradient_bg(draw, w, h, DARK_BG, (18, 10, 25))

    # Add orange glow at top
    img = draw_glow_circle(img, w // 2, int(h * 0.25), int(w * 0.6), ORANGE_GLOW, alpha=30)

    accent = screenshot_def.get("accent", ORANGE_PRIMARY)

    if is_ipad:
        # iPad layout: phone mockup left side, text right side
        phone_w = int(w * 0.50)
        phone_h = int(phone_w * 2.16)  # iPhone aspect ratio ~19.5:9
        phone_y = (h - phone_h) // 2 + int(h * 0.03)
        phone_x = int(w * 0.04)

        phone_content_size = (phone_w - int(w * 0.06), phone_h - int(h * 0.04))

        # Draw phone bezel
        bezel_padding = int(w * 0.015)
        draw = ImageDraw.Draw(img)
        draw.rounded_rectangle(
            [phone_x - bezel_padding, phone_y - bezel_padding,
             phone_x + phone_w + bezel_padding, phone_y + phone_h + bezel_padding],
            radius=int(w * 0.03),
            fill=(25, 25, 30),
            outline=(60, 60, 70),
            width=3
        )

        # Phone screen
        frame = Image.open(os.path.join(FRAMES_DIR, screenshot_def["frame"])).convert("RGB")
        fw, fh = frame.size
        phone_crop = frame.crop((int(fw * 0.03), int(fh * 0.04), int(fw * 0.39), int(fh * 0.97)))
        phone_crop = phone_crop.resize((phone_w, phone_h), Image.LANCZOS)
        img.paste(phone_crop, (phone_x, phone_y))

        # Text on right side
        text_x = int(w * 0.56)
        text_w = int(w * 0.40)
        headline_y = int(h * 0.28)

        # App logo/icon area
        icon_size = int(w * 0.10)
        icon_img = Image.open("/Users/dr.alexmitre/Desktop/yoga_fire/YogaFire/Resources/Assets.xcassets/AppIcon.appiconset/AppIcon-1024.png")
        icon_img = icon_img.resize((icon_size, icon_size), Image.LANCZOS)
        img.paste(icon_img, (text_x, int(h * 0.14)))

        draw = ImageDraw.Draw(img)

        # "YogaFire" branding
        brand_font = get_font(int(w * 0.038), bold=True)
        draw.text((text_x + icon_size + int(w * 0.015), int(h * 0.155)),
                  "YogaFire", font=brand_font, fill=WHITE)

        # Headline
        headline_font = get_font(int(w * 0.052), bold=True)
        # Wrap text if needed
        headline = screenshot_def["headline"]
        draw.text((text_x, headline_y), headline, font=headline_font, fill=WHITE)

        # Subline
        subline_font = get_font(int(w * 0.030))
        draw.text((text_x, headline_y + int(h * 0.10)), screenshot_def["subline"],
                  font=subline_font, fill=GREY_TEXT)

        # Accent bar
        bar_y = headline_y - int(h * 0.025)
        draw.rounded_rectangle(
            [text_x, bar_y, text_x + int(w * 0.06), bar_y + int(h * 0.006)],
            radius=4, fill=accent
        )

    else:
        # iPhone layout: phone mockup centered, text above
        margin = int(w * 0.06)
        phone_w = w - 2 * margin
        phone_h = int(phone_w * 2.16)

        # Layout: headline at top (~25% of height), phone below
        headline_h = int(h * 0.28)
        phone_y = headline_h + int(h * 0.02)

        if phone_y + phone_h > h - int(h * 0.04):
            phone_h = h - phone_y - int(h * 0.04)
            phone_w = int(phone_h / 2.16)
            margin = (w - phone_w) // 2

        # Draw phone bezel
        bezel_padding = int(w * 0.02)
        draw = ImageDraw.Draw(img)
        draw.rounded_rectangle(
            [margin - bezel_padding, phone_y - bezel_padding,
             margin + phone_w + bezel_padding, phone_y + phone_h + bezel_padding],
            radius=int(w * 0.05),
            fill=(20, 20, 25),
            outline=(55, 55, 65),
            width=4
        )

        # Phone screen
        frame = Image.open(os.path.join(FRAMES_DIR, screenshot_def["frame"])).convert("RGB")
        fw, fh = frame.size
        phone_crop = frame.crop((int(fw * 0.03), int(fh * 0.04), int(fw * 0.39), int(fh * 0.97)))
        phone_crop = phone_crop.resize((phone_w, phone_h), Image.LANCZOS)
        img.paste(phone_crop, (margin, phone_y))

        # Text at top
        draw = ImageDraw.Draw(img)
        text_center_y = headline_h // 2

        # Accent pill / tag line
        tag = "YOGAFIRE"
        tag_font = get_font(int(w * 0.030), bold=True)
        tag_bbox = draw.textbbox((0, 0), tag, font=tag_font)
        tag_w = tag_bbox[2] - tag_bbox[0]
        tag_h = tag_bbox[3] - tag_bbox[1]
        tag_x = (w - tag_w) // 2
        tag_y = int(h * 0.04)
        # Pill background
        pill_pad = int(w * 0.025)
        draw.rounded_rectangle(
            [tag_x - pill_pad, tag_y - int(tag_h * 0.3),
             tag_x + tag_w + pill_pad, tag_y + tag_h + int(tag_h * 0.3)],
            radius=100, fill=accent
        )
        draw.text((tag_x, tag_y), tag, font=tag_font, fill=WHITE)

        # Main headline
        headline_font_size = int(w * 0.080)
        headline_font = get_font(headline_font_size, bold=True)
        headline = screenshot_def["headline"]

        # Split long headlines
        words = headline.split()
        lines = []
        current_line = ""
        for word in words:
            test_line = current_line + (" " if current_line else "") + word
            bbox = draw.textbbox((0, 0), test_line, font=headline_font)
            if bbox[2] - bbox[0] > w - 2 * margin and current_line:
                lines.append(current_line)
                current_line = word
            else:
                current_line = test_line
        if current_line:
            lines.append(current_line)

        total_text_h = len(lines) * (headline_font_size + int(w * 0.01))
        start_y = int(h * 0.09)

        for i, line in enumerate(lines):
            bbox = draw.textbbox((0, 0), line, font=headline_font)
            lw = bbox[2] - bbox[0]
            lx = (w - lw) // 2
            ly = start_y + i * (headline_font_size + int(w * 0.008))
            draw.text((lx, ly), line, font=headline_font, fill=WHITE)

        # Subline
        subline_y = start_y + total_text_h + int(h * 0.012)
        subline_font = get_font(int(w * 0.040))
        subline = screenshot_def["subline"]
        sub_bbox = draw.textbbox((0, 0), subline, font=subline_font)
        sub_w = sub_bbox[2] - sub_bbox[0]
        draw.text(((w - sub_w) // 2, subline_y), subline, font=subline_font, fill=GREY_TEXT)

    return img


def generate_all_screenshots():
    """Generate all required screenshots for App Store submission."""
    total = 0
    for device_type, size in SIZES.items():
        print(f"\nGenerating {device_type} screenshots ({size[0]}x{size[1]})...")
        for i, screenshot in enumerate(SCREENSHOTS, 1):
            print(f"  Screenshot {i}: {screenshot['headline']}")
            try:
                img = create_iphone_screenshot(screenshot, size, device_type)
                filename = f"{OUTPUT_DIR}/{device_type}/screenshot_{i:02d}_{screenshot['id']}.png"
                img.save(filename, "PNG", optimize=True)
                print(f"    Saved: {filename}")
                total += 1
            except Exception as e:
                print(f"    Error: {e}")
                import traceback
                traceback.print_exc()

    print(f"\nTotal screenshots generated: {total}")
    return total


if __name__ == "__main__":
    generate_all_screenshots()
