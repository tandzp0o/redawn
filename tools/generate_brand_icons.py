"""Generate default ReDawn app logo, Android adaptive/legacy launcher icons,
monochrome Android notification small icons, and full-color Pet portrait avatars.
"""
import math
import os
from PIL import Image, ImageDraw, ImageFilter
import numpy as np

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))

PETS = [
    "gentle_female",
    "cheerful_female",
    "attentive_butler",
    "cold_ceo",
    "mochi_cat",
]

MIPMAP_LEGACY_SIZES = {
    "mdpi": 48,
    "hdpi": 72,
    "xhdpi": 96,
    "xxhdpi": 144,
    "xxxhdpi": 192,
}

MIPMAP_ADAPTIVE_SIZES = {
    "mdpi": 108,
    "hdpi": 162,
    "xhdpi": 216,
    "xxhdpi": 324,
    "xxxhdpi": 432,
}

NOTIF_DRAWABLE_SIZES = {
    "drawable-mdpi": 24,
    "drawable-hdpi": 36,
    "drawable-xhdpi": 48,
    "drawable-xxhdpi": 72,
    "drawable-xxxhdpi": 96,
}


def draw_four_point_star(
    draw: ImageDraw.ImageDraw,
    cx: float,
    cy: float,
    outer_r: float,
    inner_r: float,
    fill: tuple[int, int, int, int],
) -> None:
    pts: list[tuple[float, float]] = []
    for i in range(8):
        angle = -math.pi / 2 + i * (math.pi / 4)
        r = outer_r if i % 2 == 0 else inner_r
        pts.append((cx + math.cos(angle) * r, cy + math.sin(angle) * r))
    draw.polygon(pts, fill=fill)


def create_redawn_artwork(size: int, with_background: bool) -> Image.Image:
    """Create high-res ReDawn sunrise artwork using 4x supersampling."""
    s = size * 4
    bg_color = (253, 248, 242, 255) if with_background else (0, 0, 0, 0)
    canvas = Image.new("RGBA", (s, s), bg_color)
    draw = ImageDraw.Draw(canvas)

    cx = s * 0.5
    horizon_y = s * 0.61

    if with_background:
        # Subtle warm radial halo behind sunrise
        halo = Image.new("RGBA", (s, s), (0, 0, 0, 0))
        hd = ImageDraw.Draw(halo)
        r_halo = s * 0.40
        hd.ellipse(
            [cx - r_halo, horizon_y - r_halo * 1.15, cx + r_halo, horizon_y + r_halo * 0.85],
            fill=(242, 182, 121, 70),
        )
        halo = halo.filter(ImageFilter.GaussianBlur(radius=s * 0.06))
        canvas = Image.alpha_composite(canvas, halo)
        draw = ImageDraw.Draw(canvas)

    # Outer golden dawn ring
    r_glow = s * 0.255
    draw.ellipse(
        [cx - r_glow, horizon_y - r_glow, cx + r_glow, horizon_y + r_glow],
        fill=(242, 182, 121, 255),
    )

    # Inner terracotta sunrise sun
    r_sun = s * 0.195
    draw.ellipse(
        [cx - r_sun, horizon_y - r_sun, cx + r_sun, horizon_y + r_sun],
        fill=(217, 123, 89, 255),
    )

    # Highlight crescent inside sun
    r_hi = s * 0.135
    draw.ellipse(
        [cx - r_hi * 0.95, horizon_y - r_sun * 0.78, cx + r_hi * 0.65, horizon_y + r_hi * 0.35],
        fill=(235, 149, 107, 175),
    )

    # Mask layer for curved cozy sage hills below horizon
    hills = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    hdraw = ImageDraw.Draw(hills)

    # Back soft sage hill (right-leaning curve)
    hdraw.ellipse(
        [s * 0.08, s * 0.54, s * 1.18, s * 1.32],
        fill=(153, 181, 159, 255),
    )
    # Front deep sage hill (left-leaning curve)
    hdraw.ellipse(
        [-s * 0.24, s * 0.56, s * 0.92, s * 1.38],
        fill=(124, 154, 130, 255),
    )
    # Warm cream base band on bottom edge if transparent foreground
    if not with_background:
        # Clip hills neatly into an inner circular safe area (66% diameter)
        circle_mask = Image.new("L", (s, s), 0)
        cm_draw = ImageDraw.Draw(circle_mask)
        pad = s * 0.165
        cm_draw.ellipse([pad, pad, s - pad, s - pad], fill=255)
        canvas = Image.alpha_composite(canvas, hills)
        # Re-apply sparkle star before masking
        sdraw = ImageDraw.Draw(canvas)
        draw_four_point_star(
            sdraw,
            cx=s * 0.71,
            cy=s * 0.30,
            outer_r=s * 0.055,
            inner_r=s * 0.017,
            fill=(217, 123, 89, 255),
        )
        r_ch, g_ch, b_ch, a_ch = canvas.split()
        a_arr = np.minimum(np.array(a_ch), np.array(circle_mask))
        canvas = Image.merge("RGBA", (r_ch, g_ch, b_ch, Image.fromarray(a_arr)))
        return canvas.resize((size, size), Image.Resampling.LANCZOS)

    canvas = Image.alpha_composite(canvas, hills)
    draw = ImageDraw.Draw(canvas)

    # Dawn sparkle star at top-right
    draw_four_point_star(
        draw,
        cx=s * 0.73,
        cy=s * 0.27,
        outer_r=s * 0.062,
        inner_r=s * 0.019,
        fill=(217, 123, 89, 255),
    )
    draw_four_point_star(
        draw,
        cx=s * 0.26,
        cy=s * 0.33,
        outer_r=s * 0.032,
        inner_r=s * 0.010,
        fill=(242, 182, 121, 235),
    )

    return canvas.resize((size, size), Image.Resampling.LANCZOS)


def apply_rounded_squircle(img: Image.Image, radius_ratio: float = 0.24) -> Image.Image:
    s = img.width
    mask = Image.new("L", (s, s), 0)
    d = ImageDraw.Draw(mask)
    r = int(round(s * radius_ratio))
    d.rounded_rectangle([0, 0, s - 1, s - 1], radius=r, fill=255)
    out = img.copy()
    out.putalpha(mask)
    return out


def create_monochrome_redawn_notif(size: int) -> Image.Image:
    """Crisp white-on-transparent monochrome sunrise silhouette for status bar."""
    s = size * 4
    img = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(img)

    # Sun dome above horizon gap
    cx = s * 0.5
    hy = s * 0.62
    r_sun = s * 0.25
    d.pieslice(
        [cx - r_sun, hy - r_sun, cx + r_sun, hy + r_sun],
        start=180,
        end=360,
        fill=(255, 255, 255, 255),
    )

    # Clear horizontal gap between sun and hill
    gap = max(4, int(s * 0.055))
    d.rectangle([0, hy - gap * 0.5, s, hy + gap * 0.5], fill=(0, 0, 0, 0))

    # Curved horizon hill below
    hill_top = hy + gap * 0.6
    d.pieslice(
        [s * 0.06, hill_top, s * 0.94, hill_top + s * 0.42],
        start=180,
        end=360,
        fill=(255, 255, 255, 255),
    )

    # Sparkle star top-right
    draw_four_point_star(
        d,
        cx=s * 0.78,
        cy=s * 0.23,
        outer_r=s * 0.11,
        inner_r=s * 0.032,
        fill=(255, 255, 255, 255),
    )

    return img.resize((size, size), Image.Resampling.LANCZOS)


def extract_head_bust(pet_path: str, top_ratio: float = 0.66) -> Image.Image:
    img = Image.open(pet_path).convert("RGBA")
    bbox = img.getbbox()
    if bbox:
        img = img.crop(bbox)
    w, h = img.size
    crop_h = max(1, int(h * top_ratio))
    bust = img.crop((0, 0, w, crop_h))
    bb2 = bust.getbbox()
    if bb2:
        bust = bust.crop(bb2)
    return bust


def create_pet_avatar(pet_id: str, size: int = 192) -> Image.Image:
    src = os.path.join(ROOT, "assets", "pets", pet_id, "idle.png")
    bust = extract_head_bust(src, top_ratio=0.68)

    s = size * 2
    canvas = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    d = ImageDraw.Draw(canvas)
    # Warm cream circular backdrop
    d.ellipse([4, 4, s - 5, s - 5], fill=(253, 248, 242, 255))

    # Scale bust cleanly to fit inside circle
    target = int(s * 0.84)
    bust_resized = bust.copy()
    bust_resized.thumbnail((target, target), Image.Resampling.LANCZOS)
    px = (s - bust_resized.width) // 2
    py = int((s - bust_resized.height) * 0.62)

    fg = Image.new("RGBA", (s, s), (0, 0, 0, 0))
    fg.paste(bust_resized, (px, py), bust_resized)

    # Clip composite inside inner circle
    mask = Image.new("L", (s, s), 0)
    md = ImageDraw.Draw(mask)
    md.ellipse([8, 8, s - 9, s - 9], fill=255)

    combined = Image.alpha_composite(canvas, fg)
    r, g, b, a = combined.split()
    clipped_a = Image.fromarray(np.minimum(np.array(a), np.array(mask)))
    combined = Image.merge("RGBA", (r, g, b, clipped_a))

    # Subtle terracotta rim
    rim_draw = ImageDraw.Draw(combined)
    rim_draw.ellipse(
        [4, 4, s - 5, s - 5],
        outline=(217, 123, 89, 220),
        width=max(6, s // 32),
    )
    return combined.resize((size, size), Image.Resampling.LANCZOS)


def create_pet_monochrome_notif(pet_id: str, size: int) -> Image.Image:
    """Create crisp white-silhouette small notification icon from Pet bust."""
    src = os.path.join(ROOT, "assets", "pets", pet_id, "idle.png")
    bust = extract_head_bust(src, top_ratio=0.58)

    pad_box = int(round(size * 0.86))
    bust_scaled = bust.copy()
    bust_scaled.thumbnail((pad_box, pad_box), Image.Resampling.LANCZOS)

    canvas = Image.new("RGBA", (size, size), (0, 0, 0, 0))
    px = (size - bust_scaled.width) // 2
    py = (size - bust_scaled.height) // 2
    canvas.paste(bust_scaled, (px, py), bust_scaled)

    arr = np.array(canvas)
    alpha = arr[:, :, 3]
    # Threshold faint fringes so small 24dp status icon reads sharply
    clean_alpha = np.where(alpha >= 48, np.clip(alpha * 1.15, 0, 255), 0).astype(np.uint8)
    mono = np.zeros_like(arr)
    mono[:, :, 0] = 255
    mono[:, :, 1] = 255
    mono[:, :, 2] = 255
    mono[:, :, 3] = clean_alpha
    return Image.fromarray(mono, mode="RGBA")


def main() -> None:
    branding_dir = os.path.join(ROOT, "assets", "branding")
    os.makedirs(branding_dir, exist_ok=True)

    # 1. Default ReDawn App Logo (512x512)
    logo = apply_rounded_squircle(create_redawn_artwork(512, with_background=True), 0.22)
    logo_path = os.path.join(branding_dir, "redawn_logo.png")
    logo.save(logo_path, format="PNG", optimize=True)
    print(f"Saved default logo: {logo_path}")

    # 2. Android legacy & adaptive launcher icons (always keep App logo fixed)
    res_dir = os.path.join(ROOT, "android", "app", "src", "main", "res")
    for density, px in MIPMAP_LEGACY_SIZES.items():
        mdir = os.path.join(res_dir, f"mipmap-{density}")
        os.makedirs(mdir, exist_ok=True)
        icon = apply_rounded_squircle(create_redawn_artwork(px, with_background=True), 0.22)
        icon.save(os.path.join(mdir, "ic_launcher.png"), format="PNG", optimize=True)

    for density, px in MIPMAP_ADAPTIVE_SIZES.items():
        mdir = os.path.join(res_dir, f"mipmap-{density}")
        os.makedirs(mdir, exist_ok=True)
        fg = create_redawn_artwork(px, with_background=False)
        fg.save(os.path.join(mdir, "ic_launcher_foreground.png"), format="PNG", optimize=True)

    anydpi_dir = os.path.join(res_dir, "mipmap-anydpi-v26")
    os.makedirs(anydpi_dir, exist_ok=True)
    adaptive_xml = """<?xml version="1.0" encoding="utf-8"?>
<adaptive-icon xmlns:android="http://schemas.android.com/apk/res/android">
    <background android:drawable="@color/ic_launcher_background" />
    <foreground android:drawable="@mipmap/ic_launcher_foreground" />
</adaptive-icon>
"""
    for fname in ("ic_launcher.xml", "ic_launcher_round.xml"):
        with open(os.path.join(anydpi_dir, fname), "w", encoding="utf-8") as f:
            f.write(adaptive_xml)

    values_dir = os.path.join(res_dir, "values")
    os.makedirs(values_dir, exist_ok=True)
    colors_xml = """<?xml version="1.0" encoding="utf-8"?>
<resources>
    <color name="ic_launcher_background">#FDF8F2</color>
</resources>
"""
    with open(os.path.join(values_dir, "colors.xml"), "w", encoding="utf-8") as f:
        f.write(colors_xml)
    print("Saved Android launcher mipmaps & adaptive icon XML")

    # 3. Monochrome Notification small icons (default + per-pet)
    for folder, px in NOTIF_DRAWABLE_SIZES.items():
        ddir = os.path.join(res_dir, folder)
        os.makedirs(ddir, exist_ok=True)
        create_monochrome_redawn_notif(px).save(
            os.path.join(ddir, "ic_notif_redawn.png"), format="PNG", optimize=True
        )
        for pet_id in PETS:
            create_pet_monochrome_notif(pet_id, px).save(
                os.path.join(ddir, f"ic_notif_pet_{pet_id}.png"),
                format="PNG",
                optimize=True,
            )
    print("Saved monochrome notification small icons for ReDawn + 5 pets")

    # 4. Full-color circular notification avatars in assets/pets/<id>/avatar.png
    for pet_id in PETS:
        av = create_pet_avatar(pet_id, size=192)
        av_path = os.path.join(ROOT, "assets", "pets", pet_id, "avatar.png")
        av.save(av_path, format="PNG", optimize=True)
        print(f"Saved avatar: {av_path}")


if __name__ == "__main__":
    main()
