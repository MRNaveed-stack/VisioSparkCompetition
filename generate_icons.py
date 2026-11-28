import os
from PIL import Image, ImageDraw

def create_campus_navigator_icon(size):
    # Colors matching our master design system
    # Brand Cobalt #1D61E7 & Deep Navy #0F172A
    img = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    draw = ImageDraw.Draw(img)

    scale = size / 512.0
    r = int(100 * scale)

    # 1. Background Rounded Shield / Tile with smooth corners
    # Deep cobalt-navy background
    bg_color = (29, 97, 231, 255) # #1D61E7
    draw.rounded_rectangle([0, 0, size, size], radius=r, fill=bg_color)

    # Subtle inner gradient ring / glow
    inner_margin = int(12 * scale)
    draw.rounded_rectangle(
        [inner_margin, inner_margin, size - inner_margin, size - inner_margin],
        radius=int(r * 0.9),
        outline=(255, 255, 255, 45),
        width=int(4 * scale)
    )

    # 2. Campus Building / Dome Base (Academic foundation)
    building_color = (255, 255, 255, 230)
    b_left = int(120 * scale)
    b_right = int(392 * scale)
    b_top = int(310 * scale)
    b_bottom = int(410 * scale)

    # Building base
    draw.rounded_rectangle([b_left, b_top, b_right, b_bottom], radius=int(12 * scale), fill=building_color)

    # Columns / Pillars (representing COMSATS academic campus)
    col_width = int(24 * scale)
    col_gap = int(38 * scale)
    for i in range(5):
        cx = int(b_left + 24 * scale + i * col_gap)
        draw.rectangle([cx, b_top + int(14 * scale), cx + col_width, b_bottom - int(14 * scale)], fill=(29, 97, 231, 255))

    # Pediment / Triangle Roof
    roof_points = [
        (int(256 * scale), int(250 * scale)),
        (b_left - int(10 * scale), b_top),
        (b_right + int(10 * scale), b_top)
    ]
    draw.polygon(roof_points, fill=building_color)

    # 3. Floating Navigation Location Pin (Waypoint beacon)
    # Vibrant white pin with an electric inner dot
    pin_cx = int(256 * scale)
    pin_cy = int(160 * scale)
    pin_r = int(58 * scale)

    # Upper circle of the pin
    draw.ellipse([pin_cx - pin_r, pin_cy - pin_r, pin_cx + pin_r, pin_cy + pin_r], fill=(255, 255, 255, 255))

    # Lower triangular drop of the pin
    pin_points = [
        (pin_cx - int(pin_r * 0.92), pin_cy + int(pin_r * 0.3)),
        (pin_cx + int(pin_r * 0.92), pin_cy + int(pin_r * 0.3)),
        (pin_cx, pin_cy + int(pin_r * 1.85))
    ]
    draw.polygon(pin_points, fill=(255, 255, 255, 255))

    # Inner compass / navigation dot in the pin
    dot_r = int(24 * scale)
    draw.ellipse([pin_cx - dot_r, pin_cy - dot_r, pin_cx + dot_r, pin_cy - dot_r + int(dot_r * 2)], fill=(29, 97, 231, 255))

    return img

def main():
    base_dir = r"d:\VISIOSPARK MOBILE APP COMPETITION\campus_navigator"
    res_dir = os.path.join(base_dir, "android", "app", "src", "main", "res")

    android_sizes = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }

    # Generate Android mipmap launcher icons
    for folder, px in android_sizes.items():
        out_folder = os.path.join(res_dir, folder)
        os.makedirs(out_folder, exist_ok=True)
        out_path = os.path.join(out_folder, "ic_launcher.png")
        icon = create_campus_navigator_icon(px)
        icon.save(out_path, "PNG")
        print(f"Generated {out_path} ({px}x{px})")

    # Generate Web icons & App assets
    web_icons = {
        os.path.join(base_dir, "web", "icons", "Icon-192.png"): 192,
        os.path.join(base_dir, "web", "icons", "Icon-512.png"): 512,
        os.path.join(base_dir, "web", "icons", "Icon-maskable-192.png"): 192,
        os.path.join(base_dir, "web", "icons", "Icon-maskable-512.png"): 512,
        os.path.join(base_dir, "web", "favicon.png"): 64,
        os.path.join(base_dir, "assets", "images", "app_icon.png"): 512,
    }

    for path, px in web_icons.items():
        os.makedirs(os.path.dirname(path), exist_ok=True)
        icon = create_campus_navigator_icon(px)
        icon.save(path, "PNG")
        print(f"Generated {path} ({px}x{px})")

if __name__ == "__main__":
    main()
