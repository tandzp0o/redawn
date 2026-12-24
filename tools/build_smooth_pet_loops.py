"""Build smooth 1.0x true 24fps seamless ping-pong RGBA Animated WebP loops
(`idle_loop.webp` and `talk_loop.webp`) for all 15 built-in ReDawn pets.

Reuses `chroma_key_frame`, `decode_video_frames`, and `find_stable_bbox` from
`extract_flow_video_assets.py` for the 14 Google Flow (Veo) green-screen MP4s,
and synthesizes smooth 24fps RGBA loops for `cream_bunny` from its existing PNGs
(since its MP4 had cropped ears).

Existing `.png` files in `assets/pets/<pet_id>/` are left completely untouched.
"""
from __future__ import annotations

import argparse
from concurrent.futures import ProcessPoolExecutor, as_completed
import json
import math
from pathlib import Path
import struct
import subprocess
import sys
import time

import numpy as np
from PIL import Image

TOOLS_DIR = Path(__file__).resolve().parent
REPO_ROOT = TOOLS_DIR.parent
if str(TOOLS_DIR) not in sys.path:
    sys.path.insert(0, str(TOOLS_DIR))

from extract_flow_video_assets import (  # noqa: E402
    chroma_key_frame,
    decode_video_frames,
    find_stable_bbox,
)

DEFAULT_DOWNLOADS_DIR = Path(
    r"C:\Users\Ton\.gemini\antigravity\brain\ab891286-a5a6-4db5-b03e-b261f34f6087\browser_sandbox\downloads"
)
PETS_DIR = REPO_ROOT / "assets" / "pets"
FPS = 24
IDLE_SEG_LEN = 28  # ping-pong -> 54 frames (2.25s)
TALK_SEG_LEN = 26  # ping-pong -> 50 frames (2.08s)
MAX_TOTAL_BYTES = 16 * 1024 * 1024

VEO_MP4_MAP: dict[str, str] = {
    "gentle_female": "Anime_girl_waving_hand_5313898c.mp4",
    "cheerful_female": "Anime_girl_speaking_and_posing_3fbef9c0.mp4",
    "attentive_butler": "Anime_butler_speaking_and_bowing_c1562e06.mp4",
    "cold_ceo": "Anime_man_speaking_and_smiling_25d75c12.mp4",
    "mochi_cat": "Animated_anime_cat_waving_paw_e399a9d4.mp4",
    "shiba_pup": "Shiba_Inu_puppy_waving_greeting_8cfbdfe7.mp4",
    "snow_fox": "Anime_snow_fox_speaking_loop_a0e432a3.mp4",
    "cozy_senior": "Young_man_adjusting_glasses_732c3c2e.mp4",
    "red_panda": "Red_panda_waving_and_speaking_a0e36822.mp4",
    "cloud_dragon": "Animated_dragon_speaking_and_bli__6fdb228e.mp4",
    "cozy_penguin": "Animated_penguin_speaking_and_wa__61f5a3f1.mp4",
    "tea_maid": "Anime_maid_speaking_and_gesturing_5c737154.mp4",
    "book_girl": "Woman_touching_glasses_animation__c039df25.mp4",
    "sunny_junior": "Animated_anime_man_waving_hand_465d35dc.mp4",
}

ALL_PETS = list(VEO_MP4_MAP.keys()) + ["cream_bunny"]


def even_round(val: float) -> int:
    return max(2, int(round(val / 2.0)) * 2)


def inspect_webp_anim(path: Path) -> dict[str, float | int]:
    """Parse WEBP RIFF chunks (ANIM/ANMF) to verify loop count, frames & duration."""
    data = path.read_bytes()
    if data[:4] != b"RIFF" or data[8:12] != b"WEBP":
        raise ValueError(f"Invalid WEBP file: {path}")
    pos = 12
    loop_count = -1
    durations_ms: list[int] = []
    canvas_w = 0
    canvas_h = 0
    while pos + 8 <= len(data):
        tag = data[pos : pos + 4]
        size = struct.unpack("<I", data[pos + 4 : pos + 8])[0]
        payload = data[pos + 8 : pos + 8 + size]
        if tag == b"VP8X" and size >= 10:
            canvas_w = int.from_bytes(payload[4:7], "little") + 1
            canvas_h = int.from_bytes(payload[7:10], "little") + 1
        elif tag == b"ANIM" and size >= 6:
            _, loop_count = struct.unpack("<IH", payload[:6])
        elif tag == b"ANMF" and size >= 16:
            durations_ms.append(int.from_bytes(payload[12:15], "little"))
        pos += 8 + size + (size & 1)
    total_ms = sum(durations_ms)
    return {
        "bytes": len(data),
        "kb": round(len(data) / 1024.0, 1),
        "w": canvas_w,
        "h": canvas_h,
        "loop": loop_count,
        "anmf_frames": len(durations_ms),
        "duration_ms": total_ms,
        "duration_s": round(total_ms / 1000.0, 2),
    }


def clean_alpha(im: Image.Image) -> Image.Image:
    """Snap near-transparent/near-opaque alpha noise while preserving smooth AA edges."""
    arr = np.array(im.convert("RGBA"))
    a = arr[:, :, 3]
    arr[:, :, 3] = np.where(a < 20, 0, np.where(a > 235, 255, a))
    # Zero RGB on fully transparent pixels so VP8 blocks around edges compress cleanly
    arr[arr[:, :, 3] == 0, :3] = 0
    return Image.fromarray(arr, mode="RGBA")


def encode_animated_webp(
    frames: list[Image.Image],
    out_path: Path,
    fps: int = FPS,
    quality: int = 78,
) -> dict[str, float | int]:
    """Encode a list of same-sized RGBA PIL images to looping animated WebP."""
    if not frames:
        raise ValueError(f"No frames to encode for {out_path}")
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
        "0",
        str(out_path),
    ]
    subprocess.run(cmd, input=raw, check=True)
    info = inspect_webp_anim(out_path)
    info["input_frames"] = len(frames)
    info["nominal_s"] = round(len(frames) / float(fps), 2)
    return info


def compute_motion_curves(
    frames: list[np.ndarray],
    bbox: tuple[int, int, int, int],
) -> tuple[np.ndarray, np.ndarray]:
    """Compute per-transition motion inside bbox (full character vs face/mouth region)."""
    bx0, by0, bx1, by1 = bbox
    bh = by1 - by0
    bw = bx1 - bx0
    h_full, w_full = frames[0].shape[:2]

    # Face / mouth region (upper-center of character bbox)
    fy0 = int(round(0.22 * bh))
    fy1 = int(round(0.58 * bh))
    fx0 = int(round(0.28 * bw))
    fx1 = int(round(0.72 * bw))

    # Build watermark exclusion mask inside bbox coords
    wm_mask = np.zeros((bh, bw), dtype=bool)
    wm_y0 = max(0, (h_full - 48) - by0)
    wm_x0 = max(0, (w_full - 100) - bx0)
    if wm_y0 < bh and wm_x0 < bw:
        wm_mask[wm_y0:, wm_x0:] = True

    n = len(frames)
    full_diff = np.zeros(n - 1, dtype=np.float32)
    face_diff = np.zeros(n - 1, dtype=np.float32)

    prev = frames[0][by0:by1, bx0:bx1].astype(np.int16)
    prev_green = ((prev[:, :, 1] - np.maximum(prev[:, :, 0], prev[:, :, 2])) > 34) & (prev[:, :, 1] > 85)

    for i in range(n - 1):
        curr = frames[i + 1][by0:by1, bx0:bx1].astype(np.int16)
        curr_green = ((curr[:, :, 1] - np.maximum(curr[:, :, 0], curr[:, :, 2])) > 34) & (curr[:, :, 1] > 85)

        valid = (~(prev_green & curr_green)) & (~wm_mask)
        diff = np.abs(curr - prev).mean(axis=2)

        valid_count = int(valid.sum())
        if valid_count > 0:
            full_diff[i] = float(diff[valid].mean())

        f_valid = valid[fy0:fy1, fx0:fx1]
        f_diff = diff[fy0:fy1, fx0:fx1]
        f_count = int(f_valid.sum())
        if f_count > 0:
            face_diff[i] = float(f_diff[f_valid].mean())

        prev = curr
        prev_green = curr_green

    return full_diff, face_diff


def select_segments(
    full_diff: np.ndarray,
    face_diff: np.ndarray,
    idle_len: int = IDLE_SEG_LEN,
    talk_len: int = TALK_SEG_LEN,
) -> tuple[tuple[int, int], tuple[int, int]]:
    """Select calm idle segment and active speaking talk segment."""
    n = len(full_diff) + 1
    margin = 2
    max_start_idle = n - margin - idle_len
    max_start_talk = n - margin - talk_len

    # Idle: calmest face + body motion, gentle penalty if totally frozen or jerky endpoints
    best_idle = (margin, margin + idle_len)
    best_idle_cost = float("inf")
    for s in range(margin, max_start_idle + 1):
        e = s + idle_len
        f_slice = face_diff[s : e - 1]
        b_slice = full_diff[s : e - 1]
        mean_face = float(f_slice.mean())
        mean_full = float(b_slice.mean())
        p95_face = float(np.percentile(f_slice, 95))
        turn_vel = float(full_diff[s] + full_diff[e - 2]) * 0.5
        # Gently avoid completely dead static holds (< 0.15)
        frozen_pen = max(0.0, 0.15 - mean_full) * 3.0
        cost = 0.55 * mean_face + 0.30 * mean_full + 0.15 * p95_face + 0.25 * turn_vel + frozen_pen
        if cost < best_idle_cost:
            best_idle_cost = cost
            best_idle = (s, e)

    # Talk: highest active face/mouth motion while penalizing huge silent full-body spikes
    # and preferring low turnaround velocity + distinctness from idle when competitive.
    candidates: list[tuple[float, int, int, float]] = []
    for s in range(margin, max_start_talk + 1):
        e = s + talk_len
        f_slice = face_diff[s : e - 1]
        b_slice = full_diff[s : e - 1]
        mean_face = float(f_slice.mean())
        mean_full = float(b_slice.mean())
        p90_full = float(np.percentile(b_slice, 90))
        turn_vel = float(full_diff[s] + full_diff[e - 2]) * 0.5
        excess_body = max(0.0, mean_full - 1.8 * mean_face)
        spike_pen = max(0.0, p90_full - 3.0 * max(mean_face, 0.5))
        # Reward consistent speaking activity across the segment (median + mean)
        med_face = float(np.median(f_slice))
        score = 0.65 * mean_face + 0.35 * med_face - 0.18 * excess_body - 0.08 * spike_pen - 0.10 * turn_vel

        ov = max(0, min(e, best_idle[1]) - max(s, best_idle[0]))
        ov_frac = ov / float(talk_len)
        candidates.append((score, s, e, ov_frac))

    best_any = max(candidates, key=lambda x: x[0])
    distinct = [c for c in candidates if c[3] < 0.45]
    if distinct:
        best_dist = max(distinct, key=lambda x: x[0])
        if best_dist[0] >= 0.72 * best_any[0]:
            chosen = best_dist
        else:
            chosen = best_any
    else:
        chosen = best_any

    return best_idle, (chosen[1], chosen[2])


def make_boomerang(frames: list[Image.Image]) -> list[Image.Image]:
    """Seamless ping-pong boomerang loop: seg + seg[-2:0:-1]."""
    if len(frames) < 3:
        return list(frames)
    return frames + frames[-2:0:-1]


def process_veo_pet(
    pet_id: str,
    mp4_path: Path,
    target_h: int,
    quality: int,
    idle_seg_len: int = IDLE_SEG_LEN,
    talk_seg_len: int = TALK_SEG_LEN,
) -> dict:
    t0 = time.time()
    frames, src_w, src_h = decode_video_frames(mp4_path, max_frames=240)

    # Sample keyframes across full video to lock ONE shared bbox (zero position jump)
    sample_indices = list(range(0, len(frames), 6))
    keyed_cache: dict[int, Image.Image] = {}
    for idx in sample_indices:
        keyed_cache[idx] = chroma_key_frame(frames[idx])

    bbox = find_stable_bbox([keyed_cache[i] for i in sample_indices], exclude_wm=True)
    bw, bh = bbox[2] - bbox[0], bbox[3] - bbox[1]
    out_h = even_round(target_h)
    out_w = even_round(bw * out_h / bh)

    full_diff, face_diff = compute_motion_curves(frames, bbox)
    idle_range, talk_range = select_segments(
        full_diff, face_diff, idle_len=idle_seg_len, talk_len=talk_seg_len
    )

    needed = sorted(
        set(range(idle_range[0], idle_range[1])) | set(range(talk_range[0], talk_range[1]))
    )
    resized_cache: dict[int, Image.Image] = {}
    for idx in needed:
        keyed = keyed_cache.get(idx)
        if keyed is None:
            keyed = chroma_key_frame(frames[idx])
        cropped = keyed.crop(bbox)
        resized = cropped.resize((out_w, out_h), Image.Resampling.LANCZOS)
        resized_cache[idx] = clean_alpha(resized)

    idle_seg = [resized_cache[i] for i in range(idle_range[0], idle_range[1])]
    talk_seg = [resized_cache[i] for i in range(talk_range[0], talk_range[1])]

    pet_dir = PETS_DIR / pet_id
    idle_info = encode_animated_webp(make_boomerang(idle_seg), pet_dir / "idle_loop.webp", fps=FPS, quality=quality)
    talk_info = encode_animated_webp(make_boomerang(talk_seg), pet_dir / "talk_loop.webp", fps=FPS, quality=quality)

    return {
        "pet_id": pet_id,
        "source": mp4_path.name,
        "src_frames": len(frames),
        "src_size": f"{src_w}x{src_h}",
        "bbox": list(bbox),
        "canvas": f"{out_w}x{out_h}",
        "idle_range": list(idle_range),
        "idle_face_motion": round(float(face_diff[idle_range[0] : idle_range[1] - 1].mean()), 3),
        "idle_full_motion": round(float(full_diff[idle_range[0] : idle_range[1] - 1].mean()), 3),
        "talk_range": list(talk_range),
        "talk_face_motion": round(float(face_diff[talk_range[0] : talk_range[1] - 1].mean()), 3),
        "talk_full_motion": round(float(full_diff[talk_range[0] : talk_range[1] - 1].mean()), 3),
        "idle_loop": idle_info,
        "talk_loop": talk_info,
        "elapsed_s": round(time.time() - t0, 1),
    }


def _to_premul(arr: np.ndarray) -> np.ndarray:
    """Convert uint8 RGBA array to float32 premultiplied RGBA [0..255]."""
    f = arr.astype(np.float32)
    alpha = f[:, :, 3:4] / 255.0
    out = np.empty_like(f)
    out[:, :, :3] = f[:, :, :3] * alpha
    out[:, :, 3:4] = f[:, :, 3:4]
    return out


def _from_premul(pre: np.ndarray) -> np.ndarray:
    """Convert float32 premultiplied RGBA back to uint8 straight RGBA."""
    a = np.clip(pre[:, :, 3:4], 0.0, 255.0)
    rgb = np.zeros_like(pre[:, :, :3])
    nz = a[:, :, 0] > 0.5
    rgb[nz] = np.clip(pre[:, :, :3][nz] * (255.0 / a[nz]), 0.0, 255.0)
    return np.concatenate([rgb, a], axis=2).astype(np.uint8)


def _blend_premul(a: np.ndarray, b: np.ndarray, t: float) -> np.ndarray:
    if t <= 0.0:
        return a
    if t >= 1.0:
        return b
    return a * (1.0 - t) + b * t


def _blend_region_premul(base: np.ndarray, overlay: np.ndarray, mask: np.ndarray, t: float) -> np.ndarray:
    if t <= 0.0:
        return base
    w = mask * t
    return base * (1.0 - w) + overlay * w


def _smoothstep(t: float) -> float:
    t = max(0.0, min(1.0, t))
    return t * t * (3.0 - 2.0 * t)


def _pulse(frame: int, start: int, fade_in: int, hold: int, fade_out: int) -> float:
    if frame < start:
        return 0.0
    t = frame - start
    if t < fade_in:
        return _smoothstep(t / float(max(1, fade_in)))
    t -= fade_in
    if t < hold:
        return 1.0
    t -= hold
    if t < fade_out:
        return 1.0 - _smoothstep(t / float(max(1, fade_out)))
    return 0.0


def _shift_y_int(pre_rgba: np.ndarray, dy: int) -> Image.Image:
    """Exact integer-pixel vertical shift preserving sharp edges & enabling WebP delta dedup."""
    rgba = _from_premul(pre_rgba)
    im = Image.fromarray(rgba, mode="RGBA")
    if dy == 0:
        return clean_alpha(im)
    canvas = Image.new("RGBA", im.size, (0, 0, 0, 0))
    canvas.paste(im, (0, dy))
    return clean_alpha(canvas)


def _load_bunny_canvas(path: Path, out_w: int, out_h: int, headroom: int = 4) -> np.ndarray:
    im = Image.open(path).convert("RGBA")
    sprite_h = out_h - headroom
    sprite_w = int(round(im.width * sprite_h / im.height))
    resized = im.resize((sprite_w, sprite_h), Image.Resampling.LANCZOS)
    canvas = Image.new("RGBA", (out_w, out_h), (0, 0, 0, 0))
    px = (out_w - sprite_w) // 2
    canvas.paste(resized, (px, headroom))
    return _to_premul(np.array(canvas, dtype=np.uint8))


def process_cream_bunny(target_h: int, quality: int) -> dict:
    """Synthesize smooth 24fps RGBA loops for `cream_bunny` from existing PNGs."""
    t0 = time.time()
    pet_dir = PETS_DIR / "cream_bunny"
    sample = Image.open(pet_dir / "idle.png")
    out_h = even_round(target_h)
    out_w = even_round(sample.width * out_h / sample.height)

    idle = _load_bunny_canvas(pet_dir / "idle.png", out_w, out_h, headroom=4)
    blink = _load_bunny_canvas(pet_dir / "blink.png", out_w, out_h, headroom=4)
    talk_small = _load_bunny_canvas(pet_dir / "talk_small.png", out_w, out_h, headroom=4)
    talk_mid = _load_bunny_canvas(pet_dir / "talk_mid.png", out_w, out_h, headroom=4)
    talk_open = _load_bunny_canvas(pet_dir / "talk.png", out_w, out_h, headroom=4)
    wink = _load_bunny_canvas(pet_dir / "wink.png", out_w, out_h, headroom=4)

    # Upper-face mask (soft feathered cutoff around mid-face) so blink layers cleanly while talking
    ys = np.linspace(0.0, 1.0, out_h, dtype=np.float32)
    eye_1d = np.clip((0.57 - ys) / 0.08, 0.0, 1.0)
    eye_mask = np.broadcast_to(eye_1d[:, None, None], (out_h, out_w, 1))

    # IDLE LOOP: 96 frames = 4.00s @ 24fps
    # Subtle 2px upward breathing sine wave (2 gentle breaths) + calm blink + playful wink
    idle_n = 96
    idle_frames: list[Image.Image] = []
    for i in range(idle_n):
        phase = i / float(idle_n)
        dy = -int(round(2.0 * (0.5 - 0.5 * math.cos(2.0 * math.pi * phase * 2.0))))
        w_blink = _pulse(i, start=20, fade_in=3, hold=3, fade_out=4)
        w_wink = _pulse(i, start=64, fade_in=4, hold=5, fade_out=5)
        comp = idle
        if w_blink > 0.0:
            comp = _blend_premul(comp, blink, w_blink)
        if w_wink > 0.0:
            comp = _blend_premul(comp, wink, w_wink)
        idle_frames.append(_shift_y_int(comp, dy))

    # TALK LOOP: 72 frames = 3.00s @ 24fps
    # Smooth multi-frame mouth cycles (varied syllable peaks) + gentle mid-speech blink + 2px bob
    talk_n = 72
    # Keyframes: (frame_idx, openness in [0..1]) looping smoothly back to 0.0 at 72
    mouth_keys = [
        (0, 0.00),
        (5, 0.55),
        (9, 1.00),
        (14, 0.30),
        (19, 0.82),
        (24, 0.42),
        (29, 0.95),
        (34, 0.08),
        (39, 0.00),
        (44, 0.62),
        (49, 1.00),
        (54, 0.38),
        (59, 0.78),
        (65, 0.28),
        (72, 0.00),
    ]

    def sample_openness(f: int) -> float:
        for idx in range(len(mouth_keys) - 1):
            f0, v0 = mouth_keys[idx]
            f1, v1 = mouth_keys[idx + 1]
            if f0 <= f <= f1:
                u = _smoothstep((f - f0) / float(max(1, f1 - f0)))
                return v0 + (v1 - v0) * u
        return 0.0

    talk_frames: list[Image.Image] = []
    for i in range(talk_n):
        phase = i / float(talk_n)
        dy = -int(round(2.0 * (0.5 - 0.5 * math.cos(2.0 * math.pi * phase * 2.0))))
        op = sample_openness(i)
        if op <= 0.35:
            comp = _blend_premul(idle, talk_small, op / 0.35)
        elif op <= 0.68:
            comp = _blend_premul(talk_small, talk_mid, (op - 0.35) / 0.33)
        else:
            comp = _blend_premul(talk_mid, talk_open, (op - 0.68) / 0.32)
        w_blink = _pulse(i, start=36, fade_in=3, hold=2, fade_out=4)
        if w_blink > 0.0:
            comp = _blend_region_premul(comp, blink, eye_mask, w_blink)
        talk_frames.append(_shift_y_int(comp, dy))

    idle_info = encode_animated_webp(idle_frames, pet_dir / "idle_loop.webp", fps=FPS, quality=quality)
    talk_info = encode_animated_webp(talk_frames, pet_dir / "talk_loop.webp", fps=FPS, quality=quality)

    return {
        "pet_id": "cream_bunny",
        "source": "synthesized_from_pngs",
        "src_frames": 6,
        "src_size": f"{sample.width}x{sample.height}",
        "bbox": [0, 0, sample.width, sample.height],
        "canvas": f"{out_w}x{out_h}",
        "idle_range": [0, idle_n],
        "talk_range": [0, talk_n],
        "idle_loop": idle_info,
        "talk_loop": talk_info,
        "elapsed_s": round(time.time() - t0, 1),
    }


def _worker(args: tuple[str, str, int, int, int, int]) -> dict:
    pet_id, downloads_str, target_h, quality, idle_seg_len, talk_seg_len = args
    if pet_id == "cream_bunny":
        return process_cream_bunny(target_h=target_h, quality=quality)
    mp4_path = Path(downloads_str) / VEO_MP4_MAP[pet_id]
    if not mp4_path.exists():
        raise FileNotFoundError(f"Missing MP4 for {pet_id}: {mp4_path}")
    return process_veo_pet(
        pet_id,
        mp4_path,
        target_h=target_h,
        quality=quality,
        idle_seg_len=idle_seg_len,
        talk_seg_len=talk_seg_len,
    )


def build_all(
    pet_ids: list[str],
    downloads_dir: Path,
    target_h: int,
    quality: int,
    idle_seg_len: int,
    talk_seg_len: int,
    workers: int,
) -> tuple[list[dict], int]:
    tasks = [(pid, str(downloads_dir), target_h, quality, idle_seg_len, talk_seg_len) for pid in pet_ids]
    results: list[dict] = []
    if workers <= 1 or len(tasks) == 1:
        for t in tasks:
            r = _worker(t)
            results.append(r)
            print(
                f"  done {r['pet_id']:17s} {r['canvas']:8s} "
                f"idle={r['idle_loop']['kb']:6.1f}KB ({r['idle_loop']['input_frames']}f/{r['idle_loop']['duration_s']}s) "
                f"talk={r['talk_loop']['kb']:6.1f}KB ({r['talk_loop']['input_frames']}f/{r['talk_loop']['duration_s']}s) "
                f"[{r['elapsed_s']}s]",
                flush=True,
            )
    else:
        with ProcessPoolExecutor(max_workers=workers) as ex:
            futs = {ex.submit(_worker, t): t[0] for t in tasks}
            for fut in as_completed(futs):
                r = fut.result()
                results.append(r)
                print(
                    f"  done {r['pet_id']:17s} {r['canvas']:8s} "
                    f"idle={r['idle_loop']['kb']:6.1f}KB ({r['idle_loop']['input_frames']}f/{r['idle_loop']['duration_s']}s) "
                    f"talk={r['talk_loop']['kb']:6.1f}KB ({r['talk_loop']['input_frames']}f/{r['talk_loop']['duration_s']}s) "
                    f"[{r['elapsed_s']}s]",
                    flush=True,
                )

    order = {pid: i for i, pid in enumerate(ALL_PETS)}
    results.sort(key=lambda r: order.get(r["pet_id"], 999))
    total_bytes = sum(r["idle_loop"]["bytes"] + r["talk_loop"]["bytes"] for r in results)
    return results, total_bytes


def main() -> int:
    p = argparse.ArgumentParser(description="Build 24fps RGBA animated WebP loops for ReDawn pets.")
    p.add_argument("--downloads-dir", type=Path, default=DEFAULT_DOWNLOADS_DIR)
    p.add_argument("--height", type=int, default=304)
    p.add_argument("--quality", type=int, default=68)
    p.add_argument("--idle-seg", type=int, default=IDLE_SEG_LEN)
    p.add_argument("--talk-seg", type=int, default=TALK_SEG_LEN)
    p.add_argument("--workers", type=int, default=6)
    p.add_argument("--only", default="", help="Comma-separated pet IDs to build")
    p.add_argument("--report", type=Path, default=None, help="Optional JSON report path")
    args = p.parse_args()

    pet_ids = [x.strip() for x in args.only.split(",") if x.strip()] if args.only else ALL_PETS
    print(
        f"Building {len(pet_ids)} pets @ {FPS}fps, target_h={args.height}, q={args.quality}, "
        f"idle_seg={args.idle_seg}, talk_seg={args.talk_seg}, workers={args.workers}",
        flush=True,
    )
    t0 = time.time()
    results, total_bytes = build_all(
        pet_ids, args.downloads_dir, args.height, args.quality, args.idle_seg, args.talk_seg, args.workers
    )
    total_mb = total_bytes / (1024.0 * 1024.0)
    budget_ok = "OK (< 16 MB)" if total_bytes < MAX_TOTAL_BYTES else "OVER 16 MB"
    print(
        f"\nPass complete in {time.time() - t0:.1f}s | Total ({len(results)*2} files): "
        f"{total_mb:.2f} MB [{budget_ok}]",
        flush=True,
    )

    # Report summary table
    print("\nSummary:")
    print(f"{'pet_id':18s} {'canvas':8s} {'idle(KB/f/s)':18s} {'talk(KB/f/s)':18s} {'idle_seg':11s} {'talk_seg':11s} {'loop'}")
    for r in results:
        il = r["idle_loop"]
        tl = r["talk_loop"]
        print(
            f"{r['pet_id']:18s} {r['canvas']:8s} "
            f"{il['kb']:6.1f}/{il['input_frames']:2d}/{il['duration_s']:4.2f}s   "
            f"{tl['kb']:6.1f}/{tl['input_frames']:2d}/{tl['duration_s']:4.2f}s   "
            f"{str(tuple(r['idle_range'])):11s} {str(tuple(r['talk_range'])):11s} "
            f"{il['loop']}/{tl['loop']}"
        )

    if args.report:
        args.report.parent.mkdir(parents=True, exist_ok=True)
        args.report.write_text(
            json.dumps(
                {
                    "height": args.height,
                    "quality": args.quality,
                    "fps": FPS,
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
