"""Pixel-locked animation frame builder for ReDawn Living Pets.

Takes an edited green-screen expression frame (blink / talk / closed) plus its
reference green-screen `idle` image, chroma-keys cleanly onto the EXACT SAME
bounding box & canvas dimensions as the existing `assets/pets/<pet>/idle.png`
so switching frames causes ZERO jitter/shift during blinking & lip-sync.
"""
from __future__ import annotations

import argparse
import os
import sys
from pathlib import Path
import numpy as np
from PIL import Image

sys.path.insert(0, str(Path(__file__).resolve().parent))
from process_pet_assets import chroma_key_green


def chroma_key_raw(img: Image.Image, green_diff_low: float = 22.0, green_diff_high: float = 65.0) -> Image.Image:
    """Chroma-key without cropping/resizing so coordinates stay locked."""
    from collections import deque

    arr = np.array(img.convert("RGBA"), dtype=np.float32)
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]
    max_rb = np.maximum(r, b)
    green_excess = g - max_rb
    is_green_bg = (green_excess > green_diff_low) & (g > 60.0)

    h, w = is_green_bg.shape
    visited = np.zeros((h, w), dtype=bool)
    queue: deque[tuple[int, int]] = deque()
    for x in range(w):
        for y in (0, h - 1):
            if is_green_bg[y, x] and not visited[y, x]:
                visited[y, x] = True
                queue.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if is_green_bg[y, x] and not visited[y, x]:
                visited[y, x] = True
                queue.append((y, x))
    while queue:
        cy, cx = queue.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx] and is_green_bg[ny, nx]:
                visited[ny, nx] = True
                queue.append((ny, nx))

    vivid_green = (green_excess > 75.0) & (g > 130.0) & (r < 130.0) & (b < 130.0)
    bg_mask = visited | vivid_green

    alpha = np.full((h, w), 255.0, dtype=np.float32)
    alpha[bg_mask] = 0.0

    edge_zone = np.zeros((h, w), dtype=bool)
    for dy in (-2, -1, 0, 1, 2):
        for dx in (-2, -1, 0, 1, 2):
            if dy == 0 and dx == 0:
                continue
            edge_zone |= np.roll(np.roll(bg_mask, dy, axis=0), dx, axis=1)
    edge_zone &= ~bg_mask

    edge_excess = np.clip(green_excess, 0.0, green_diff_high)
    edge_alpha = 255.0 * (1.0 - np.clip((edge_excess - 8.0) / (green_diff_high - 8.0), 0.0, 0.9))
    alpha[edge_zone] = np.minimum(alpha[edge_zone], edge_alpha[edge_zone])
    spill_mask = edge_zone & (g > max_rb)
    arr[:, :, 1][spill_mask] = np.minimum(g[spill_mask], max_rb[spill_mask] + 2.0)
    alpha[alpha < 20.0] = 0.0
    arr[:, :, 3] = alpha
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")


def build_aligned_frame(src_path: str, ref_path: str, idle_png_path: str, dst_path: str, region_mode: str = "full") -> None:
    """Align edited frame onto idle.png's exact dimensions.

    When `region_mode` is `'eyes'` or `'mouth'`, only the softly feathered edit
    delta in the facial zone is pasted onto `idle.png`, guaranteeing 100.0%
    pixel-locked hair, clothing, shoulders, and hands with zero flicker!
    """
    idle_img = Image.open(idle_png_path).convert("RGBA")
    target_w, target_h = idle_img.size

    src_img = Image.open(src_path).convert("RGB")
    ref_img = Image.open(ref_path).convert("RGB")
    if src_img.size != ref_img.size:
        src_img = src_img.resize(ref_img.size, Image.Resampling.LANCZOS)

    # Extract bounding box from reference green-screen (matches exact centered crop)
    ref_keyed = chroma_key_raw(ref_img)
    bbox = ref_keyed.getbbox()
    if bbox is None:
        raise ValueError(f"Empty alpha in ref image: {ref_path}")

    src_keyed = chroma_key_raw(src_img)
    src_crop = src_keyed.crop(bbox)
    pad = 8
    padded = Image.new("RGBA", (src_crop.width + pad * 2, src_crop.height + pad * 2), (0, 0, 0, 0))
    padded.paste(src_crop, (pad, pad))
    aligned = padded.resize((target_w, target_h), Image.Resampling.LANCZOS)

    if region_mode == "full":
        final = aligned
    else:
        # Compare aligned with idle and keep only changes inside the facial mask
        idle_arr = np.array(idle_img, dtype=np.float32)
        edit_arr = np.array(aligned, dtype=np.float32)
        yy, xx = np.mgrid[0:target_h, 0:target_w]
        # Generous feathered mask covering the face region (centered horizontally)
        if region_mode == "eyes":
            cy, cx, ry, rx = target_h * 0.28, target_w * 0.50, target_h * 0.14, target_w * 0.34
        elif region_mode == "mouth":
            cy, cx, ry, rx = target_h * 0.40, target_w * 0.50, target_h * 0.10, target_w * 0.22
        else:
            cy, cx, ry, rx = target_h * 0.33, target_w * 0.50, target_h * 0.20, target_w * 0.36
        dist = np.sqrt(((yy - cy) / ry) ** 2 + ((xx - cx) / rx) ** 2)
        mask = np.clip((1.0 - dist) / 0.28, 0.0, 1.0)
        # Keep the outer anti-aliased silhouette 100% locked to idle.png so zero
        # green-screen fringe or jagged alpha boundary ever bleeds into the face edit.
        solid_idle = idle_arr[:, :, 3] >= 250.0
        interior = solid_idle.copy()
        for dy in range(-3, 4):
            for dx in range(-3, 4):
                if dy == 0 and dx == 0:
                    continue
                interior &= np.roll(np.roll(solid_idle, dy, axis=0), dx, axis=1)
        # Also skip pixels whose source alpha is not completely opaque (avoids halo near fingers/hair gaps).
        interior &= (edit_arr[:, :, 3] >= 250.0)
        # Prevent bright green chroma spill from ever leaking inside the mask.
        src_green_excess = edit_arr[:, :, 1] - np.maximum(edit_arr[:, :, 0], edit_arr[:, :, 2])
        interior &= (src_green_excess < 18.0)
        mask = np.where(interior, mask, 0.0)
        # Preserve idle alpha strictly so outer contour never shimmers
        out_arr = idle_arr.copy()
        for c in range(3):
            out_arr[:, :, c] = idle_arr[:, :, c] * (1.0 - mask) + edit_arr[:, :, c] * mask
        out_arr[:, :, 3] = idle_arr[:, :, 3]
        final = Image.fromarray(np.clip(out_arr, 0, 255).astype(np.uint8), mode="RGBA")

    os.makedirs(os.path.dirname(dst_path), exist_ok=True)
    final.save(dst_path, format="PNG", optimize=True)
    print(f"Built {dst_path} ({final.size[0]}x{final.size[1]}, {os.path.getsize(dst_path)} bytes, mode={region_mode})")


def build_contact_sheet(pet_dir: str, out_path: str) -> None:
    names = [n for n in ["idle.png", "closed.png", "talk.png", "blink.png", "comforting.png", "warm.png"] if os.path.exists(os.path.join(pet_dir, n))]
    if not names:
        return
    imgs = [Image.open(os.path.join(pet_dir, n)).convert("RGBA") for n in names]
    max_h = max(i.height for i in imgs)
    total_w = sum(i.width + 12 for i in imgs) + 12
    sheet = Image.new("RGBA", (total_w, max_h + 24), (240, 236, 228, 255))
    x = 12
    for i in imgs:
        sheet.paste(i, (x, 12), i)
        x += i.width + 12
    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    sheet.save(out_path)
    print(f"Contact sheet -> {out_path}")


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--src", required=True)
    p.add_argument("--ref", required=True)
    p.add_argument("--idle", required=True)
    p.add_argument("--dst", required=True)
    p.add_argument("--mode", choices=["full", "eyes", "mouth", "face"], default="face")
    p.add_argument("--sheet", default="")
    args = p.parse_args()
    build_aligned_frame(args.src, args.ref, args.idle, args.dst, region_mode=args.mode)
    if args.sheet:
        build_contact_sheet(os.path.dirname(args.dst), args.sheet)
