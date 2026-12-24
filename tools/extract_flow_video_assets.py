"""Extract razor-sharp chroma-keyed anime expression frames & contact sheet
from a Google Flow (Veo 3.1 - Lite) green-screen #00FF00 MP4 video.

Also automatically strips the faint bottom-right `Veo` watermark in the green
background by cropping strictly to the character's RGBA bounding box (ignoring
tiny isolated watermark blobs).
"""
from __future__ import annotations

import argparse
import subprocess
from collections import deque
from pathlib import Path
import numpy as np
from PIL import Image, ImageDraw


def chroma_key_frame(rgb: np.ndarray) -> Image.Image:
    """Clean flood-fill + spill-suppressed #00FF00 chroma key."""
    arr = np.concatenate(
        [rgb.astype(np.float32), np.full((*rgb.shape[:2], 1), 255.0, dtype=np.float32)],
        axis=2,
    )
    r, g, b = arr[:, :, 0], arr[:, :, 1], arr[:, :, 2]
    max_rb = np.maximum(r, b)
    green_excess = g - max_rb

    # Detect lime-green background robustly (tolerates minor H.264 compression shifts)
    is_green = (green_excess > 34.0) & (g > 85.0)
    h, w = is_green.shape
    visited = np.zeros((h, w), dtype=bool)
    q: deque[tuple[int, int]] = deque()
    for x in range(w):
        for y in (0, h - 1):
            if is_green[y, x] and not visited[y, x]:
                visited[y, x] = True
                q.append((y, x))
    for y in range(h):
        for x in (0, w - 1):
            if is_green[y, x] and not visited[y, x]:
                visited[y, x] = True
                q.append((y, x))
    while q:
        cy, cx = q.popleft()
        for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
            if 0 <= ny < h and 0 <= nx < w and not visited[ny, nx] and is_green[ny, nx]:
                visited[ny, nx] = True
                q.append((ny, nx))

    # Also knock out enclosed vivid green pockets (between fingers / hair gaps)
    enclosed = (green_excess > 58.0) & (g > 125.0) & (r < 145.0) & (b < 145.0)
    bg = visited | enclosed

    alpha = np.full((h, w), 255.0, dtype=np.float32)
    alpha[bg] = 0.0

    # Smooth 2px anti-aliased transition & strong green despill on edges
    edge = np.zeros((h, w), dtype=bool)
    for dy in (-2, -1, 0, 1, 2):
        for dx in (-2, -1, 0, 1, 2):
            if dy == 0 and dx == 0:
                continue
            edge |= np.roll(np.roll(bg, dy, axis=0), dx, axis=1)
    edge &= ~bg

    edge_alpha = 255.0 * (1.0 - np.clip((green_excess - 10.0) / 48.0, 0.0, 0.92))
    alpha[edge] = np.minimum(alpha[edge], edge_alpha[edge])
    spill = (edge | (green_excess > 14.0)) & (g > max_rb)
    arr[:, :, 1][spill] = np.minimum(g[spill], max_rb[spill] + 2.0)

    # Clear faint Veo watermark ONLY on green background pixels near bottom-right corner
    # (never punch a notch out of opaque character fur, tails, or sleeves!).
    if h >= 400 and w >= 400:
        wm = np.zeros((h, w), dtype=bool)
        wm[h - 48 :, w - 100 :] = True
        near_bg = np.zeros((h, w), dtype=bool)
        for dy in (-3, 0, 3):
            for dx in (-3, 0, 3):
                near_bg |= np.roll(np.roll(bg, dy, axis=0), dx, axis=1)
        alpha[wm & near_bg & (green_excess > 10.0)] = 0.0

    alpha[alpha < 22.0] = 0.0
    arr[:, :, 3] = alpha
    return Image.fromarray(np.clip(arr, 0, 255).astype(np.uint8), mode="RGBA")


def decode_video_frames(mp4_path: Path, max_frames: int = 240) -> tuple[list[np.ndarray], int, int]:
    probe = subprocess.check_output(
        [
            "ffprobe", "-v", "error", "-select_streams", "v:0",
            "-show_entries", "stream=width,height", "-of", "csv=p=0:s=x", str(mp4_path),
        ],
        text=True,
    ).strip()
    w, h = [int(v) for v in probe.split("x")]
    raw = subprocess.check_output(
        ["ffmpeg", "-v", "error", "-i", str(mp4_path), "-f", "rawvideo", "-pix_fmt", "rgb24", "-"]
    )
    frame_size = w * h * 3
    n = min(max_frames, len(raw) // frame_size)
    frames = [np.frombuffer(raw[i * frame_size : (i + 1) * frame_size], dtype=np.uint8).reshape((h, w, 3)) for i in range(n)]
    return frames, w, h


def find_stable_bbox(keyed_frames: list[Image.Image], exclude_wm: bool = True) -> tuple[int, int, int, int]:
    """Compute union bbox of main character across sampled frames (excluding tiny edge dots)."""
    h, w = keyed_frames[0].height, keyed_frames[0].width
    mask_union = np.zeros((h, w), dtype=bool)
    for im in keyed_frames:
        a = np.array(im)[:, :, 3] > 180
        if exclude_wm:
            a[h - 48 :, w - 100 :] = False
        mask_union |= a
    # Require >= 20 opaque pixels in a row/col to ignore stray dust
    row_ok = mask_union.sum(axis=1) >= 20
    col_ok = mask_union.sum(axis=0) >= 20
    ys = np.where(row_ok)[0]
    xs = np.where(col_ok)[0]
    pad = 8
    return (
        max(0, int(xs.min()) - pad),
        max(0, int(ys.min()) - pad),
        min(w, int(xs.max()) + pad + 1),
        min(h, int(ys.max()) + pad + 1),
    )


def save_contact_sheet(mp4_path: Path, out_path: Path, step: int = 8) -> None:
    frames, w, h = decode_video_frames(mp4_path)
    indices = list(range(0, len(frames), step))
    thumbs = []
    for idx in indices:
        im = Image.fromarray(frames[idx], mode="RGB")
        tw = 180
        th = int(round(h * tw / w))
        t = im.resize((tw, th), Image.Resampling.LANCZOS)
        d = ImageDraw.Draw(t)
        d.rectangle((0, 0, 86, 22), fill=(0, 0, 0))
        d.text((6, 4), f"f={idx:03d} ({idx/24:.2f}s)", fill=(255, 255, 255))
        thumbs.append(t)

    cols = 6
    rows = (len(thumbs) + cols - 1) // cols
    tw, th = thumbs[0].size
    sheet = Image.new("RGB", (cols * (tw + 6) + 6, rows * (th + 6) + 6), (30, 30, 36))
    for i, t in enumerate(thumbs):
        r, c = divmod(i, cols)
        sheet.paste(t, (6 + c * (tw + 6), 6 + r * (th + 6)))
    out_path.parent.mkdir(parents=True, exist_ok=True)
    sheet.save(out_path)
    print(f"Saved contact sheet ({len(thumbs)} frames / {len(frames)} total) -> {out_path}")


def export_selected_frames(
    mp4_path: Path,
    pet_dir: Path,
    picks: dict[str, int],
    target_h: int = 384,
) -> None:
    frames, _, _ = decode_video_frames(mp4_path)
    # Sample keyframes across video to lock a consistent crop bbox (zero shifting between frames!)
    sample_indices = sorted(set(list(range(0, len(frames), 12)) + list(picks.values())))
    sample_keyed = [chroma_key_frame(frames[i]) for i in sample_indices]
    bbox = find_stable_bbox(sample_keyed)
    bw, bh = bbox[2] - bbox[0], bbox[3] - bbox[1]
    target_w = int(round(bw * target_h / bh))
    print(f"{pet_dir.name}: locked bbox={bbox} -> canvas {target_w}x{target_h}")

    pet_dir.mkdir(parents=True, exist_ok=True)
    saved = []
    for name, idx in picks.items():
        keyed = chroma_key_frame(frames[idx])
        cropped = keyed.crop(bbox)
        resized = cropped.resize((target_w, target_h), Image.Resampling.LANCZOS)
        dst = pet_dir / f"{name}.png"
        resized.save(dst, format="PNG", optimize=True)
        saved.append(f"{name}.png (f={idx}, {dst.stat().st_size}B)")
    print("  Exported:", ", ".join(saved))


if __name__ == "__main__":
    p = argparse.ArgumentParser()
    p.add_argument("--mp4", required=True)
    p.add_argument("--sheet", default="")
    p.add_argument("--step", type=int, default=6)
    p.add_argument("--pet-dir", default="")
    p.add_argument("--picks", default="", help="comma-separated name=frame_idx")
    p.add_argument("--height", type=int, default=384)
    args = p.parse_args()

    mp4 = Path(args.mp4)
    if args.sheet:
        save_contact_sheet(mp4, Path(args.sheet), step=args.step)
    if args.pet_dir and args.picks:
        picks_map = {}
        for item in args.picks.split(","):
            k, v = item.split("=")
            picks_map[k.strip()] = int(v.strip())
        export_selected_frames(mp4, Path(args.pet_dir), picks_map, target_h=args.height)
