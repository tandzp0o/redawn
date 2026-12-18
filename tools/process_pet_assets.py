"""Clean chroma-key cutout processor for ReDawn Pet sprites."""
import argparse
import os
from collections import deque
import numpy as np
from PIL import Image


def chroma_key_green(
    img: Image.Image,
    crop_bottom_ratio: float = 1.0,
    green_diff_low: float = 22.0,
    green_diff_high: float = 65.0,
    max_size: int = 384,
) -> Image.Image:
    rgba = img.convert("RGBA")
    if crop_bottom_ratio < 0.999:
        w, h = rgba.size
        rgba = rgba.crop((0, 0, w, int(h * crop_bottom_ratio)))

    arr = np.array(rgba, dtype=np.float32)
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]

    # Green dominance metric
    max_rb = np.maximum(r, b)
    green_excess = g - max_rb

    # Candidate background mask: pixels strongly green-dominant and bright enough
    is_green_bg = (green_excess > green_diff_low) & (g > 60.0)

    # Border flood-fill so we ONLY remove green connected to the image edges
    # (preserves any green eyes/accessories safely inside the character!)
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

    # Also catch enclosed green holes inside hair/arms that are vivid chroma green
    vivid_green = (green_excess > 75.0) & (g > 130.0) & (r < 130.0) & (b < 130.0)
    bg_mask = visited | vivid_green

    # Build smooth alpha near edges of bg_mask
    alpha = np.full((h, w), 255.0, dtype=np.float32)
    alpha[bg_mask] = 0.0

    # Dilate bg_mask by 2 pixels for soft anti-aliased edge ramp + spill removal
    edge_zone = np.zeros((h, w), dtype=bool)
    for dy in (-2, -1, 0, 1, 2):
        for dx in (-2, -1, 0, 1, 2):
            if dy == 0 and dx == 0:
                continue
            shifted = np.roll(np.roll(bg_mask, dy, axis=0), dx, axis=1)
            edge_zone |= shifted
    edge_zone &= ~bg_mask

    # Soft alpha ramp on edge pixels with residual green
    edge_excess = np.clip(green_excess, 0.0, green_diff_high)
    edge_alpha = 255.0 * (1.0 - np.clip((edge_excess - 8.0) / (green_diff_high - 8.0), 0.0, 0.9))
    alpha[edge_zone] = np.minimum(alpha[edge_zone], edge_alpha[edge_zone])

    # Green spill suppression on edge pixels (clamp G <= max(R, B) + 4)
    spill_mask = edge_zone & (g > max_rb)
    arr[:, :, 1][spill_mask] = np.minimum(g[spill_mask], max_rb[spill_mask] + 2.0)

    # Remove faint stray semi-transparent fringes (< 20 alpha)
    alpha[alpha < 20.0] = 0.0
    arr[:, :, 3] = alpha

    out = Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")
    bbox = out.getbbox()
    if bbox:
        out = out.crop(bbox)

    # Add small 8px padding and resize cleanly to max_size
    pad = 8
    padded = Image.new("RGBA", (out.width + pad * 2, out.height + pad * 2), (0, 0, 0, 0))
    padded.paste(out, (pad, pad))
    padded.thumbnail((max_size, max_size), Image.Resampling.LANCZOS)
    return padded


def process_file(src: str, dst: str, crop_bottom: float = 1.0) -> None:
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    img = Image.open(src)
    res = chroma_key_green(img, crop_bottom_ratio=crop_bottom)
    res.save(dst, format="PNG", optimize=True)
    print(f"Processed {src} -> {dst} ({res.size[0]}x{res.size[1]}, {os.path.getsize(dst)} bytes)")


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--src", required=True)
    parser.add_argument("--dst", required=True)
    parser.add_argument("--crop-bottom", type=float, default=1.0)
    args = parser.parse_args()
    process_file(args.src, args.dst, crop_bottom=args.crop_bottom)
