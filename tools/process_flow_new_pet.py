"""Clean chroma-key & locked-bbox alignment helper for Google Flow Nano Banana 3
(2K green-screen) character portraits and pixel-locked expression edits.
"""
from __future__ import annotations

import argparse
import sys
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw

sys.path.insert(0, str(Path(__file__).resolve().parent))
from extract_flow_video_assets import chroma_key_frame, find_stable_bbox


def clean_green_watermark(raw: np.ndarray, is_square: bool) -> np.ndarray:
    """Safely clears only pure-green-corner sparkle watermarks without touching fur/clothes."""
    out = raw.copy()
    h, w, _ = out.shape
    if is_square:
        # Only replace pixels inside the tiny bottom-right corner that are near the green background
        region = out[int(h * 0.78) :, int(w * 0.78) :]
        r, g, b = region[:, :, 0].astype(float), region[:, :, 1].astype(float), region[:, :, 2].astype(float)
        green_excess = g - np.maximum(r, b)
        mask = (green_excess > 30.0) & (g > 110.0)
        region[mask] = np.array([0, 255, 0], dtype=np.uint8)
        out[int(h * 0.78) :, int(w * 0.78) :] = region
    return out


def remove_translucent_diamond_on_solid_sleeve(rgba: Image.Image) -> Image.Image:
    """No-op safe placeholder; keeps sleeve pixels intact unless clearly outside."""
    return rgba


def process_base_portrait(
    pid: str,
    src: Path,
    out_dir: Path,
    is_square: bool,
    target_h: int = 384,
) -> tuple[tuple[int, int, int, int], int, int]:
    raw = np.array(Image.open(src).convert("RGB"))
    raw = clean_green_watermark(raw, is_square=is_square)
    keyed = chroma_key_frame(raw)
    bbox = find_stable_bbox([keyed], exclude_wm=False)
    crop = keyed.crop(bbox)
    tw = int(round(crop.width * target_h / crop.height))
    out = crop.resize((tw, target_h), Image.Resampling.LANCZOS)
    out_dir.mkdir(parents=True, exist_ok=True)
    out.save(out_dir / "idle.png", optimize=True)

    side = min(tw, int(target_h * (0.78 if is_square else 0.72)))
    top = int(target_h * (0.04 if is_square else 0.0))
    av = out.crop(((tw - side) // 2, top, (tw + side) // 2, top + side)).resize(
        (192, 192), Image.Resampling.LANCZOS
    )
    av.save(out_dir / "avatar.png", optimize=True)
    print(f"{pid}: {raw.shape[1]}x{raw.shape[0]} -> bbox={bbox} -> {tw}x{target_h} ({(out_dir / 'idle.png').stat().st_size}B)")
    return bbox, tw, target_h


def process_expression_edit(
    pid: str,
    expr_name: str,
    src: Path,
    base_src: Path,
    out_dir: Path,
    is_square: bool,
    target_h: int = 384,
) -> None:
    """Locks edit onto the exact bbox & outer silhouette of base idle.png so ZERO shift occurs."""
    idle_im = Image.open(out_dir / "idle.png").convert("RGBA")
    tw, th = idle_im.size
    idle_arr = np.array(idle_im, dtype=np.float32)

    base_raw = clean_green_watermark(np.array(Image.open(base_src).convert("RGB")), is_square=is_square)
    base_keyed = chroma_key_frame(base_raw)
    bbox = find_stable_bbox([base_keyed], exclude_wm=False)

    edit_img = Image.open(src).convert("RGB")
    if edit_img.size != (base_raw.shape[1], base_raw.shape[0]):
        edit_img = edit_img.resize((base_raw.shape[1], base_raw.shape[0]), Image.Resampling.LANCZOS)
    edit_raw = clean_green_watermark(np.array(edit_img), is_square=is_square)
    edit_keyed = chroma_key_frame(edit_raw)
    aligned = edit_keyed.crop(bbox).resize((tw, th), Image.Resampling.LANCZOS)
    ed_arr = np.array(aligned, dtype=np.float32)

    # Blend strictly inside the interior face/head region while keeping outer
    # silhouette alpha & clothing/ears 100% locked to idle.png (zero flicker!)
    yy, xx = np.mgrid[0:th, 0:tw]
    if is_square:
        cy, cx, ry, rx = th * 0.41, tw * 0.50, th * 0.28, tw * 0.37
        feather = 0.14
    else:
        cy, cx, ry, rx = th * 0.29, tw * 0.50, th * 0.16, tw * 0.26
        feather = 0.20
    dist = np.sqrt(((yy - cy) / ry) ** 2 + ((xx - cx) / rx) ** 2)
    mask = np.clip((1.0 - dist) / feather, 0.0, 1.0)
    mask *= (idle_arr[:, :, 3] > 235).astype(np.float32)
    mask = mask[:, :, None]

    comp = idle_arr.copy()
    comp[:, :, :3] = idle_arr[:, :, :3] * (1.0 - mask) + ed_arr[:, :, :3] * mask
    out_im = Image.fromarray(np.clip(comp, 0, 255).astype(np.uint8), mode="RGBA")
    dst = out_dir / f"{expr_name}.png"
    out_im.save(dst, optimize=True)
    print(f"  {pid}/{expr_name}.png -> {dst.stat().st_size}B")


def main() -> None:
    p = argparse.ArgumentParser()
    p.add_argument("--mode", choices=["bases", "expr"], required=True)
    p.add_argument("--pet", default="")
    p.add_argument("--base", default="")
    p.add_argument("--expr", default="")
    p.add_argument("--src", default="")
    p.add_argument("--square", action="store_true")
    p.add_argument("--sheet", default="")
    args = p.parse_args()

    dl = Path(r"C:\Users\Ton\.gemini\antigravity\brain\ab891286-a5a6-4db5-b03e-b261f34f6087\browser_sandbox\downloads")
    if args.mode == "bases":
        items = [
            ("shiba_pup", dl / "Shiba_Inu_puppy_wearing_scarf_427b383a.png", True),
            ("cream_bunny", dl / "Bunny_wearing_peach_ribbon_bow_855efea7.png", True),
            ("snow_fox", dl / "White_fox_spirit_mascot_portrait_7eacd182.png", True),
            ("cozy_senior", dl / "Young_man_smiling_portrait_0e97bc19.png", False),
        ]
        sheet = Image.new("RGBA", (260 * 4 + 16, 400), (242, 236, 226, 255))
        d = ImageDraw.Draw(sheet)
        for i, (pid, src, sq) in enumerate(items):
            pet_dir = Path(rf"d:\redawn\assets\pets\{pid}")
            process_base_portrait(pid, src, pet_dir, is_square=sq)
            out = Image.open(pet_dir / "idle.png").convert("RGBA")
            thumb = out.copy()
            thumb.thumbnail((244, 340), Image.Resampling.LANCZOS)
            sheet.alpha_composite(thumb, (8 + i * 260 + (244 - thumb.width) // 2, 34 + (340 - thumb.height) // 2))
            d.text((8 + i * 260 + 10, 8), pid, fill=(40, 35, 32, 255))
        if args.sheet:
            sheet.convert("RGB").save(args.sheet)
            print("Saved sheet ->", args.sheet)
    else:
        process_expression_edit(
            args.pet,
            args.expr,
            Path(args.src),
            Path(args.base),
            Path(rf"d:\redawn\assets\pets\{args.pet}"),
            is_square=args.square,
        )


if __name__ == "__main__":
    main()
