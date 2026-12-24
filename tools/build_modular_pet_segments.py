"""Build modular 6-clip 24fps RGBA Animated WebP segments for all 15 ReDawn pets.

Each pet outputs 6 pixel-locked clips under `assets/pets/<pet_id>/segments/`:
  1. `seg_idle_breath.webp` (`-loop 0`, 44f = 1.83s): Calm breathing & micro-sway.
  2. `seg_blink.webp`       (`-loop 1`, 10f = 0.42s): Pure eye-close & open.
  3. `seg_smile.webp`       (`-loop 1`, 24f = 1.00s): Warm smile / wink expression.
  4. `seg_head_tilt.webp`   (`-loop 1`, 28f = 1.17s): Neck-pivoted empathetic tilt + blink.
  5. `seg_hand_action.webp` (`-loop 1`, 36f = 1.50s): Hand/arm/prop gesture returning to anchor.
  6. `seg_talk_loop.webp`   (`-loop 0`, 32f = 1.33s): Pure mouth/jaw/face loop over calm breath.

Every clip shares ONE unified bounding box and ONE neutral `anchor_frame` per pet so
frame 0 and the final frame of all 6 clips match cleanly for zero-jump runtime switches.
"""
from __future__ import annotations

import argparse
from concurrent.futures import ProcessPoolExecutor, as_completed
from dataclasses import dataclass
import json
import math
from pathlib import Path
import struct
import subprocess
import sys
import time

import numpy as np
from PIL import Image, ImageDraw, ImageFilter

TOOLS_DIR = Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from build_smooth_pet_loops import (  # noqa: E402
    DEFAULT_DOWNLOADS_DIR,
    PETS_DIR,
    VEO_MP4_MAP,
    clean_alpha,
    even_round,
    inspect_webp_anim,
    make_boomerang,
)
from extract_flow_video_assets import (  # noqa: E402
    chroma_key_frame,
    decode_video_frames,
    find_stable_bbox,
)

FPS = 24
TARGET_H = 304
MAX_TOTAL_BYTES = 20 * 1024 * 1024

# Pets synthesized from crisp unclipped 2K PNGs:
# - `cream_bunny`: MP4 had cropped ears.
# - `mochi_cat`: MP4 had clipped left arm & right tail (`err=22.9` vs unclipped 329x384 PNGs).
PNG_SYNTH_PETS = {"cream_bunny", "mochi_cat"}
ALL_PETS = [pid for pid in list(VEO_MP4_MAP.keys()) + ["cream_bunny"]]

SEGMENT_SPECS = [
    ("seg_idle_breath", 0),
    ("seg_blink", 1),
    ("seg_smile", 1),
    ("seg_head_tilt", 1),
    ("seg_hand_action", 1),
    ("seg_talk_loop", 0),
]


@dataclass(frozen=True)
class PetLandmarks:
    # Eye mask box (fractions of canvas W, H) for seg_blink & mid-tilt blink
    eye_box: tuple[float, float, float, float]
    # Face/expression box for seg_smile
    smile_box: tuple[float, float, float, float]
    # Head/face/jaw box for seg_talk_loop (strictly excludes arms/torso)
    talk_box: tuple[float, float, float, float]
    # Mouth scoring box (for selecting active speaking window from Veo MP4)
    mouth_box: tuple[float, float, float, float]
    # Neck pivot y-fraction & horizontal head-mask bounds for seg_head_tilt
    neck_y: float
    head_x0: float
    head_x1: float
    # Preferred expression PNG for seg_smile
    smile_candidates: tuple[str, ...] = ("wink.png", "blink.png")
    # Whether the character is an animal/chibi (wider ear/snout proportions)
    is_animal: bool = False
    # Optional horizontal exclusion zone inside eye/smile box (not needed usually)
    max_expr_shift: int = 2
    # Head-tilt rotation angle in degrees
    tilt_deg: float = 4.2


DEFAULT_HUMANOID = PetLandmarks(
    eye_box=(0.26, 0.16, 0.74, 0.34),
    smile_box=(0.22, 0.14, 0.78, 0.42),
    talk_box=(0.20, 0.08, 0.80, 0.44),
    mouth_box=(0.33, 0.28, 0.67, 0.42),
    neck_y=0.43,
    head_x0=0.14,
    head_x1=0.86,
    smile_candidates=("wink.png", "blink.png"),
    is_animal=False,
)

PET_LANDMARKS: dict[str, PetLandmarks] = {
    "gentle_female": PetLandmarks(
        eye_box=(0.27, 0.18, 0.68, 0.34),
        smile_box=(0.24, 0.15, 0.70, 0.42),
        talk_box=(0.22, 0.08, 0.72, 0.44),
        mouth_box=(0.35, 0.30, 0.60, 0.41),
        neck_y=0.43,
        head_x0=0.14,
        head_x1=0.73,  # keep raised waving hand on right un-rotated!
        smile_candidates=("wink.png", "blink.png"),
        max_expr_shift=1,
    ),
    "cheerful_female": PetLandmarks(
        eye_box=(0.24, 0.15, 0.68, 0.33),
        smile_box=(0.22, 0.14, 0.70, 0.41),
        talk_box=(0.18, 0.07, 0.72, 0.43),
        mouth_box=(0.33, 0.29, 0.60, 0.40),
        neck_y=0.42,
        head_x0=0.10,
        head_x1=0.72,  # keep peace-sign hand on right anchored!
        # `closed.png` is byte-identical to `idle.png`! Use `wink.png` for a vivid warm smile.
        smile_candidates=("wink.png", "blink.png"),
        max_expr_shift=1,
    ),
    "attentive_butler": PetLandmarks(
        eye_box=(0.29, 0.13, 0.67, 0.29),
        smile_box=(0.27, 0.12, 0.69, 0.36),
        talk_box=(0.24, 0.06, 0.72, 0.38),
        mouth_box=(0.36, 0.25, 0.60, 0.35),
        neck_y=0.39,
        head_x0=0.18,
        head_x1=0.78,
        # `wink.png` bows deeply (different head pose); `blink.png` is a clean warm smile!
        smile_candidates=("blink.png", "talk.png"),
        max_expr_shift=2,
    ),
    "cold_ceo": PetLandmarks(
        eye_box=(0.28, 0.15, 0.68, 0.31),
        smile_box=(0.25, 0.13, 0.71, 0.40),
        talk_box=(0.22, 0.06, 0.74, 0.41),
        mouth_box=(0.34, 0.27, 0.62, 0.38),
        neck_y=0.41,
        head_x0=0.16,
        head_x1=0.80,
        smile_candidates=("warm.png", "wink.png", "blink.png"),
        max_expr_shift=1,
    ),
    "cozy_senior": PetLandmarks(
        eye_box=(0.30, 0.17, 0.65, 0.32),
        smile_box=(0.30, 0.16, 0.64, 0.40),  # excludes fingers adjusting glasses temple at x>0.64!
        talk_box=(0.22, 0.07, 0.76, 0.43),
        mouth_box=(0.35, 0.28, 0.64, 0.40),
        neck_y=0.43,
        head_x0=0.16,
        head_x1=0.82,
        smile_candidates=("wink.png", "blink.png"),
        max_expr_shift=0,
    ),
    "book_girl": PetLandmarks(
        eye_box=(0.27, 0.16, 0.70, 0.33),
        smile_box=(0.28, 0.15, 0.70, 0.41),  # keeps left temple hand out of mask
        talk_box=(0.20, 0.07, 0.77, 0.44),
        mouth_box=(0.34, 0.29, 0.64, 0.41),
        neck_y=0.43,
        head_x0=0.14,
        head_x1=0.84,
        smile_candidates=("wink.png", "blink.png"),
        max_expr_shift=1,
    ),
    "sunny_junior": PetLandmarks(
        eye_box=(0.26, 0.15, 0.66, 0.32),
        smile_box=(0.23, 0.13, 0.69, 0.40),
        talk_box=(0.18, 0.06, 0.71, 0.42),
        mouth_box=(0.32, 0.27, 0.59, 0.39),
        neck_y=0.42,
        head_x0=0.12,
        head_x1=0.72,  # keep waving hand on right anchored!
        smile_candidates=("wink.png", "blink.png"),
        max_expr_shift=1,
    ),
    "tea_maid": PetLandmarks(
        eye_box=(0.29, 0.15, 0.71, 0.31),
        smile_box=(0.26, 0.13, 0.74, 0.39),
        talk_box=(0.21, 0.06, 0.79, 0.40),
        mouth_box=(0.36, 0.27, 0.64, 0.37),
        neck_y=0.40,
        head_x0=0.14,
        head_x1=0.86,
        smile_candidates=("wink.png", "blink.png"),
        max_expr_shift=1,
    ),
    "snow_fox": PetLandmarks(
        eye_box=(0.18, 0.25, 0.82, 0.425),  # cleanly above nose (0.445)
        smile_box=(0.18, 0.20, 0.82, 0.50),
        talk_box=(0.15, 0.06, 0.85, 0.51),
        mouth_box=(0.31, 0.36, 0.69, 0.49),
        neck_y=0.51,
        head_x0=0.04,
        head_x1=0.96,
        smile_candidates=("wink.png", "blink.png"),
        is_animal=True,
        max_expr_shift=0,  # prevent misaligned eye shift!
    ),
    "red_panda": PetLandmarks(
        eye_box=(0.28, 0.18, 0.80, 0.36),
        smile_box=(0.24, 0.16, 0.84, 0.45),
        talk_box=(0.20, 0.05, 0.88, 0.46),
        mouth_box=(0.35, 0.31, 0.72, 0.44),
        neck_y=0.48,
        head_x0=0.18,  # keep left waving paw anchored!
        head_x1=0.96,
        smile_candidates=("wink.png", "blink.png"),
        is_animal=True,
        max_expr_shift=1,
    ),
    "shiba_pup": PetLandmarks(
        eye_box=(0.22, 0.22, 0.78, 0.39),
        smile_box=(0.19, 0.20, 0.81, 0.54),
        talk_box=(0.16, 0.06, 0.84, 0.55),
        mouth_box=(0.30, 0.35, 0.70, 0.52),
        neck_y=0.55,
        head_x0=0.04,
        head_x1=0.96,
        smile_candidates=("wink.png", "blink.png"),
        is_animal=True,
        max_expr_shift=1,
    ),
    "cloud_dragon": PetLandmarks(
        eye_box=(0.18, 0.22, 0.82, 0.44),
        smile_box=(0.15, 0.20, 0.85, 0.53),
        talk_box=(0.12, 0.05, 0.88, 0.54),
        mouth_box=(0.28, 0.36, 0.72, 0.51),
        neck_y=0.53,
        head_x0=0.04,
        head_x1=0.96,
        smile_candidates=("wink.png", "blink.png"),
        is_animal=True,
        max_expr_shift=1,
    ),
    "cozy_penguin": PetLandmarks(
        eye_box=(0.22, 0.22, 0.76, 0.37),
        smile_box=(0.20, 0.20, 0.78, 0.47),
        talk_box=(0.16, 0.06, 0.82, 0.48),
        mouth_box=(0.32, 0.32, 0.66, 0.45),
        neck_y=0.47,
        head_x0=0.06,
        head_x1=0.92,
        smile_candidates=("wink.png", "blink.png"),
        is_animal=True,
        tilt_deg=3.8,
        max_expr_shift=1,
    ),
    "mochi_cat": PetLandmarks(
        eye_box=(0.18, 0.24, 0.72, 0.39),
        smile_box=(0.16, 0.21, 0.74, 0.47),
        talk_box=(0.14, 0.06, 0.76, 0.48),
        mouth_box=(0.28, 0.35, 0.62, 0.46),
        neck_y=0.48,
        head_x0=0.04,
        head_x1=0.77,  # keep raised waving paw anchored!
        smile_candidates=("wink.png", "blink.png"),
        is_animal=True,
    ),
    "cream_bunny": PetLandmarks(
        eye_box=(0.22, 0.26, 0.78, 0.42),
        smile_box=(0.19, 0.24, 0.81, 0.52),
        talk_box=(0.18, 0.06, 0.82, 0.53),
        mouth_box=(0.34, 0.38, 0.66, 0.50),
        neck_y=0.57,  # cleanly below rounded chin outline, right at pink bow knot
        head_x0=0.02,
        head_x1=0.98,
        smile_candidates=("wink.png", "blink.png"),
        is_animal=True,
    ),
}


# ---------------------------------------------------------------------------
# Color / Alpha / Mask Helpers
# ---------------------------------------------------------------------------

def _to_premul(arr: np.ndarray) -> np.ndarray:
    f = arr.astype(np.float32)
    alpha = f[:, :, 3:4] / 255.0
    out = np.empty_like(f)
    out[:, :, :3] = f[:, :, :3] * alpha
    out[:, :, 3:4] = f[:, :, 3:4]
    return out


def _from_premul(pre: np.ndarray) -> np.ndarray:
    a = np.clip(pre[:, :, 3:4], 0.0, 255.0)
    rgb = np.zeros_like(pre[:, :, :3])
    nz = a[:, :, 0] > 0.5
    rgb[nz] = np.clip(pre[:, :, :3][nz] * (255.0 / a[nz]), 0.0, 255.0)
    return np.concatenate([rgb, a], axis=2).astype(np.uint8)


def _img_to_premul(im: Image.Image) -> np.ndarray:
    return _to_premul(np.asarray(im.convert("RGBA"), dtype=np.uint8))


def _premul_to_img(pre: np.ndarray) -> Image.Image:
    return clean_alpha(Image.fromarray(_from_premul(pre), mode="RGBA"))


def _smoothstep(t: float) -> float:
    t = max(0.0, min(1.0, t))
    return t * t * (3.0 - 2.0 * t)


def _blend_premul(a: np.ndarray, b: np.ndarray, t: float) -> np.ndarray:
    if t <= 0.0:
        return a
    if t >= 1.0:
        return b
    return a * (1.0 - t) + b * t


def _blend_masked_premul(
    base: np.ndarray, overlay: np.ndarray, mask: np.ndarray, t: float
) -> np.ndarray:
    if t <= 0.0:
        return base
    w = mask * t
    return base * (1.0 - w) + overlay * w


def _make_ellipse_mask(
    w: int, h: int, box: tuple[float, float, float, float], blur_radius: float = 6.0
) -> np.ndarray:
    x0, y0, x1, y1 = box
    m = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(m)
    d.ellipse(
        (int(round(x0 * w)), int(round(y0 * h)), int(round(x1 * w)), int(round(y1 * h))),
        fill=255,
    )
    if blur_radius > 0:
        m = m.filter(ImageFilter.GaussianBlur(radius=blur_radius))
    return (np.asarray(m, dtype=np.float32) / 255.0)[:, :, None]


def _make_rounded_mask(
    w: int, h: int, box: tuple[float, float, float, float], blur_radius: float = 6.0
) -> np.ndarray:
    x0, y0, x1, y1 = box
    m = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(m)
    rx0, ry0 = int(round(x0 * w)), int(round(y0 * h))
    rx1, ry1 = int(round(x1 * w)), int(round(y1 * h))
    rad = max(4, min(rx1 - rx0, ry1 - ry0) // 3)
    d.rounded_rectangle((rx0, ry0, rx1, ry1), radius=rad, fill=255)
    if blur_radius > 0:
        m = m.filter(ImageFilter.GaussianBlur(radius=blur_radius))
    return (np.asarray(m, dtype=np.float32) / 255.0)[:, :, None]


def _make_head_tilt_mask(w: int, h: int, lm: PetLandmarks) -> np.ndarray:
    """Smooth mask isolating head/ears/hair above collarbone pivot without cutting side hands."""
    m = Image.new("L", (w, h), 0)
    d = ImageDraw.Draw(m)
    hx0 = int(round(lm.head_x0 * w))
    hx1 = int(round(lm.head_x1 * w))
    ny = int(round(lm.neck_y * h))
    d.rectangle((hx0, 0, hx1, ny), fill=255)
    # Soft Gaussian feather across the neck/collarbone seam (tighter for round animal chins)
    blur_r = 5.0 if lm.is_animal else 7.5
    m = m.filter(ImageFilter.GaussianBlur(radius=blur_r))
    arr = np.asarray(m, dtype=np.float32) / 255.0
    # Guarantee completely stationary lower torso/waist/legs below neck_y + 18px
    hard_y = min(h, ny + (14 if lm.is_animal else 20))
    arr[hard_y:, :] = 0.0
    return arr[:, :, None]


def remove_corner_watermark(im: Image.Image) -> Image.Image:
    """Remove detached white/grey Gemini sparkle or Veo watermark blobs in bottom-right corner."""
    from collections import deque

    arr = np.array(im.convert("RGBA"), dtype=np.uint8)
    h, w = arr.shape[:2]
    if h < 400 or w < 400:
        return im
    y0, x0 = max(0, h - 260), max(0, w - 220)
    sub_a = arr[y0:h, x0:w, 3] > 20
    sh, sw = sub_a.shape
    visited = np.zeros((sh, sw), dtype=bool)
    for y in range(sh):
        for x in range(sw):
            if not sub_a[y, x] or visited[y, x]:
                continue
            comp: list[tuple[int, int]] = []
            touches_inner_border = False
            q: deque[tuple[int, int]] = deque([(y, x)])
            visited[y, x] = True
            while q:
                cy, cx = q.popleft()
                comp.append((cy, cx))
                if cy == 0 or cx == 0:
                    touches_inner_border = True
                for ny, nx in ((cy - 1, cx), (cy + 1, cx), (cy, cx - 1), (cy, cx + 1)):
                    if 0 <= ny < sh and 0 <= nx < sw and not visited[ny, nx] and sub_a[ny, nx]:
                        visited[ny, nx] = True
                        q.append((ny, nx))
            # If completely detached from the main character and small (watermark/sparkle), erase it!
            if not touches_inner_border and len(comp) < 3500:
                for cy, cx in comp:
                    arr[y0 + cy, x0 + cx] = 0
    return Image.fromarray(arr, mode="RGBA")


def load_aligned_png(
    path: Path, ref_size: tuple[int, int], out_size: tuple[int, int], headroom: int = 0
) -> Image.Image:
    """Center-pad expression PNG onto `idle.png`'s exact (W, H) before resizing to `out_size`."""
    im = Image.open(path).convert("RGBA")
    rw, rh = ref_size
    if im.size != (rw, rh):
        canvas = Image.new("RGBA", (rw, rh), (0, 0, 0, 0))
        px = (rw - im.width) // 2
        py = rh - im.height  # bottom-align if height differs; 0 when equal
        canvas.paste(im, (px, py))
        im = canvas
    ow, oh = out_size
    if headroom > 0:
        sprite_h = oh - headroom
        sprite_w = int(round(im.width * sprite_h / im.height))
        resized = im.resize((sprite_w, sprite_h), Image.Resampling.LANCZOS)
        canvas = Image.new("RGBA", (ow, oh), (0, 0, 0, 0))
        canvas.paste(resized, ((ow - sprite_w) // 2, headroom))
        return clean_alpha(canvas)
    if im.size != (ow, oh):
        im = im.resize((ow, oh), Image.Resampling.LANCZOS)
    return clean_alpha(im)


def _shift_rgba(arr: np.ndarray, dx: int, dy: int) -> np.ndarray:
    if dx == 0 and dy == 0:
        return arr
    h, w = arr.shape[:2]
    out = np.zeros_like(arr)
    sx0 = max(0, -dx)
    sy0 = max(0, -dy)
    sx1 = min(w, w - dx)
    sy1 = min(h, h - dy)
    tx0 = max(0, dx)
    ty0 = max(0, dy)
    out[ty0 : ty0 + (sy1 - sy0), tx0 : tx0 + (sx1 - sx0)] = arr[sy0:sy1, sx0:sx1]
    return out


def align_expr_to_anchor(
    anchor_rgba: np.ndarray,
    expr_rgba: np.ndarray,
    box: tuple[float, float, float, float],
    max_shift: int = 8,
) -> tuple[np.ndarray, float, tuple[int, int]]:
    """Find best small integer (dx, dy) aligning `expr`'s face ring/outline onto `anchor`."""
    h, w = anchor_rgba.shape[:2]
    x0 = max(0, int(round(box[0] * w)))
    y0 = max(0, int(round(box[1] * h)))
    x1 = min(w, int(round(box[2] * w)))
    y1 = min(h, int(round(box[3] * h)))

    # Use upper forehead + outer cheek margin ring (so closed eyes / open smile don't bias shift)
    ax0 = max(0, x0 - 12)
    ay0 = max(0, y0 - 16)
    ax1 = min(w, x1 + 12)
    ay1 = min(h, y1 + 8)
    ring = np.ones((ay1 - ay0, ax1 - ax0), dtype=bool)
    iy0, iy1 = (y0 - ay0) + 3, max((y0 - ay0) + 4, (y1 - ay0) - 3)
    ix0, ix1 = (x0 - ax0) + 4, max((x0 - ax0) + 5, (x1 - ax0) - 4)
    ring[iy0:iy1, ix0:ix1] = False

    anc_patch = anchor_rgba[ay0:ay1, ax0:ax1].astype(np.float32)
    anc_a = anc_patch[:, :, 3] > 128

    best_err = float("inf")
    best_shift = (0, 0)
    # Coarse stride 2 then fine stride 1
    for step, rng in ((2, range(-max_shift, max_shift + 1, 2)), (1, None)):
        if rng is None:
            bx, by = best_shift
            dx_vals = range(max(-max_shift, bx - 2), min(max_shift, bx + 2) + 1)
            dy_vals = range(max(-max_shift, by - 2), min(max_shift, by + 2) + 1)
        else:
            dx_vals = rng
            dy_vals = rng
        for dy in dy_vals:
            for dx in dx_vals:
                sy0 = ay0 - dy
                sx0 = ax0 - dx
                sy1 = ay1 - dy
                sx1 = ax1 - dx
                if sy0 < 0 or sx0 < 0 or sy1 > h or sx1 > w:
                    continue
                exp_patch = expr_rgba[sy0:sy1, sx0:sx1].astype(np.float32)
                exp_a = exp_patch[:, :, 3] > 128
                valid = ring & (anc_a | exp_a)
                if int(valid.sum()) < 40:
                    continue
                diff_rgb = np.abs(exp_patch[:, :, :3] - anc_patch[:, :, :3]).mean(axis=2)
                diff_a = np.abs(exp_patch[:, :, 3] - anc_patch[:, :, 3]) * 0.5
                err = float((diff_rgb + diff_a)[valid].mean())
                if err < best_err:
                    best_err = err
                    best_shift = (dx, dy)

    aligned = _shift_rgba(expr_rgba, best_shift[0], best_shift[1])
    return aligned, best_err, best_shift


# ---------------------------------------------------------------------------
# Segment Synthesis Helpers (Shared by Veo & PNG-Synth Pets)
# ---------------------------------------------------------------------------

def build_seg_blink(anchor_pre: np.ndarray, blink_pre: np.ndarray, lm: PetLandmarks) -> list[Image.Image]:
    """10-frame (0.42s) pure eye-close & open animation."""
    h, w = anchor_pre.shape[:2]
    eye_mask = _make_ellipse_mask(w, h, lm.eye_box, blur_radius=5.0)
    weights = [0.0, 0.35, 0.82, 1.0, 1.0, 0.72, 0.35, 0.12, 0.03, 0.0]
    frames: list[Image.Image] = []
    for wt in weights:
        if wt <= 0.0:
            frames.append(_premul_to_img(anchor_pre))
        else:
            comp = _blend_masked_premul(anchor_pre, blink_pre, eye_mask, wt)
            frames.append(_premul_to_img(comp))
    return frames


def build_seg_smile(anchor_pre: np.ndarray, smile_pre: np.ndarray, lm: PetLandmarks) -> list[Image.Image]:
    """24-frame (1.00s) warm smile / happy curved eyes / wink with subtle 1.5px joyful lift."""
    h, w = anchor_pre.shape[:2]
    smile_mask = _make_rounded_mask(w, h, lm.smile_box, blur_radius=6.0)
    # 6f ease-in, 11f hold (subtle joyful lift), 7f ease-out back to exact anchor
    ease_in = [_smoothstep(i / 5.0) for i in range(6)]          # 0.0 -> 1.0
    hold = [1.0] * 11
    ease_out = [1.0 - _smoothstep((i + 1) / 7.0) for i in range(7)]  # <1.0 -> 0.0
    weights = ease_in + hold + ease_out  # 24 frames, [0]=0.0, [23]=0.0
    frames: list[Image.Image] = []
    for i, wt in enumerate(weights):
        if i == 0 or i == len(weights) - 1 or wt <= 0.0:
            frames.append(_premul_to_img(anchor_pre))
            continue
        comp = _blend_masked_premul(anchor_pre, smile_pre, smile_mask, wt)
        # Subtle 1.5px joyful lift during the warm smile hold
        lift_px = 0
        if 6 <= i <= 16:
            phase = (i - 6) / 10.0
            lift_px = -int(round(1.5 * math.sin(math.pi * phase)))
        im = _premul_to_img(comp)
        if lift_px != 0:
            c = Image.new("RGBA", (w, h), (0, 0, 0, 0))
            c.paste(im, (0, lift_px))
            im = clean_alpha(c)
        frames.append(im)
    return frames


def _rotate_premul_around(pre: np.ndarray, angle_deg: float, pivot: tuple[float, float]) -> np.ndarray:
    if abs(angle_deg) < 0.01:
        return pre
    # Rotate straight RGBA via PIL bicubic (or premul channels via Image.fromarray float?)
    # Using premultiplied RGB prevents dark/white fringe halos on transparent edges!
    im = Image.fromarray(_from_premul(pre), mode="RGBA")
    rot = im.rotate(
        angle_deg,
        resample=Image.Resampling.BICUBIC,
        center=pivot,
        fillcolor=(0, 0, 0, 0),
    )
    return _img_to_premul(rot)


def build_seg_head_tilt(
    anchor_pre: np.ndarray, blink_pre: np.ndarray, lm: PetLandmarks
) -> list[Image.Image]:
    """28-frame (1.17s) empathetic neck-pivoted head tilt + soft mid-tilt blink."""
    h, w = anchor_pre.shape[:2]
    pivot = (0.50 * w, lm.neck_y * h)
    head_mask = _make_head_tilt_mask(w, h, lm)
    eye_mask = _make_ellipse_mask(w, h, lm.eye_box, blur_radius=5.0)

    # Erase original head region above neck slightly so rotated silhouette leaves zero ghost ear/hair
    erase_mask = np.clip((head_mask - 0.12) / 0.88, 0.0, 1.0)
    torso_base = anchor_pre * (1.0 - erase_mask)

    # Soft blink weights on frames 12..16 during tilt hold
    blink_map = {12: 0.38, 13: 0.88, 14: 1.0, 15: 0.68, 16: 0.22}

    frames: list[Image.Image] = []
    n = 28
    for i in range(n):
        if i == 0 or i == n - 1:
            frames.append(_premul_to_img(anchor_pre))
            continue
        if i <= 7:
            u = _smoothstep(i / 7.0)
            angle = lm.tilt_deg * u
        elif i <= 18:
            # Tiny gentle micro-breathing settle during hold
            hold_u = (i - 7) / 11.0
            angle = lm.tilt_deg + 0.35 * math.sin(math.pi * hold_u)
        else:
            u = 1.0 - _smoothstep((i - 18) / float((n - 1) - 18))
            angle = lm.tilt_deg * u

        bw = blink_map.get(i, 0.0)
        head_src = _blend_masked_premul(anchor_pre, blink_pre, eye_mask, bw) if bw > 0 else anchor_pre
        rot_head = _rotate_premul_around(head_src, angle, pivot)

        # Clean over-composite: grounded torso stays locked; rotated head sits seamlessly on neck
        a_top = np.clip((rot_head[:, :, 3:4] * head_mask) / 255.0, 0.0, 1.0)
        comp = rot_head * head_mask + torso_base * (1.0 - a_top)
        frames.append(_premul_to_img(comp))
    return frames


def encode_animated_webp(
    frames: list[Image.Image],
    out_path: Path,
    fps: int = FPS,
    quality: int = 72,
    loop: int = 0,
) -> dict[str, float | int]:
    """Encode RGBA PIL frames to animated WebP (`loop=0` infinite, `loop=1` one-shot)."""
    w, h = frames[0].size
    raw = b"".join(im.convert("RGBA").tobytes() for im in frames)
    out_path.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        "ffmpeg",
        "-y",
        "-v",
        "error",
        "-f",
        "rawvideo",
        "-pix_fmt",
        "rgba",
        "-s",
        f"{w}x{h}",
        "-r",
        str(fps),
        "-i",
        "-",
        "-vcodec",
        "libwebp_anim",
        "-lossless",
        "0",
        "-compression_level",
        "4",
        "-q:v",
        str(quality),
        "-loop",
        str(loop),
        str(out_path),
    ]
    subprocess.run(cmd, input=raw, check=True)
    info = inspect_webp_anim(out_path)
    info["input_frames"] = len(frames)
    info["expected_loop"] = loop
    return info


# ---------------------------------------------------------------------------
# Motion Curves & Window Selection (Veo MP4s)
# ---------------------------------------------------------------------------

def compute_region_motion_curves(
    frames: list[np.ndarray],
    bbox: tuple[int, int, int, int],
    lm: PetLandmarks,
) -> tuple[np.ndarray, np.ndarray, np.ndarray]:
    """Return `(full_diff, mouth_diff, arm_diff)` per frame transition inside `bbox`."""
    bx0, by0, bx1, by1 = bbox
    bh = by1 - by0
    bw = bx1 - bx0
    h_full, w_full = frames[0].shape[:2]

    # Mouth/jaw region
    mx0 = int(round(lm.mouth_box[0] * bw))
    my0 = int(round(lm.mouth_box[1] * bh))
    mx1 = int(round(lm.mouth_box[2] * bw))
    my1 = int(round(lm.mouth_box[3] * bh))

    # Lower body / arm / hand action region (y: 0.35..0.95)
    ay0 = int(round(0.35 * bh))
    ay1 = int(round(0.95 * bh))

    # Watermark exclusion mask inside bbox coords
    wm_mask = np.zeros((bh, bw), dtype=bool)
    wm_y0 = max(0, (h_full - 48) - by0)
    wm_x0 = max(0, (w_full - 100) - bx0)
    if wm_y0 < bh and wm_x0 < bw:
        wm_mask[wm_y0:, wm_x0:] = True

    n = len(frames)
    full_diff = np.zeros(n - 1, dtype=np.float32)
    mouth_diff = np.zeros(n - 1, dtype=np.float32)
    arm_diff = np.zeros(n - 1, dtype=np.float32)

    prev = frames[0][by0:by1, bx0:bx1].astype(np.int16)
    prev_green = ((prev[:, :, 1] - np.maximum(prev[:, :, 0], prev[:, :, 2])) > 34) & (prev[:, :, 1] > 85)

    for i in range(n - 1):
        curr = frames[i + 1][by0:by1, bx0:bx1].astype(np.int16)
        curr_green = ((curr[:, :, 1] - np.maximum(curr[:, :, 0], curr[:, :, 2])) > 34) & (curr[:, :, 1] > 85)
        valid = (~(prev_green & curr_green)) & (~wm_mask)
        diff = np.abs(curr - prev).mean(axis=2)

        vc = int(valid.sum())
        if vc > 0:
            full_diff[i] = float(diff[valid].mean())

        mv = valid[my0:my1, mx0:mx1]
        if int(mv.sum()) > 0:
            mouth_diff[i] = float(diff[my0:my1, mx0:mx1][mv].mean())

        av = valid[ay0:ay1, :]
        if int(av.sum()) > 0:
            arm_diff[i] = float(diff[ay0:ay1, :][av].mean())

        prev = curr
        prev_green = curr_green

    return full_diff, mouth_diff, arm_diff


def compute_anchor_similarity_curve(
    frames: list[np.ndarray],
    bbox: tuple[int, int, int, int],
    idle_png: Image.Image,
) -> np.ndarray:
    """MAD error of every Veo frame vs `idle.png` inside the character mask (lower = closer)."""
    bx0, by0, bx1, by1 = bbox
    ref = np.asarray(idle_png.resize((48, 64), Image.Resampling.BILINEAR), dtype=np.float32)
    ref_a = ref[:, :, 3] > 128
    errs = np.zeros(len(frames), dtype=np.float32)
    for i, fr in enumerate(frames):
        crop = Image.fromarray(fr[by0:by1, bx0:bx1]).resize((48, 64), Image.Resampling.BILINEAR)
        arr = np.asarray(crop, dtype=np.float32)
        errs[i] = float(np.abs(arr - ref[:, :, :3])[ref_a].mean())
    return errs


def select_modular_windows(
    full_diff: np.ndarray,
    mouth_diff: np.ndarray,
    arm_diff: np.ndarray,
    idle_sim: np.ndarray,
    idle_len: int = 23,
    talk_len: int = 17,
    hand_len: int = 26,
) -> tuple[tuple[int, int], int, tuple[int, int], tuple[int, int]]:
    """Return `(idle_range, anchor_idx, talk_range, hand_range)`."""
    n = len(full_diff) + 1
    margin = 2

    # 1. Idle breath window (23f -> boomerang 44f): calmest body + mouth + close to calm idle.png
    best_idle = (margin, margin + idle_len)
    best_idle_cost = float("inf")
    for s in range(margin, n - margin - idle_len + 1):
        e = s + idle_len
        f_sl = full_diff[s : e - 1]
        m_sl = mouth_diff[s : e - 1]
        a_sl = arm_diff[s : e - 1]
        mean_full = float(f_sl.mean())
        mean_mouth = float(m_sl.mean())
        mean_arm = float(a_sl.mean())
        min_sim = float(idle_sim[s:e].min())
        turn_vel = 0.5 * float(f_sl[0] + f_sl[-1])
        frozen_pen = max(0.0, 0.08 - mean_full) * 4.0
        cost = (
            0.40 * mean_mouth
            + 0.30 * mean_arm
            + 0.25 * mean_full
            + 0.15 * turn_vel
            + 0.06 * min_sim
            + frozen_pen
        )
        if cost < best_idle_cost:
            best_idle_cost = cost
            best_idle = (s, e)

    # Anchor frame = the single frame inside idle_range closest to calm neutral idle.png
    anchor_idx = best_idle[0] + int(np.argmin(idle_sim[best_idle[0] : best_idle[1]]))

    # 2. Talk window (17f -> boomerang 32f): highest mouth motion, LOWEST arm/body motion!
    best_talk = (margin, margin + talk_len)
    best_talk_score = -1e9
    for s in range(margin, n - margin - talk_len + 1):
        e = s + talk_len
        m_sl = mouth_diff[s : e - 1]
        a_sl = arm_diff[s : e - 1]
        mean_mouth = float(m_sl.mean())
        med_mouth = float(np.median(m_sl))
        mean_arm = float(a_sl.mean())
        # Favor consistent talking mouth while staying calm in torso/arms
        score = 0.65 * mean_mouth + 0.35 * med_mouth - 0.15 * max(0.0, mean_arm - 1.2 * mean_mouth)
        if score > best_talk_score:
            best_talk_score = score
            best_talk = (s, e)

    # 3. Hand action window (26f + 5f cross-in + 5f cross-out = 36f):
    # Peak lower-body/arm gesture motion (y: 0.35..0.95), distinct from idle_range!
    candidates: list[tuple[float, int, int, float]] = []
    for s in range(margin, n - margin - hand_len + 1):
        e = s + hand_len
        a_sl = arm_diff[s : e - 1]
        mean_arm = float(a_sl.mean())
        p85_arm = float(np.percentile(a_sl, 85))
        # Also reward windows whose poses visibly depart from idle_sim slightly (actual gesture!)
        mean_depart = float(idle_sim[s:e].mean())
        score = 0.60 * mean_arm + 0.30 * p85_arm + 0.04 * min(mean_depart, 18.0)
        ov = max(0, min(e, best_idle[1]) - max(s, best_idle[0]))
        ov_frac = ov / float(hand_len)
        candidates.append((score, s, e, ov_frac))

    best_any = max(candidates, key=lambda x: x[0])
    distinct = [c for c in candidates if c[3] < 0.30]
    chosen = max(distinct, key=lambda x: x[0]) if distinct else best_any
    if chosen[0] < 0.65 * best_any[0]:
        chosen = best_any
    best_hand = (chosen[1], chosen[2])

    return best_idle, anchor_idx, best_talk, best_hand


# ---------------------------------------------------------------------------
# Per-Pet Pipeline
# ---------------------------------------------------------------------------

def _pick_expression_premul(
    pet_dir: Path,
    ref_size: tuple[int, int],
    out_size: tuple[int, int],
    anchor_rgba: np.ndarray,
    candidates: tuple[str, ...],
    align_box: tuple[float, float, float, float],
    max_shift: int,
    headroom: int = 0,
) -> tuple[np.ndarray, str, float, tuple[int, int]]:
    for name in candidates:
        p = pet_dir / name
        if not p.exists():
            continue
        im = load_aligned_png(p, ref_size, out_size, headroom=headroom)
        arr = np.asarray(im, dtype=np.uint8)
        if max_shift <= 0:
            aligned, err, shift = arr, 0.0, (0, 0)
        else:
            aligned, err, shift = align_expr_to_anchor(anchor_rgba, arr, align_box, max_shift=max_shift)
        # Prefer the pet's curated first candidate (`wink.png`/`warm.png`/`blink.png`) unless missing
        return _to_premul(aligned), name, round(err, 2), shift
    # Guaranteed fallback: anchor itself
    return _to_premul(anchor_rgba), "anchor_fallback", 0.0, (0, 0)


def process_veo_pet(pet_id: str, mp4_path: Path, target_h: int, quality: int) -> dict:
    t0 = time.time()
    pet_dir = PETS_DIR / pet_id
    lm = PET_LANDMARKS.get(pet_id, DEFAULT_HUMANOID)

    frames, src_w, src_h = decode_video_frames(mp4_path, max_frames=240)
    sample_indices = list(range(0, len(frames), 6))
    keyed_cache: dict[int, Image.Image] = {}
    for idx in sample_indices:
        keyed_cache[idx] = remove_corner_watermark(chroma_key_frame(frames[idx]))

    bbox = find_stable_bbox([keyed_cache[i] for i in sample_indices], exclude_wm=True)
    bw, bh = bbox[2] - bbox[0], bbox[3] - bbox[1]
    out_h = even_round(target_h)
    out_w = even_round(bw * out_h / bh)
    out_size = (out_w, out_h)

    idle_png = Image.open(pet_dir / "idle.png").convert("RGBA")
    ref_size = idle_png.size

    full_diff, mouth_diff, arm_diff = compute_region_motion_curves(frames, bbox, lm)
    idle_sim = compute_anchor_similarity_curve(frames, bbox, idle_png)
    idle_range, anchor_idx, talk_range, hand_range = select_modular_windows(
        full_diff, mouth_diff, arm_diff, idle_sim
    )

    # Pre-key & resize ONLY needed frames
    needed = sorted(
        {anchor_idx}
        | set(range(idle_range[0], idle_range[1]))
        | set(range(talk_range[0], talk_range[1]))
        | set(range(hand_range[0], hand_range[1]))
    )
    frame_pre: dict[int, np.ndarray] = {}
    for idx in needed:
        keyed = keyed_cache.get(idx)
        if keyed is None:
            keyed = remove_corner_watermark(chroma_key_frame(frames[idx]))
        cropped = keyed.crop(bbox).resize(out_size, Image.Resampling.LANCZOS)
        frame_pre[idx] = _img_to_premul(clean_alpha(cropped))

    anchor_pre = frame_pre[anchor_idx]
    anchor_rgba = _from_premul(anchor_pre)

    # Align blink & smile expression PNGs strictly onto anchor_frame's head
    blink_pre, blink_src, blink_err, blink_shift = _pick_expression_premul(
        pet_dir, ref_size, out_size, anchor_rgba, ("blink.png",), lm.eye_box, lm.max_expr_shift
    )
    smile_pre, smile_src, smile_err, smile_shift = _pick_expression_premul(
        pet_dir, ref_size, out_size, anchor_rgba, lm.smile_candidates, lm.smile_box, lm.max_expr_shift
    )

    # 1. seg_idle_breath (44f = 1.83s, loop=0)
    # Boomerang of calm 23f slice, gently cross-blended at both ends to exact anchor_frame!
    raw_idle = [frame_pre[i] for i in range(idle_range[0], idle_range[1])]
    # Rotate segment slightly so anchor_idx sits cleanly near frame 0 when possible, else blend 4f ends
    idle_boomer = raw_idle + raw_idle[-2:0:-1]  # 23 + 21 = 44f
    idle_frames: list[Image.Image] = []
    blend_n = 4
    total_i = len(idle_boomer)
    for k, fp in enumerate(idle_boomer):
        if k == 0 or k == total_i - 1:
            idle_frames.append(_premul_to_img(anchor_pre))
        elif k < blend_n:
            u = _smoothstep(k / float(blend_n))
            idle_frames.append(_premul_to_img(_blend_premul(anchor_pre, fp, u)))
        elif k >= total_i - blend_n:
            u = _smoothstep((total_i - 1 - k) / float(blend_n))
            idle_frames.append(_premul_to_img(_blend_premul(anchor_pre, fp, u)))
        else:
            idle_frames.append(_premul_to_img(fp))

    # 2. seg_blink (10f = 0.42s, loop=1)
    # Note: for `snow_fox`, `blink.png` closed lashes sit cleanly ~10px lower than `idle.png`'s
    # open eyes; shift straight up by 10px ONLY if snow_fox so closed lashes land dead-center!
    if pet_id == "snow_fox":
        blink_pre_shifted = _to_premul(_shift_rgba(_from_premul(blink_pre), 0, -11))
        blink_frames = build_seg_blink(anchor_pre, blink_pre_shifted, lm)
        tilt_frames = build_seg_head_tilt(anchor_pre, blink_pre_shifted, lm)
    else:
        blink_frames = build_seg_blink(anchor_pre, blink_pre, lm)
        tilt_frames = build_seg_head_tilt(anchor_pre, blink_pre, lm)

    # 3. seg_smile (24f = 1.00s, loop=1)
    smile_frames = build_seg_smile(anchor_pre, smile_pre, lm)

    # 5. seg_hand_action (36f = 1.50s, loop=1): 5f cross-in + 26f Veo action + 5f cross-out
    raw_hand = [frame_pre[i] for i in range(hand_range[0], hand_range[1])]
    hand_frames: list[Image.Image] = []
    in_w = [0.0, 0.18, 0.48, 0.78, 0.94]
    for wt in in_w:
        hand_frames.append(_premul_to_img(_blend_premul(anchor_pre, raw_hand[0], wt)))
    for fp in raw_hand:
        hand_frames.append(_premul_to_img(fp))
    out_w_seq = [0.94, 0.78, 0.48, 0.18, 0.0]
    for wt in out_w_seq:
        hand_frames.append(_premul_to_img(_blend_premul(anchor_pre, raw_hand[-1], wt)))

    # 6. seg_talk_loop (32f = 1.33s, loop=0):
    # Pure face/mouth/jaw mask composited onto calm seg_idle_breath (zero waving arms!)
    talk_mask = _make_rounded_mask(out_w, out_h, lm.talk_box, blur_radius=7.0)
    raw_talk = [frame_pre[i] for i in range(talk_range[0], talk_range[1])]  # 17f
    talk_boomer = raw_talk + raw_talk[-2:0:-1]  # 32f
    talk_frames: list[Image.Image] = []
    tb_len = len(talk_boomer)
    for k in range(tb_len):
        # Cycle smoothly on top of the calm breathing background
        base_fp = idle_boomer[k % len(idle_boomer)]
        if k == 0 or k == tb_len - 1:
            # Closed calm mouth anchor on frame 0 and final frame
            talk_frames.append(_premul_to_img(anchor_pre))
            continue
        # Soft 3f fade-in/out of the talk face overlay to guarantee closed mouth start/end
        if k < 3:
            wt = _smoothstep(k / 3.0)
        elif k >= tb_len - 3:
            wt = _smoothstep((tb_len - 1 - k) / 3.0)
        else:
            wt = 1.0
        comp = _blend_masked_premul(base_fp, talk_boomer[k], talk_mask, wt)
        talk_frames.append(_premul_to_img(comp))

    seg_dir = pet_dir / "segments"
    clips = {
        "seg_idle_breath": (idle_frames, 0),
        "seg_blink": (blink_frames, 1),
        "seg_smile": (smile_frames, 1),
        "seg_head_tilt": (tilt_frames, 1),
        "seg_hand_action": (hand_frames, 1),
        "seg_talk_loop": (talk_frames, 0),
    }
    infos: dict[str, dict] = {}
    for seg_name, (seq, loop) in clips.items():
        infos[seg_name] = encode_animated_webp(seq, seg_dir / f"{seg_name}.webp", fps=FPS, quality=quality, loop=loop)

    total_kb = round(sum(v["bytes"] for v in infos.values()) / 1024.0, 1)
    return {
        "pet_id": pet_id,
        "mode": "veo_mp4",
        "source": mp4_path.name,
        "bbox": list(bbox),
        "canvas": f"{out_w}x{out_h}",
        "anchor_idx": int(anchor_idx),
        "idle_range": list(idle_range),
        "talk_range": list(talk_range),
        "hand_range": list(hand_range),
        "blink_src": f"{blink_src} err={blink_err} shift={blink_shift}",
        "smile_src": f"{smile_src} err={smile_err} shift={smile_shift}",
        "total_kb": total_kb,
        "segments": infos,
        "elapsed_s": round(time.time() - t0, 1),
    }


def _squash_stretch_feet(im: Image.Image, scale_y: float, dy: int = 0) -> Image.Image:
    """Subtle vertical ear-perk/squash anchored at the bottom edge."""
    w, h = im.size
    if abs(scale_y - 1.0) < 0.002 and dy == 0:
        return im
    new_h = max(2, int(round(h * scale_y)))
    new_w = max(2, int(round(w * (1.0 - (scale_y - 1.0) * 0.25))))
    scaled = im.resize((new_w, new_h), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    px = (w - new_w) // 2
    py = h - new_h + dy
    canvas.paste(scaled, (px, py))
    return clean_alpha(canvas)


def process_png_synth_pet(pet_id: str, target_h: int, quality: int) -> dict:
    """Synthesize all 6 crisp 24fps modular segments from unclipped high-res PNGs."""
    t0 = time.time()
    pet_dir = PETS_DIR / pet_id
    lm = PET_LANDMARKS[pet_id]

    idle_png = Image.open(pet_dir / "idle.png").convert("RGBA")
    ref_size = idle_png.size
    out_h = even_round(target_h)
    out_w = even_round(idle_png.width * out_h / idle_png.height)
    out_size = (out_w, out_h)
    headroom = 6

    anchor_im = load_aligned_png(pet_dir / "idle.png", ref_size, out_size, headroom=headroom)
    anchor_pre = _img_to_premul(anchor_im)
    blink_pre = _img_to_premul(load_aligned_png(pet_dir / "blink.png", ref_size, out_size, headroom=headroom))
    wink_pre = _img_to_premul(load_aligned_png(pet_dir / "wink.png", ref_size, out_size, headroom=headroom))
    wave_path = pet_dir / "wave.png"
    wave_pre = _img_to_premul(
        load_aligned_png(wave_path if wave_path.exists() else (pet_dir / "wink.png"), ref_size, out_size, headroom=headroom)
    )
    talk_small_pre = _img_to_premul(load_aligned_png(pet_dir / "talk_small.png", ref_size, out_size, headroom=headroom))
    talk_mid_pre = _img_to_premul(load_aligned_png(pet_dir / "talk_mid.png", ref_size, out_size, headroom=headroom))
    talk_open_pre = _img_to_premul(load_aligned_png(pet_dir / "talk.png", ref_size, out_size, headroom=headroom))

    # 1. seg_idle_breath (44f = 1.83s, loop=0): gentle 2px breath + 0.6° head micro-sway
    head_mask = _make_head_tilt_mask(out_w, out_h, lm)
    pivot = (0.50 * out_w, lm.neck_y * out_h)
    idle_n = 44
    idle_pres: list[np.ndarray] = []
    idle_frames: list[Image.Image] = []
    for i in range(idle_n):
        if i == 0 or i == idle_n - 1:
            idle_pres.append(anchor_pre)
            idle_frames.append(_premul_to_img(anchor_pre))
            continue
        ph = i / float(idle_n - 1)
        dy = -int(round(2.0 * (0.5 - 0.5 * math.cos(2.0 * math.pi * ph))))
        sway = 0.6 * math.sin(2.0 * math.pi * ph)
        rot = _rotate_premul_around(anchor_pre, sway, pivot)
        comp = _blend_masked_premul(anchor_pre, rot, head_mask, 1.0)
        im = _premul_to_img(comp)
        if dy != 0:
            c = Image.new("RGBA", out_size, (0, 0, 0, 0))
            c.paste(im, (0, dy))
            im = clean_alpha(c)
        idle_pres.append(_img_to_premul(im))
        idle_frames.append(im)

    # 2. seg_blink (10f = 0.42s, loop=1)
    blink_frames = build_seg_blink(anchor_pre, blink_pre, lm)

    # 3. seg_smile (24f = 1.00s, loop=1)
    smile_frames = build_seg_smile(anchor_pre, wink_pre, lm)

    # 4. seg_head_tilt (28f = 1.17s, loop=1)
    tilt_frames = build_seg_head_tilt(anchor_pre, blink_pre, lm)

    # 5. seg_hand_action (36f = 1.50s, loop=1): ear-perk / cute 3.5px hop + wave/wink gesture
    hand_frames: list[Image.Image] = []
    hand_n = 36
    for i in range(hand_n):
        if i == 0 or i == hand_n - 1:
            hand_frames.append(_premul_to_img(anchor_pre))
            continue
        # Smooth expression wave/wink blend: in 0..6, hold 6..28, out 28..35
        if i < 6:
            wt = _smoothstep(i / 6.0)
        elif i <= 28:
            wt = 1.0
        else:
            wt = 1.0 - _smoothstep((i - 28) / 7.0)

        # Two cute playful hops peaking around frame 10 and frame 22
        hop1 = math.sin(math.pi * max(0.0, min(1.0, (i - 3) / 14.0)))
        hop2 = math.sin(math.pi * max(0.0, min(1.0, (i - 18) / 13.0)))
        hop = max(hop1, hop2)
        dy = -int(round(3.5 * hop))
        scale_y = 1.0 + 0.025 * hop - (0.014 if i in (2, 17) else 0.0)
        sway = 1.8 * math.sin(2.0 * math.pi * (i / float(hand_n - 1)))

        expr = _blend_premul(anchor_pre, wave_pre, wt)
        if abs(sway) > 0.15:
            rot = _rotate_premul_around(expr, sway, pivot)
            expr = _blend_masked_premul(expr, rot, head_mask, 0.85)
        im = _squash_stretch_feet(_premul_to_img(expr), scale_y=scale_y, dy=dy)
        hand_frames.append(im)

    # 6. seg_talk_loop (32f = 1.33s, loop=0): pure mouth/jaw syllable cycle over calm breath
    talk_mask = _make_rounded_mask(out_w, out_h, lm.talk_box, blur_radius=6.0)
    mouth_keys = [
        (0, 0.00),
        (4, 0.62),
        (8, 1.00),
        (12, 0.28),
        (16, 0.85),
        (20, 0.36),
        (24, 0.96),
        (28, 0.25),
        (31, 0.00),
    ]

    def sample_open(f: int) -> float:
        for idx in range(len(mouth_keys) - 1):
            f0, v0 = mouth_keys[idx]
            f1, v1 = mouth_keys[idx + 1]
            if f0 <= f <= f1:
                return v0 + (v1 - v0) * _smoothstep((f - f0) / float(max(1, f1 - f0)))
        return 0.0

    talk_frames: list[Image.Image] = []
    for i in range(32):
        base_fp = idle_pres[i % len(idle_pres)]
        if i == 0 or i == 31:
            talk_frames.append(_premul_to_img(anchor_pre))
            continue
        op = sample_open(i)
        if op <= 0.35:
            mouth = _blend_premul(anchor_pre, talk_small_pre, op / 0.35)
        elif op <= 0.68:
            mouth = _blend_premul(talk_small_pre, talk_mid_pre, (op - 0.35) / 0.33)
        else:
            mouth = _blend_premul(talk_mid_pre, talk_open_pre, (op - 0.68) / 0.32)
        comp = _blend_masked_premul(base_fp, mouth, talk_mask, 1.0)
        talk_frames.append(_premul_to_img(comp))

    seg_dir = pet_dir / "segments"
    clips = {
        "seg_idle_breath": (idle_frames, 0),
        "seg_blink": (blink_frames, 1),
        "seg_smile": (smile_frames, 1),
        "seg_head_tilt": (tilt_frames, 1),
        "seg_hand_action": (hand_frames, 1),
        "seg_talk_loop": (talk_frames, 0),
    }
    infos: dict[str, dict] = {}
    for seg_name, (seq, loop) in clips.items():
        infos[seg_name] = encode_animated_webp(seq, seg_dir / f"{seg_name}.webp", fps=FPS, quality=quality, loop=loop)

    total_kb = round(sum(v["bytes"] for v in infos.values()) / 1024.0, 1)
    return {
        "pet_id": pet_id,
        "mode": "png_synth",
        "source": "unclipped_2k_pngs",
        "bbox": [0, 0, ref_size[0], ref_size[1]],
        "canvas": f"{out_w}x{out_h}",
        "anchor_idx": 0,
        "blink_src": "blink.png",
        "smile_src": "wink.png",
        "total_kb": total_kb,
        "segments": infos,
        "elapsed_s": round(time.time() - t0, 1),
    }


def _worker(args: tuple[str, str, int, int]) -> dict:
    pet_id, downloads_str, target_h, quality = args
    if pet_id in PNG_SYNTH_PETS:
        return process_png_synth_pet(pet_id, target_h=target_h, quality=quality)
    mp4_path = Path(downloads_str) / VEO_MP4_MAP[pet_id]
    if not mp4_path.exists():
        raise FileNotFoundError(f"Missing MP4 for {pet_id}: {mp4_path}")
    return process_veo_pet(pet_id, mp4_path, target_h=target_h, quality=quality)


def build_all(
    pet_ids: list[str],
    downloads_dir: Path,
    target_h: int,
    quality: int,
    workers: int,
) -> tuple[list[dict], int]:
    tasks = [(pid, str(downloads_dir), target_h, quality) for pid in pet_ids]
    results: list[dict] = []
    if workers <= 1 or len(tasks) == 1:
        for t in tasks:
            r = _worker(t)
            results.append(r)
            print(
                f"  done {r['pet_id']:17s} [{r['mode']:9s}] {r['canvas']:8s} total={r['total_kb']:6.1f}KB [{r['elapsed_s']}s]",
                flush=True,
            )
    else:
        with ProcessPoolExecutor(max_workers=workers) as ex:
            futs = {ex.submit(_worker, t): t[0] for t in tasks}
            for fut in as_completed(futs):
                r = fut.result()
                results.append(r)
                print(
                    f"  done {r['pet_id']:17s} [{r['mode']:9s}] {r['canvas']:8s} total={r['total_kb']:6.1f}KB [{r['elapsed_s']}s]",
                    flush=True,
                )
    order = {pid: i for i, pid in enumerate(ALL_PETS)}
    results.sort(key=lambda r: order.get(r["pet_id"], 999))
    total_bytes = sum(v["bytes"] for r in results for v in r["segments"].values())
    return results, total_bytes


def main() -> int:
    p = argparse.ArgumentParser(description="Build modular 6-clip 24fps RGBA WebP segments for ReDawn pets.")
    p.add_argument("--downloads-dir", type=Path, default=DEFAULT_DOWNLOADS_DIR)
    p.add_argument("--height", type=int, default=TARGET_H)
    p.add_argument("--quality", type=int, default=68)
    p.add_argument("--workers", type=int, default=6)
    p.add_argument("--only", default="", help="Comma-separated pet IDs")
    p.add_argument("--report", type=Path, default=None)
    args = p.parse_args()

    pet_ids = [x.strip() for x in args.only.split(",") if x.strip()] if args.only else ALL_PETS
    print(
        f"Building modular 6-clip segments for {len(pet_ids)} pets @ {FPS}fps, "
        f"target_h={args.height}, q={args.quality}, workers={args.workers}",
        flush=True,
    )
    t0 = time.time()
    results, total_bytes = build_all(pet_ids, args.downloads_dir, args.height, args.quality, args.workers)
    total_mb = total_bytes / (1024.0 * 1024.0)
    file_count = len(results) * len(SEGMENT_SPECS)
    status = "OK (< 20 MB)" if total_bytes < MAX_TOTAL_BYTES else "OVER 20 MB"
    print(
        f"\nDone in {time.time() - t0:.1f}s | {file_count} files | Total: {total_mb:.2f} MB [{status}]",
        flush=True,
    )

    header = f"{'pet_id':17s} {'mode':9s} {'canvas':8s} {'idle':>7s} {'blink':>6s} {'smile':>6s} {'tilt':>6s} {'hand':>6s} {'talk':>6s} {'SUM':>7s}"
    print("\n" + header)
    for r in results:
        s = r["segments"]
        print(
            f"{r['pet_id']:17s} {r['mode']:9s} {r['canvas']:8s} "
            f"{s['seg_idle_breath']['kb']:7.1f} {s['seg_blink']['kb']:6.1f} {s['seg_smile']['kb']:6.1f} "
            f"{s['seg_head_tilt']['kb']:6.1f} {s['seg_hand_action']['kb']:6.1f} {s['seg_talk_loop']['kb']:6.1f} "
            f"{r['total_kb']:7.1f}"
        )

    if args.report:
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(
            json.dumps(
                {
                    "height": args.height,
                    "quality": args.quality,
                    "fps": FPS,
                    "file_count": file_count,
                    "total_bytes": total_bytes,
                    "total_mb": round(total_mb, 3),
                    "pets": results,
                },
                indent=2,
            ),
            encoding="utf-8",
        )
        print(f"Wrote report to {args.report}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
