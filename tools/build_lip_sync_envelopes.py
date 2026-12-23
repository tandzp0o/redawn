"""Generate real audio-driven anime lip-sync envelopes for ReDawn voice clips.

Decodes all bundled `.m4a` files under `assets/audio/voices/` with `ffmpeg`,
computes smoothed 30fps RMS energy + zero-crossing rate, applies a noise gate
so breaths/commas close the mouth cleanly, and outputs a compact JSON map:
  {
    "frameMs": 33,
    "envelopes": {
      "assets/audio/voices/gentle_female/morning_greeting_default_0.m4a": "001232100..."
    }
  }

Viseme digit scale:
  0 = closed mouth (silence / breath / pause)
  1 = small narrow parted mouth (soft syllable / consonant / e, i)
  2 = medium rounded mouth (normal syllable / o, u)
  3 = wide open vowel mouth (loud vowel / a, emphasis)
"""
from __future__ import annotations

import json
import subprocess
from pathlib import Path
import numpy as np

SAMPLE_RATE = 16000
FRAME_MS = 33
SAMPLES_PER_FRAME = int(SAMPLE_RATE * FRAME_MS / 1000)


def decode_pcm_mono(m4a_path: Path) -> np.ndarray:
    cmd = [
        "ffmpeg",
        "-v",
        "error",
        "-i",
        str(m4a_path),
        "-f",
        "s16le",
        "-ac",
        "1",
        "-ar",
        str(SAMPLE_RATE),
        "-",
    ]
    raw = subprocess.check_output(cmd)
    if not raw:
        return np.zeros(0, dtype=np.float32)
    return np.frombuffer(raw, dtype=np.int16).astype(np.float32) / 32768.0


def extract_viseme_string(pcm: np.ndarray) -> str:
    if pcm.size < SAMPLES_PER_FRAME:
        return "0"

    n_frames = pcm.size // SAMPLES_PER_FRAME
    rms = np.zeros(n_frames, dtype=np.float32)
    zcr = np.zeros(n_frames, dtype=np.float32)

    for i in range(n_frames):
        chunk = pcm[i * SAMPLES_PER_FRAME : (i + 1) * SAMPLES_PER_FRAME]
        rms[i] = float(np.sqrt(np.mean(chunk * chunk) + 1e-12))
        signs = np.signbit(chunk)
        zcr[i] = float(np.mean(signs[1:] != signs[:-1]))

    # Smooth envelope with faster attack (crisp syllable onset) and clean release
    smooth = np.zeros_like(rms)
    for i in range(n_frames):
        prev = smooth[i - 1] if i > 0 else 0.0
        alpha = 0.72 if rms[i] > prev else 0.48
        smooth[i] = prev * (1.0 - alpha) + rms[i] * alpha

    peak = float(np.percentile(smooth, 96)) if n_frames > 4 else float(np.max(smooth))
    if peak < 0.012:
        return "0" * n_frames

    gate = max(0.014, peak * 0.14)
    digits: list[int] = []
    for i in range(n_frames):
        e = float(smooth[i])
        if e < gate:
            digits.append(0)
            continue
        norm = min(1.0, (e - gate) / max(1e-5, peak - gate))
        # High-frequency sibilants / narrow vowels ('s', 'i', 'e') favor smaller viseme 1
        if norm < 0.30 or (norm < 0.46 and zcr[i] > 0.24):
            digits.append(1)
        elif norm < 0.70 or zcr[i] > 0.20:
            digits.append(2)
        else:
            digits.append(3)

    # Anti-chatter pass: remove isolated single-frame spikes between identical states
    out = digits.copy()
    for i in range(1, len(digits) - 1):
        if digits[i - 1] == digits[i + 1] and digits[i] != digits[i - 1]:
            out[i] = digits[i - 1]

    # Ensure trailing silence ends cleanly closed
    if out:
        out[-1] = 0
    return "".join(str(d) for d in out)


def main() -> None:
    root = Path(__file__).resolve().parent.parent
    voices_dir = root / "assets" / "audio" / "voices"
    files = sorted(voices_dir.rglob("*.m4a"))
    envelopes: dict[str, str] = {}
    for f in files:
        rel = f.relative_to(root).as_posix()
        pcm = decode_pcm_mono(f)
        envelopes[rel] = extract_viseme_string(pcm)

    out_path = voices_dir / "lip_sync.json"
    payload = {
        "frameMs": FRAME_MS,
        "levels": "0=closed,1=small,2=mid,3=open",
        "count": len(envelopes),
        "envelopes": envelopes,
    }
    out_path.write_text(json.dumps(payload, separators=(",", ":")), encoding="utf-8")
    total_bytes = out_path.stat().st_size
    sample_key = next(iter(envelopes))
    print(f"Generated {out_path} ({len(envelopes)} clips, {total_bytes} bytes)")
    print(f"Sample [{sample_key}]: {envelopes[sample_key][:80]}...")


if __name__ == "__main__":
    main()
