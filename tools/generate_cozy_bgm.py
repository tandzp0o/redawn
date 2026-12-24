"""Generate 4 warm, musical, seamlessly looping stereo cozy BGM tracks (.m4a)
for ReDawn's Motivational Radio (15-30s) & Heart-to-Heart Companion Chat.

100% original royalty-free procedural synthesis (warm felt piano, nylon guitar,
rain + Rhodes lo-fi, celesta lullaby) normalized softly for speech ducking.
"""
from __future__ import annotations

import math
import subprocess
import tempfile
import wave
from pathlib import Path
import numpy as np

SR = 44100
OUT_DIR = Path(r"D:\redawn\assets\audio\bgm")


def midi_to_hz(m: float) -> float:
    return 440.0 * (2.0 ** ((m - 69.0) / 12.0))


def simple_stereo_reverb(sig: np.ndarray, mix: float = 0.28) -> np.ndarray:
    """Lush Schroeder-style multi-tap stereo reverb with smooth tail wrapping."""
    n = sig.shape[0]
    out = sig.copy()
    taps_l = [(0.031, 0.34), (0.053, 0.26), (0.089, 0.21), (0.143, 0.16), (0.211, 0.12), (0.317, 0.08)]
    taps_r = [(0.037, 0.34), (0.061, 0.26), (0.097, 0.21), (0.157, 0.16), (0.229, 0.12), (0.331, 0.08)]
    wet = np.zeros_like(sig)
    for delay_s, gain in taps_l:
        d = int(delay_s * SR) % n
        wet[:, 0] += gain * np.roll(sig[:, 0], d)
    for delay_s, gain in taps_r:
        d = int(delay_s * SR) % n
        wet[:, 1] += gain * np.roll(sig[:, 1], d)
    # Gentle low-pass on wet signal (1-pole smoothing via moving average)
    kernel = np.array([0.15, 0.22, 0.26, 0.22, 0.15], dtype=np.float32)
    wet[:, 0] = np.convolve(wet[:, 0], kernel, mode="same")
    wet[:, 1] = np.convolve(wet[:, 1], kernel, mode="same")
    return out * (1.0 - mix * 0.4) + wet * mix


def add_note(
    buf: np.ndarray,
    start_s: float,
    dur_s: float,
    midi: float,
    amp: float,
    pan: float = 0.0,
    timbre: str = "piano",
) -> None:
    """Synthesize an expressive warm acoustic-like note with wrap-around looping."""
    n_total = buf.shape[0]
    n_len = int(round(dur_s * SR))
    if n_len <= 10:
        return
    t = np.arange(n_len, dtype=np.float32) / SR
    f0 = midi_to_hz(midi)

    if timbre == "piano":
        # Warm felt piano: soft hammer attack, decaying upper harmonics, subtle warmth
        wave_s = (
            1.00 * np.sin(2 * math.pi * f0 * t) * np.exp(-t * 1.15)
            + 0.42 * np.sin(2 * math.pi * f0 * 2.0 * t + 0.1) * np.exp(-t * 2.2)
            + 0.16 * np.sin(2 * math.pi * f0 * 3.0 * t + 0.2) * np.exp(-t * 3.8)
            + 0.06 * np.sin(2 * math.pi * f0 * 4.0 * t) * np.exp(-t * 5.4)
        )
        attack = np.clip(t / 0.018, 0.0, 1.0)
    elif timbre == "guitar":
        # Nylon acoustic fingerpick: warm fundamental + sweet 2nd/3rd pluck decay
        wave_s = (
            1.00 * np.sin(2 * math.pi * f0 * t) * np.exp(-t * 1.45)
            + 0.55 * np.sin(2 * math.pi * f0 * 2.0 * t + 0.3) * np.exp(-t * 2.4)
            + 0.24 * np.sin(2 * math.pi * f0 * 3.0 * t) * np.exp(-t * 3.9)
            + 0.08 * np.sin(2 * math.pi * f0 * 4.0 * t) * np.exp(-t * 6.0)
        )
        attack = np.clip(t / 0.010, 0.0, 1.0)
    elif timbre == "rhodes":
        # Warm electric Rhodes tine + subtle 4.5Hz tremolo
        trem = 1.0 + 0.08 * np.sin(2 * math.pi * 4.2 * t)
        wave_s = (
            1.00 * np.sin(2 * math.pi * f0 * t) * np.exp(-t * 0.85)
            + 0.25 * np.sin(2 * math.pi * f0 * 2.0 * t) * np.exp(-t * 2.1)
            + 0.14 * np.sin(2 * math.pi * f0 * 7.0 * t) * np.exp(-t * 9.5)
        ) * trem
        attack = np.clip(t / 0.022, 0.0, 1.0)
    elif timbre == "celesta":
        # Delicate music box / celesta bell
        wave_s = (
            1.00 * np.sin(2 * math.pi * f0 * t) * np.exp(-t * 1.8)
            + 0.32 * np.sin(2 * math.pi * f0 * 2.0 * t) * np.exp(-t * 3.2)
            + 0.18 * np.sin(2 * math.pi * f0 * 4.0 * t) * np.exp(-t * 5.0)
        )
        attack = np.clip(t / 0.008, 0.0, 1.0)
    else:  # warm pad
        wave_s = (
            0.70 * np.sin(2 * math.pi * f0 * t)
            + 0.25 * np.sin(2 * math.pi * f0 * 1.003 * t)
            + 0.12 * np.sin(2 * math.pi * f0 * 2.0 * t)
        )
        attack = np.clip(t / 0.9, 0.0, 1.0)
        rel = np.clip((dur_s - t) / 1.1, 0.0, 1.0)
        wave_s *= rel

    release = np.clip((dur_s - t) / 0.14, 0.0, 1.0)
    env = attack * release
    mono = (wave_s * env * amp).astype(np.float32)

    l_gain = math.cos((pan + 1.0) * math.pi / 4.0)
    r_gain = math.sin((pan + 1.0) * math.pi / 4.0)

    idx = (int(round(start_s * SR)) + np.arange(n_len)) % n_total
    buf[idx, 0] += mono * l_gain
    buf[idx, 1] += mono * r_gain


def render_morning_piano() -> np.ndarray:
    """Warm felt-piano Morning Radio ballad (Cadd9 -> G/B -> Am7 -> Fmaj7, 72 BPM)."""
    beat = 60.0 / 72.0
    total_beats = 32  # 8 bars, ~26.67s seamless loop
    buf = np.zeros((int(round(total_beats * beat * SR)), 2), dtype=np.float32)

    chords = [
        # (bass, [arpeggio chord tones], melody notes (beat_offset, midi, dur_beats))
        (48, [55, 60, 62, 64, 67], [(0.0, 76, 1.8), (1.5, 74, 1.0), (2.5, 72, 1.6)]),       # Cadd9
        (47, [55, 59, 62, 67, 71], [(0.0, 74, 2.0), (2.0, 71, 1.2), (3.0, 72, 1.2)]),       # G/B
        (45, [52, 57, 60, 64, 67], [(0.0, 72, 1.8), (1.5, 69, 1.2), (2.5, 72, 1.5)]),       # Am7
        (41, [53, 57, 60, 64, 69], [(0.0, 69, 2.2), (2.0, 72, 1.2), (3.0, 74, 1.2)]),       # Fmaj7
        (48, [55, 60, 62, 64, 67], [(0.0, 76, 1.6), (1.5, 79, 1.4), (3.0, 76, 1.2)]),       # Cadd9 lift
        (47, [55, 59, 62, 67, 71], [(0.0, 74, 2.0), (2.0, 76, 1.0), (3.0, 74, 1.2)]),       # G/B
        (45, [52, 57, 60, 64, 67], [(0.0, 72, 1.8), (2.0, 67, 1.2), (3.0, 69, 1.2)]),       # Am7 warm
        (41, [53, 57, 60, 64, 67], [(0.0, 69, 2.4), (2.5, 67, 1.8)]),                       # Fmaj9 resolve
    ]
    for bar, (bass, notes, mel) in enumerate(chords):
        t0 = bar * 4.0 * beat
        add_note(buf, t0, 4.2 * beat, bass, 0.24, pan=-0.18, timbre="piano")
        add_note(buf, t0, 4.4 * beat, bass + 12, 0.08, pan=0.0, timbre="pad")
        arp_pattern = [0, 1, 2, 3, 4, 3, 2, 1]
        for step, ni in enumerate(arp_pattern):
            add_note(
                buf,
                t0 + step * 0.5 * beat,
                2.2 * beat,
                notes[ni % len(notes)],
                0.13 + (0.02 if step % 2 == 0 else 0.0),
                pan=-0.28 + 0.08 * step,
                timbre="piano",
            )
        for off, m, db in mel:
            add_note(buf, t0 + off * beat, (db + 0.6) * beat, m, 0.21, pan=0.14, timbre="piano")

    return simple_stereo_reverb(buf, mix=0.34)


def render_sunset_guitar() -> np.ndarray:
    """Gentle acoustic nylon guitar fingerpicking (Dm9 -> G13 -> Cmaj7 -> A7sus4, 68 BPM)."""
    beat = 60.0 / 68.0
    total_beats = 32
    buf = np.zeros((int(round(total_beats * beat * SR)), 2), dtype=np.float32)

    chords = [
        (50, [57, 60, 64, 69], [(0.5, 72, 1.6), (2.5, 69, 1.6)]),
        (43, [55, 59, 64, 65], [(0.0, 71, 2.0), (2.5, 67, 1.5)]),
        (48, [55, 59, 64, 67], [(0.5, 72, 1.8), (2.5, 71, 1.5)]),
        (45, [52, 57, 62, 64], [(0.0, 69, 2.2), (2.5, 67, 1.5)]),
        (50, [57, 60, 64, 69], [(0.0, 74, 1.6), (2.0, 72, 1.8)]),
        (43, [55, 59, 64, 67], [(0.0, 71, 1.8), (2.0, 69, 1.8)]),
        (48, [55, 59, 64, 67], [(0.0, 67, 2.0), (2.5, 72, 1.5)]),
        (48, [55, 60, 64, 67], [(0.0, 71, 2.4), (2.5, 67, 1.8)]),
    ]
    for bar, (bass, notes, mel) in enumerate(chords):
        t0 = bar * 4.0 * beat
        add_note(buf, t0, 3.8 * beat, bass, 0.22, pan=-0.22, timbre="guitar")
        add_note(buf, t0 + 2.0 * beat, 2.2 * beat, bass + 7, 0.14, pan=-0.12, timbre="guitar")
        seq = [0, 1, 2, 3, 2, 1, 3, 2]
        for s, idx in enumerate(seq):
            add_note(buf, t0 + s * 0.5 * beat, 1.9 * beat, notes[idx], 0.14, pan=-0.15 + 0.06 * s, timbre="guitar")
        for off, m, db in mel:
            add_note(buf, t0 + off * beat, (db + 0.5) * beat, m, 0.18, pan=0.22, timbre="guitar")
    return simple_stereo_reverb(buf, mix=0.28)


def render_rain_lofi() -> np.ndarray:
    """Soft rainy window drizzle + warm Rhodes lo-fi chords (66 BPM)."""
    beat = 60.0 / 66.0
    total_beats = 32
    n = int(round(total_beats * beat * SR))
    buf = np.zeros((n, 2), dtype=np.float32)

    # Gentle pink-filtered stereo rain bed
    rng = np.random.default_rng(42)
    white = rng.normal(0, 1, (n, 2)).astype(np.float32)
    # 3-pass smoothing gives cozy soft rain hiss without harsh treble
    k = np.ones(11, dtype=np.float32) / 11.0
    rain = np.zeros_like(white)
    for ch in (0, 1):
        r = np.convolve(white[:, ch], k, mode="same")
        r = np.convolve(r, k, mode="same")
        rain[:, ch] = r * 0.045
    buf += rain

    chords = [
        (41, [53, 57, 60, 64, 67]),  # Fmaj9
        (40, [52, 55, 59, 62, 67]),  # Em7
        (38, [50, 53, 57, 60, 64]),  # Dm9
        (48, [52, 55, 59, 62, 67]),  # Cmaj9
        (41, [53, 57, 60, 64, 69]),  # Fmaj7
        (43, [55, 59, 62, 65, 69]),  # G9
        (45, [52, 57, 60, 64, 67]),  # Am7
        (48, [52, 55, 59, 64, 67]),  # Cmaj7
    ]
    for bar, (bass, notes) in enumerate(chords):
        t0 = bar * 4.0 * beat
        add_note(buf, t0, 4.1 * beat, bass + 12, 0.16, pan=-0.1, timbre="rhodes")
        for i, m in enumerate(notes):
            add_note(buf, t0 + i * 0.07, 3.8 * beat, m, 0.11, pan=-0.3 + 0.15 * i, timbre="rhodes")
        # Gentle syncopated echo on beat 2.5
        add_note(buf, t0 + 2.5 * beat, 1.8 * beat, notes[-1], 0.10, pan=0.25, timbre="rhodes")
        add_note(buf, t0 + 3.25 * beat, 1.4 * beat, notes[-2], 0.08, pan=-0.20, timbre="rhodes")

    return simple_stereo_reverb(buf, mix=0.35)


def render_night_musicbox() -> np.ndarray:
    """Delicate midnight celesta/music-box lullaby over warm air pad (64 BPM)."""
    beat = 60.0 / 64.0
    total_beats = 32
    buf = np.zeros((int(round(total_beats * beat * SR)), 2), dtype=np.float32)

    chords = [
        (43, [67, 71, 74, 78], [(0.0, 78, 1.6), (1.5, 76, 1.2), (2.5, 74, 1.6)]),
        (40, [64, 67, 71, 74], [(0.0, 74, 1.8), (2.0, 71, 1.4), (3.0, 74, 1.2)]),
        (48, [64, 67, 71, 76], [(0.0, 76, 1.6), (1.5, 74, 1.2), (2.5, 71, 1.6)]),
        (50, [66, 69, 71, 74], [(0.0, 71, 2.2), (2.5, 69, 1.6)]),
        (43, [67, 71, 74, 78], [(0.0, 79, 1.6), (1.5, 78, 1.2), (2.5, 74, 1.6)]),
        (40, [64, 67, 71, 74], [(0.0, 76, 1.8), (2.0, 74, 1.4), (3.0, 71, 1.2)]),
        (48, [64, 67, 71, 76], [(0.0, 74, 1.8), (2.0, 71, 1.6)]),
        (43, [67, 71, 74, 79], [(0.0, 74, 2.8), (2.5, 71, 1.8)]),
    ]
    for bar, (bass, notes, mel) in enumerate(chords):
        t0 = bar * 4.0 * beat
        add_note(buf, t0, 4.4 * beat, bass + 12, 0.13, pan=0.0, timbre="pad")
        add_note(buf, t0, 4.4 * beat, bass + 19, 0.08, pan=0.15, timbre="pad")
        for s in range(4):
            add_note(buf, t0 + s * beat, 2.0 * beat, notes[s % len(notes)], 0.12, pan=-0.25 + 0.16 * s, timbre="celesta")
        for off, m, db in mel:
            add_note(buf, t0 + off * beat, (db + 0.8) * beat, m, 0.16, pan=0.12, timbre="celesta")

    return simple_stereo_reverb(buf, mix=0.40)


def save_m4a(sig: np.ndarray, out_path: Path) -> None:
    peak = float(np.max(np.abs(sig))) + 1e-9
    # Normalize gently to -3 dBFS peak (~warm cozy loudness, never clips)
    norm = np.clip(sig / peak * 0.72, -1.0, 1.0)
    pcm = (norm * 32767.0).astype(np.int16)
    with tempfile.NamedTemporaryFile(suffix=".wav", delete=False) as tf:
        wav_path = Path(tf.name)
    try:
        with wave.open(str(wav_path), "wb") as wf:
            wf.setnchannels(2)
            wf.setsampwidth(2)
            wf.setframerate(SR)
            wf.writeframes(pcm.tobytes())
        out_path.parent.mkdir(parents=True, exist_ok=True)
        subprocess.check_call(
            [
                "ffmpeg", "-y", "-v", "error",
                "-i", str(wav_path),
                "-c:a", "aac", "-b:a", "96k", "-movflags", "+faststart",
                str(out_path),
            ]
        )
        print(f"Generated {out_path.name}: {len(sig)/SR:.2f}s, {out_path.stat().st_size/1024:.1f} KB")
    finally:
        wav_path.unlink(missing_ok=True)


def main() -> None:
    save_m4a(render_morning_piano(), OUT_DIR / "morning_piano.m4a")
    save_m4a(render_sunset_guitar(), OUT_DIR / "sunset_guitar.m4a")
    save_m4a(render_rain_lofi(), OUT_DIR / "rain_lofi.m4a")
    save_m4a(render_night_musicbox(), OUT_DIR / "night_musicbox.m4a")


if __name__ == "__main__":
    main()
