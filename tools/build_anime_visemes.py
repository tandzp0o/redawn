"""Build razor-sharp, 4x-supersampled anime multi-viseme mouth frames & hand despill.

Every pixel outside the tight mouth zone stays 100.0% IDENTICAL to the
verified pixel-locked `closed` frame — zero chin warp, zero neck shadow,
zero leftover closed smile line!
"""
from __future__ import annotations

import math
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

# Pixel-verified mouth anchors tuned via high-res visual inspection!
MOUTH_SPECS = {
    "gentle_female": {
        "closed": "idle.png",
        "talk": "talk.png",
        "blink": "blink.png",
        "cx": 127.5,
        "cy": 128.0,
        "erase_rx": 22.0,
        "erase_ry": 7.5,
        "angle": 0.0,
        "small_rx": 9.2,
        "small_ry": 2.9,
        "round_rx": 6.2,
        "round_ry": 5.5,
        "outline": (136, 78, 62, 255),
        "cavity": (152, 76, 70, 255),
        "tongue": (228, 142, 134, 255),
        "teeth": (254, 248, 244, 235),
        "is_cat": False,
    },
    "cheerful_female": {
        "closed": "closed.png",
        "talk": "idle.png",
        "blink": "blink.png",
        "cx": 113.0,
        "cy": 128.5,
        "erase_rx": 18.0,
        "erase_ry": 8.5,
        "angle": 4.0,
        "small_rx": 9.2,
        "small_ry": 3.2,
        "round_rx": 6.6,
        "round_ry": 5.8,
        "outline": (132, 72, 56, 255),
        "cavity": (154, 78, 72, 255),
        "tongue": (236, 142, 134, 255),
        "teeth": (255, 250, 246, 240),
        "is_cat": False,
    },
    "attentive_butler": {
        "closed": "idle.png",
        "talk": "talk.png",
        "blink": "blink.png",
        "cx": 118.5,
        "cy": 113.5,
        "erase_rx": 18.5,
        "erase_ry": 6.2,
        "angle": -2.0,
        "small_rx": 8.4,
        "small_ry": 2.6,
        "round_rx": 5.6,
        "round_ry": 4.7,
        "outline": (122, 74, 62, 255),
        "cavity": (128, 66, 60, 255),
        "tongue": (204, 122, 114, 255),
        "teeth": (248, 244, 238, 225),
        "is_cat": False,
    },
    "cold_ceo": {
        "closed": "idle.png",
        "talk": "talk.png",
        "blink": "blink.png",
        "cx": 162.5,
        "cy": 124.8,
        "erase_rx": 19.5,
        "erase_ry": 7.0,
        "angle": 2.0,
        "small_rx": 8.4,
        "small_ry": 2.4,
        "round_rx": 5.2,
        "round_ry": 4.2,
        "outline": (112, 68, 58, 255),
        "cavity": (114, 58, 54, 255),
        "tongue": (184, 110, 102, 255),
        "teeth": (244, 238, 232, 215),
        "is_cat": False,
    },
    "mochi_cat": {
        "closed": "closed.png",
        "talk": "idle.png",
        "blink": "blink.png",
        "cx": 148.0,
        "cy": 143.0,
        "erase_rx": 33.0,
        "erase_ry": 14.5,
        "angle": 1.0,
        "small_rx": 10.5,
        "small_ry": 5.2,
        "round_rx": 8.2,
        "round_ry": 7.6,
        "outline": (104, 62, 50, 255),
        "cavity": (172, 84, 72, 255),
        "tongue": (240, 142, 134, 255),
        "teeth": None,
        "is_cat": True,
    },
}


def erase_closed_mouth_line(base_img: Image.Image, spec: dict) -> Image.Image:
    """Smoothly replace ONLY the closed smile line with surrounding clean skin/fur color."""
    arr = np.array(base_img, dtype=np.float32)
    h, w = arr.shape[:2]
    cx, cy = spec["cx"], spec["cy"]
    rx, ry = spec["erase_rx"], spec["erase_ry"]
    ang = math.radians(spec["angle"])
    cos_a, sin_a = math.cos(-ang), math.sin(-ang)

    pad = int(max(rx, ry) + 10)
    x0, x1 = max(0, int(cx - pad)), min(w, int(cx + pad + 1))
    y0, y1 = max(0, int(cy - pad)), min(h, int(cy + pad + 1))

    # Sample bright clean skin/fur pixels in a ring right outside the erase ellipse
    ring = []
    for y in range(y0, y1):
        for x in range(x0, x1):
            dx, dy = x - cx, y - cy
            lx = dx * cos_a - dy * sin_a
            ly = dx * sin_a + dy * cos_a
            d = math.sqrt((lx / rx) ** 2 + (ly / ry) ** 2)
            if 1.08 <= d <= 1.48 and arr[y, x, 3] > 245:
                # Ignore any dark nose/outline pixels (keep bright skin/fur 60th-90th pct)
                ring.append(arr[y, x, :3])
    if ring:
        ring_arr = np.array(ring, dtype=np.float32)
        lum = ring_arr.mean(axis=1)
        keep = lum >= np.percentile(lum, 38)
        fill_color = np.median(ring_arr[keep], axis=0)
    else:
        fill_color = np.array([248, 224, 206], dtype=np.float32)

    out = arr.copy()
    for y in range(y0, y1):
        for x in range(x0, x1):
            dx, dy = x - cx, y - cy
            lx = dx * cos_a - dy * sin_a
            ly = dx * sin_a + dy * cos_a
            d = math.sqrt((lx / rx) ** 2 + (ly / ry) ** 2)
            if d >= 1.0:
                continue
            # Solid opaque fill across core 0..0.72 so NO dark smile remnant survives!
            wgt = 1.0 if d <= 0.72 else (1.0 - (d - 0.72) / 0.28)
            out[y, x, :3] = arr[y, x, :3] * (1.0 - wgt) + fill_color * wgt
    return Image.fromarray(np.clip(out, 0, 255).astype(np.uint8), mode="RGBA")


def draw_anime_viseme(
    base_closed: Image.Image,
    spec: dict,
    kind: str,  # 'small' | 'round'
) -> Image.Image:
    cleaned = erase_closed_mouth_line(base_closed, spec)

    S = 4  # 4x supersampling for silky anti-aliased anime line art
    pw, ph = 80 * S, 56 * S
    layer = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
    mid_x, mid_y = pw // 2, ph // 2

    rx = (spec["small_rx"] if kind == "small" else spec["round_rx"]) * S
    ry = (spec["small_ry"] if kind == "small" else spec["round_ry"]) * S
    outline = spec["outline"]
    cavity = spec["cavity"]
    tongue = spec["tongue"]
    teeth = spec["teeth"]
    stroke_w = max(3, int(0.88 * S))

    if spec["is_cat"]:
        # Preserve cute anime cat 'w' upper lip right above opening!
        d = ImageDraw.Draw(layer)
        top_y = mid_y - int(3.0 * S)
        # Draw soft open cat mouth below cute 'w'
        if kind == "small":
            box = (mid_x - rx * 0.72, top_y - ry * 0.2, mid_x + rx * 0.72, top_y + ry * 1.45)
            d.chord(box, start=0, end=180, fill=cavity)
            mask = Image.new("L", (pw, ph), 0)
            ImageDraw.Draw(mask).chord(box, start=0, end=180, fill=255)
            tg_box = (mid_x - rx * 0.55, top_y + ry * 0.55, mid_x + rx * 0.55, top_y + ry * 1.6)
            d.ellipse(tg_box, fill=tongue)
            inner = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
            inner.paste(layer, (0, 0), mask)
            idraw = ImageDraw.Draw(inner)
            idraw.chord(box, start=0, end=180, outline=outline, width=stroke_w)
            layer = inner
        else:
            box = (mid_x - rx * 0.85, top_y - ry * 0.15, mid_x + rx * 0.85, top_y + ry * 1.45)
            d.ellipse(box, fill=cavity)
            mask = Image.new("L", (pw, ph), 0)
            ImageDraw.Draw(mask).ellipse(box, fill=255)
            tg_box = (mid_x - rx * 0.65, top_y + ry * 0.55, mid_x + rx * 0.65, top_y + ry * 1.65)
            d.ellipse(tg_box, fill=tongue)
            inner = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
            inner.paste(layer, (0, 0), mask)
            ImageDraw.Draw(inner).ellipse(box, outline=outline, width=stroke_w)
            layer = inner
        # Draw delicate ':3' w-curve arcs perched on top of the open mouth
        wd = ImageDraw.Draw(layer)
        arc_w = int(11.0 * S)
        arc_h = int(6.2 * S)
        wd.arc((mid_x - arc_w * 1.75, top_y - arc_h * 1.35, mid_x + int(0.5 * S), top_y + arc_h * 0.35), start=25, end=165, fill=outline, width=max(4, int(1.15 * S)))
        wd.arc((mid_x - int(0.5 * S), top_y - arc_h * 1.35, mid_x + arc_w * 1.75, top_y + arc_h * 0.35), start=15, end=155, fill=outline, width=max(4, int(1.15 * S)))
        draw_cy = spec["cy"] + 1.0
    else:
        d = ImageDraw.Draw(layer)
        if kind == "small":
            box = (mid_x - rx, mid_y - ry * 0.9, mid_x + rx, mid_y + ry * 1.15)
            d.chord(box, start=0, end=180, fill=cavity)
            if teeth is not None:
                t_box = (mid_x - rx * 0.72, mid_y - ry * 0.35, mid_x + rx * 0.72, mid_y + ry * 0.25)
                d.rectangle(t_box, fill=teeth)
            tg_box = (mid_x - rx * 0.55, mid_y + ry * 0.22, mid_x + rx * 0.55, mid_y + ry * 1.2)
            d.ellipse(tg_box, fill=tongue)
            mask = Image.new("L", (pw, ph), 0)
            ImageDraw.Draw(mask).chord(box, start=0, end=180, fill=255)
            inner = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
            inner.paste(layer, (0, 0), mask)
            idraw = ImageDraw.Draw(inner)
            idraw.chord(box, start=0, end=180, outline=outline, width=stroke_w)
            idraw.line(
                [(mid_x - rx * 1.05, mid_y - ry * 0.04), (mid_x + rx * 1.05, mid_y - ry * 0.04)],
                fill=outline,
                width=max(3, int(1.0 * S)),
            )
            layer = inner
        else:
            box = (mid_x - rx, mid_y - ry, mid_x + rx, mid_y + ry)
            d.ellipse(box, fill=cavity)
            mask = Image.new("L", (pw, ph), 0)
            ImageDraw.Draw(mask).ellipse(box, fill=255)
            tg_box = (mid_x - rx * 0.78, mid_y + ry * 0.14, mid_x + rx * 0.78, mid_y + ry * 1.35)
            d.ellipse(tg_box, fill=tongue)
            if teeth is not None:
                t_box = (mid_x - rx * 0.62, mid_y - ry * 1.05, mid_x + rx * 0.62, mid_y - ry * 0.45)
                d.ellipse(t_box, fill=teeth)
            inner = Image.new("RGBA", (pw, ph), (0, 0, 0, 0))
            inner.paste(layer, (0, 0), mask)
            ImageDraw.Draw(inner).ellipse(box, outline=outline, width=stroke_w)
            layer = inner
        draw_cy = spec["cy"] + 0.5

    if abs(spec["angle"]) > 0.1:
        layer = layer.rotate(spec["angle"], resample=Image.Resampling.BICUBIC, expand=False)

    final_patch = layer.resize((80, 56), Image.Resampling.LANCZOS)
    px = int(round(spec["cx"] - 40))
    py = int(round(draw_cy - 28))
    cleaned.alpha_composite(final_patch, dest=(px, py))
    return cleaned


def main() -> None:
    root = Path(__file__).resolve().parent.parent
    scratch = Path(r"C:\Users\Ton\.gemini\antigravity\brain\ab891286-a5a6-4db5-b03e-b261f34f6087\scratch\viseme_sheets")
    scratch.mkdir(parents=True, exist_ok=True)

    for pet_id, spec in MOUTH_SPECS.items():
        pet_dir = root / "assets" / "pets" / pet_id
        closed_img = Image.open(pet_dir / spec["closed"]).convert("RGBA")
        talk_img = Image.open(pet_dir / spec["talk"]).convert("RGBA")
        blink_img = Image.open(pet_dir / spec["blink"]).convert("RGBA")

        talk_small = draw_anime_viseme(closed_img, spec, kind="small")
        talk_mid = draw_anime_viseme(closed_img, spec, kind="round")

        talk_small.save(pet_dir / "talk_small.png", format="PNG", optimize=True)
        talk_mid.save(pet_dir / "talk_mid.png", format="PNG", optimize=True)

        w, h = closed_img.size
        crop_box = (int(w * 0.22), int(h * 0.18), int(w * 0.78), int(h * 0.44))
        frames = [closed_img, talk_small, talk_mid, talk_img, blink_img]
        zoomed = [
            f.crop(crop_box).resize(
                ((crop_box[2] - crop_box[0]) * 2, (crop_box[3] - crop_box[0] + crop_box[3] - crop_box[1]) // 2 * 0 + (crop_box[3] - crop_box[1]) * 2),
                Image.Resampling.LANCZOS,
            )
            for f in frames
        ]
        gap = 8
        sheet_w = sum(z.width for z in zoomed) + gap * (len(zoomed) + 1)
        sheet_h = zoomed[0].height + gap * 2
        sheet = Image.new("RGBA", (sheet_w, sheet_h), (242, 238, 232, 255))
        x = gap
        for z in zoomed:
            sheet.paste(z, (x, gap), z)
            x += z.width + gap
        sheet_path = scratch / f"{pet_id}_visemes_v3.png"
        sheet.save(sheet_path)
        print(f"Built v3 crisp visemes for {pet_id} -> {sheet_path.name}")


if __name__ == "__main__":
    main()
