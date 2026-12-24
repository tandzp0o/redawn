"""Generate 4 warm, rich, seamlessly looping stereo cozy BGM tracks (.m4a)
for ReDawn's Motivational Radio (15-30s) & Heart-to-Heart Companion Chat.

100% original royalty-free procedural synthesis (128 kbps stereo AAC, 44.1 kHz,
~32-36s seamless loops with circular wrap-around FDN warm hall reverb):
  - morning_piano.m4a  : Felt-hammer acoustic piano ballad (Morning Radio inspired)
  - sunset_guitar.m4a  : Warm nylon fingerpicked guitar + airy body harmonics
  - rain_lofi.m4a      : Gentle rainy window drizzle + warm Rhodes lo-fi chords
  - night_musicbox.m4a : Delicate celesta/music-box lullaby + warm hall pad
"""
from __future__ import annotations

import math
import shutil
import subprocess
import tempfile
import wave
from pathlib import Path
import numpy as np

SR = 44100
OUT_DIR = Path(r"D:\redawn\assets\audio\bgm")


def _get_ffmpeg() -> str:
    sys_ff = shutil.which("ffmpeg")
    if sys_ff:
        return sys_ff
    try:
        import imageio_ffmpeg
        return imageio_ffmpeg.get_ffmpeg_exe()
    except Exception as exc:
        raise RuntimeError("ffmpeg not found on PATH or via imageio-ffmpeg") from exc


def midi_to_hz(m: float) -> float:
    return 440.0 * (2.0 ** ((m - 69.0) / 12.0))


def _one_pole_lowpass(sig: np.ndarray, cutoff_hz: float) -> np.ndarray:
    """Fast vectorized-ish 1-pole low-pass filter using scipy-free FFT or loop."""
    # Exact circular-safe frequency-domain 1-pole low-pass for smooth warmth & zero edge clicks
    n = sig.shape[0]
    freqs = np.fft.rfftfreq(n, d=1.0 / SR).astype(np.float32)
    h = 1.0 / (1.0 + 1j * (freqs / max(cutoff_hz, 20.0)))
    spec = np.fft.rfft(sig, axis=0)
    if sig.ndim == 2:
        h = h[:, None]
    out = np.fft.irfft(spec * h, n=n, axis=0).astype(np.float32)
    return out


def _soft_highpass(sig: np.ndarray, cutoff_hz: float = 38.0) -> np.ndarray:
    n = sig.shape[0]
    freqs = np.fft.rfftfreq(n, d=1.0 / SR).astype(np.float32)
    h = (freqs / max(cutoff_hz, 5.0)) / (1.0 + freqs / max(cutoff_hz, 5.0))
    spec = np.fft.rfft(sig, axis=0)
    if sig.ndim == 2:
        h = h[:, None]
    return np.fft.irfft(spec * h, n=n, axis=0).astype(np.float32)


def _apply_allpass_circular(x: np.ndarray, delay_samples: int, g: float) -> np.ndarray:
    """Circular Schroeder allpass diffuser for seamless lush reverb."""
    n = x.shape[0]
    d = delay_samples % n
    # Spectral exact transfer function of circular allpass: (g + z^-d) / (1 + g z^-d)
    k = np.arange(n // 2 + 1, dtype=np.float64)
    theta = -2.0 * math.pi * k * d / n
    z_d = np.cos(theta) + 1j * np.sin(theta)
    h = ((g + z_d) / (1.0 + g * z_d)).astype(np.complex64)
    return np.fft.irfft(np.fft.rfft(x) * h, n=n).astype(np.float32)


def warm_hall_reverb(sig: np.ndarray, mix: float = 0.36, rt60_scale: float = 1.0) -> np.ndarray:
    """Seamless circular 4-line Hadamard FDN + allpass-diffused warm concert hall reverb.

    Because every delay wraps circularly in the frequency domain, the reverb tail
    at the end of the track flows seamlessly into the beginning (zero click/drop!).
    """
    n = sig.shape[0]
    mono_mid = 0.5 * (sig[:, 0] + sig[:, 1])
    # Pre-filter & diffuse input gently for felt-piano silkiness
    diff = _one_pole_lowpass(mono_mid, 3800.0)
    diff = _apply_allpass_circular(diff, int(0.0047 * SR), 0.62)
    diff = _apply_allpass_circular(diff, int(0.0113 * SR), 0.56)
    diff = _apply_allpass_circular(diff, int(0.0197 * SR), 0.48)

    # 8-tap warm hall comb bank with mutually prime delays & decaying damping
    delays_l = [0.0297, 0.0371, 0.0411, 0.0523, 0.0683, 0.0859, 0.1129, 0.1487]
    delays_r = [0.0313, 0.0389, 0.0437, 0.0557, 0.0719, 0.0897, 0.1187, 0.1543]

    freqs = np.fft.rfftfreq(n, d=1.0 / SR).astype(np.float64)
    # Frequency-dependent damping (air absorption: highs decay faster than warm lows)
    damp_curve = 1.0 / np.sqrt(1.0 + (freqs / 2600.0) ** 2)
    k = np.arange(n // 2 + 1, dtype=np.float64)

    base_spec = np.fft.rfft(diff).astype(np.complex128)
    wet_l_spec = np.zeros_like(base_spec)
    wet_r_spec = np.zeros_like(base_spec)

    # Pre-delay ~24 ms for acoustic openness
    pre_d = int(0.024 * SR)
    pre_theta = -2.0 * math.pi * k * pre_d / n
    pre_spec = base_spec * (np.cos(pre_theta) + 1j * np.sin(pre_theta))

    for i, dl_s in enumerate(delays_l):
        d = max(1, int(round(dl_s * SR)))
        g_dc = min(0.84, (0.58 + 0.028 * i) * rt60_scale)
        g = g_dc * (0.45 + 0.55 * damp_curve)
        theta = -2.0 * math.pi * k * d / n
        zd = np.cos(theta) + 1j * np.sin(theta)
        sign = 1.0 if i % 2 == 0 else -1.0
        wet_l_spec += sign * pre_spec * zd / (1.0 - g * zd)

    for i, dr_s in enumerate(delays_r):
        d = max(1, int(round(dr_s * SR)))
        g_dc = min(0.84, (0.58 + 0.028 * i) * rt60_scale)
        g = g_dc * (0.45 + 0.55 * damp_curve)
        theta = -2.0 * math.pi * k * d / n
        zd = np.cos(theta) + 1j * np.sin(theta)
        sign = -1.0 if i % 2 == 0 else 1.0
        wet_r_spec += sign * pre_spec * zd / (1.0 - g * zd)

    wet = np.empty_like(sig)
    wet[:, 0] = np.fft.irfft(wet_l_spec / len(delays_l), n=n).astype(np.float32)
    wet[:, 1] = np.fft.irfft(wet_r_spec / len(delays_r), n=n).astype(np.float32)

    # Gentle stereo widening on wet tail + low-cut to prevent mud
    wet = _soft_highpass(wet, 110.0)
    wet = _one_pole_lowpass(wet, 3600.0)
    # Match wet RMS gently relative to dry so mix stays predictable
    dry_rms = float(np.sqrt(np.mean(sig * sig) + 1e-12))
    wet_rms = float(np.sqrt(np.mean(wet * wet) + 1e-12))
    if wet_rms > 1e-6:
        wet *= (dry_rms / wet_rms) * 0.92

    return sig * (1.0 - mix * 0.32) + wet * mix


def _felt_hammer_noise(n_len: int, rng: np.random.Generator, brightness: float = 0.22) -> np.ndarray:
    """Subtle soft felt-hammer thump on piano note onset."""
    m = min(n_len, int(0.032 * SR))
    if m < 8:
        return np.zeros(n_len, dtype=np.float32)
    t = np.arange(m, dtype=np.float32) / SR
    noise = rng.normal(0.0, 1.0, m).astype(np.float32)
    k = np.ones(19, dtype=np.float32) / 19.0
    thump = np.convolve(np.convolve(noise, k, mode="same"), k, mode="same")
    env = np.exp(-t * 140.0) * np.clip(t / 0.0025, 0.0, 1.0)
    out = np.zeros(n_len, dtype=np.float32)
    out[:m] = thump * env * brightness
    return out


def add_note(
    buf: np.ndarray,
    start_s: float,
    dur_s: float,
    midi: float,
    amp: float,
    pan: float = 0.0,
    timbre: str = "piano",
    rng: np.random.Generator | None = None,
) -> None:
    """Synthesize a rich, expressive warm acoustic note with circular wrap-around."""
    n_total = buf.shape[0]
    n_len = int(round(dur_s * SR))
    if n_len <= 16:
        return
    t = np.arange(n_len, dtype=np.float32) / SR
    f0 = midi_to_hz(midi)

    if rng is None:
        rng = np.random.default_rng(int(midi * 13 + start_s * 97))

    # Natural pitch-dependent decay (bass notes ring longer, treble decays softer/shorter)
    pitch_factor = max(0.55, min(1.85, (f0 / 261.63) ** 0.42))

    if timbre == "piano":
        # Felt-hammer upright/grand piano with realistic string inharmonicity + unison detune
        b_inh = 0.00018 if midi < 60 else 0.00034
        # Slight stereo unison detune for rich singing warmth
        detune_cents = 1.45
        f_a = f0 * (2.0 ** (-detune_cents / 1200.0))
        f_b = f0 * (2.0 ** (+detune_cents / 1200.0))
        ph1 = float(rng.uniform(0, 2 * math.pi))
        ph2 = float(rng.uniform(0, 2 * math.pi))

        def string_voice(fb: float, ph_off: float) -> np.ndarray:
            d1 = 0.72 * pitch_factor
            d2 = 1.65 * pitch_factor
            d3 = 2.95 * pitch_factor
            d4 = 4.60 * pitch_factor
            d5 = 6.50 * pitch_factor
            # Soft two-stage piano envelope: initial bloom then singing sustain tail
            e1 = (0.72 * np.exp(-t * d1) + 0.28 * np.exp(-t * d1 * 0.46))
            s = (
                1.00 * np.sin(2 * math.pi * fb * t + ph_off) * e1
                + 0.36 * np.sin(2 * math.pi * fb * 2.0 * math.sqrt(1 + 4 * b_inh) * t + ph_off * 0.5) * np.exp(-t * d2)
                + 0.14 * np.sin(2 * math.pi * fb * 3.0 * math.sqrt(1 + 9 * b_inh) * t + 0.2) * np.exp(-t * d3)
                + 0.055 * np.sin(2 * math.pi * fb * 4.0 * math.sqrt(1 + 16 * b_inh) * t) * np.exp(-t * d4)
                + 0.022 * np.sin(2 * math.pi * fb * 5.0 * math.sqrt(1 + 25 * b_inh) * t) * np.exp(-t * d5)
            )
            return s

        vl = string_voice(f_a, ph1)
        vr = string_voice(f_b, ph2)
        hammer = _felt_hammer_noise(n_len, rng, brightness=0.14 if midi >= 55 else 0.10)
        # Soft felt attack (12-18ms rounded bloom)
        attack = 1.0 - np.exp(-t / 0.0085)
        release = np.clip((dur_s - t) / 0.28, 0.0, 1.0) ** 1.4
        env = attack * release
        l_sig = ((vl * 0.85 + vr * 0.15) * env + hammer * 0.6) * amp
        r_sig = ((vr * 0.85 + vl * 0.15) * env + hammer * 0.6) * amp

        l_gain = math.cos((pan + 1.0) * math.pi / 4.0)
        r_gain = math.sin((pan + 1.0) * math.pi / 4.0)
        idx = (int(round(start_s * SR)) + np.arange(n_len)) % n_total
        buf[idx, 0] += (l_sig * l_gain).astype(np.float32)
        buf[idx, 1] += (r_sig * r_gain).astype(np.float32)
        return

    elif timbre == "guitar":
        # Warm nylon fingerpicked guitar: round body fundamental + sweet pluck harmonics
        d1 = 0.95 * pitch_factor
        d2 = 1.95 * pitch_factor
        d3 = 3.55 * pitch_factor
        d4 = 5.40 * pitch_factor
        wave_s = (
            1.00 * np.sin(2 * math.pi * f0 * t) * np.exp(-t * d1)
            + 0.48 * np.sin(2 * math.pi * f0 * 2.0 * t + 0.35) * np.exp(-t * d2)
            + 0.22 * np.sin(2 * math.pi * f0 * 3.0 * t + 0.15) * np.exp(-t * d3)
            + 0.08 * np.sin(2 * math.pi * f0 * 4.0 * t) * np.exp(-t * d4)
            # Subtle wood body resonance warmth
            + 0.14 * np.sin(2 * math.pi * (f0 * 0.999) * t + 0.9) * np.exp(-t * d1 * 1.4)
        )
        pluck = _felt_hammer_noise(n_len, rng, brightness=0.09)
        attack = 1.0 - np.exp(-t / 0.005)
        release = np.clip((dur_s - t) / 0.20, 0.0, 1.0) ** 1.3
        mono = ((wave_s * attack * release) + pluck) * amp

    elif timbre == "rhodes":
        # Warm vintage electric Rhodes tine + lush slow stereo tremolo
        trem = 1.0 + 0.09 * np.sin(2 * math.pi * 3.8 * t)
        wave_s = (
            1.00 * np.sin(2 * math.pi * f0 * t) * np.exp(-t * 0.62 * pitch_factor)
            + 0.28 * np.sin(2 * math.pi * f0 * 2.0 * t + 0.2) * np.exp(-t * 1.85 * pitch_factor)
            + 0.11 * np.sin(2 * math.pi * f0 * 3.0 * t) * np.exp(-t * 3.2 * pitch_factor)
            + 0.11 * np.sin(2 * math.pi * f0 * 7.0 * t) * np.exp(-t * 8.5)
        ) * trem
        attack = 1.0 - np.exp(-t / 0.011)
        release = np.clip((dur_s - t) / 0.26, 0.0, 1.0) ** 1.2
        mono = wave_s * attack * release * amp

    elif timbre == "celesta":
        # Delicate music box / celesta bell with shimmering soft overtone
        wave_s = (
            1.00 * np.sin(2 * math.pi * f0 * t) * np.exp(-t * 1.35 * pitch_factor)
            + 0.30 * np.sin(2 * math.pi * f0 * 2.0 * t + 0.1) * np.exp(-t * 2.5 * pitch_factor)
            + 0.15 * np.sin(2 * math.pi * f0 * 4.0 * t + 0.4) * np.exp(-t * 4.2 * pitch_factor)
            + 0.05 * np.sin(2 * math.pi * f0 * 6.0 * t) * np.exp(-t * 6.8)
        )
        attack = 1.0 - np.exp(-t / 0.004)
        release = np.clip((dur_s - t) / 0.22, 0.0, 1.0)
        mono = wave_s * attack * release * amp

    else:  # airy warm pad / strings cushion
        f_l = f0 * 0.9978
        f_r = f0 * 1.0022
        env = np.clip(t / 1.1, 0.0, 1.0) ** 1.3 * np.clip((dur_s - t) / 1.35, 0.0, 1.0) ** 1.3
        sl = (
            0.72 * np.sin(2 * math.pi * f_l * t)
            + 0.20 * np.sin(2 * math.pi * f0 * 2.0 * t + 0.2)
            + 0.05 * np.sin(2 * math.pi * f0 * 3.0 * t)
        ) * env * amp
        sr_w = (
            0.72 * np.sin(2 * math.pi * f_r * t + 0.6)
            + 0.20 * np.sin(2 * math.pi * f0 * 2.0 * t + 0.9)
            + 0.05 * np.sin(2 * math.pi * f0 * 3.0 * t + 0.3)
        ) * env * amp
        idx = (int(round(start_s * SR)) + np.arange(n_len)) % n_total
        buf[idx, 0] += sl.astype(np.float32)
        buf[idx, 1] += sr_w.astype(np.float32)
        return

    l_gain = math.cos((pan + 1.0) * math.pi / 4.0)
    r_gain = math.sin((pan + 1.0) * math.pi / 4.0)
    idx = (int(round(start_s * SR)) + np.arange(n_len)) % n_total
    buf[idx, 0] += (mono * l_gain).astype(np.float32)
    buf[idx, 1] += (mono * r_gain).astype(np.float32)


def render_morning_piano() -> np.ndarray:
    """Warm felt-piano Morning Radio ballad (Cadd9 - G/B - Am7 - Fmaj7 - Em7 - Dm9 - G13sus4, 66 BPM)."""
    rng = np.random.default_rng(101)
    beat = 60.0 / 66.0
    total_beats = 36  # 9 bars -> wait: 8+1? Let's use 8 bars at 60 BPM = 32.0s OR 10 bars? Let's do 9? No, 8 bars @ 56? Let's do 8 bars of 4/4 at 58 BPM? Actually 36 beats (9 bars)? Better: 8 bars @ 56 BPM = 34.29s! Or 12 bars of 3/4 waltz @ 64 BPM = 33.75s! Wait: 4/4 emotional ballad 8 bars @ 57 BPM = 33.68s is super poetic and calm!
    # Wait: 4/4 @ 56 BPM = 34.29s. Let's use 10? No, 8-bar poetic loop repeated or 9-bar? 8 bars @ 56 BPM = 34.29s feels SO tender and Morning Radio!
    beat = 60.0 / 58.0  # 33.10s for 8 bars of 4/4 — warm, unhurried piano ballad!
    total_beats = 32
    buf = np.zeros((int(round(total_beats * beat * SR)), 2), dtype=np.float32)

    chords = [
        # (bass, [left-hand arpeggio tones], melody (beat_off, midi, dur_beats, vel))
        (48, [55, 60, 62, 64, 67], [(0.0, 76, 1.9, 0.22), (1.75, 74, 0.9, 0.17), (2.5, 72, 1.8, 0.20)]),          # Cadd9
        (47, [55, 59, 62, 67, 71], [(0.0, 74, 2.1, 0.21), (2.0, 71, 1.2, 0.16), (3.0, 72, 1.3, 0.18)]),          # G/B
        (45, [52, 57, 60, 64, 67], [(0.0, 72, 1.8, 0.21), (1.5, 69, 1.1, 0.16), (2.5, 72, 1.7, 0.19)]),          # Am7
        (41, [53, 57, 60, 64, 69], [(0.0, 69, 2.3, 0.20), (2.0, 72, 1.1, 0.17), (3.0, 74, 1.4, 0.19)]),          # Fmaj7
        (48, [55, 60, 62, 64, 67], [(0.0, 76, 1.7, 0.22), (1.5, 79, 1.6, 0.23), (3.0, 76, 1.2, 0.18)]),          # Cadd9 soaring
        (47, [55, 59, 62, 67, 71], [(0.0, 74, 2.0, 0.20), (2.0, 76, 1.0, 0.18), (3.0, 74, 1.2, 0.17)]),          # G/B
        (45, [52, 57, 60, 64, 67], [(0.0, 72, 1.8, 0.20), (1.75, 67, 1.1, 0.15), (2.75, 69, 1.5, 0.18)]),        # Am7 tender
        (41, [53, 57, 60, 64, 67], [(0.0, 72, 1.4, 0.19), (1.25, 69, 2.2, 0.18), (2.75, 67, 1.8, 0.15)]),        # Fmaj9 -> home
    ]
    for bar, (bass, notes, mel) in enumerate(chords):
        t0 = bar * 4.0 * beat
        # Deep singing left-hand bass + soft fifth resonance
        add_note(buf, t0, 4.4 * beat, bass, 0.26, pan=-0.28, timbre="piano", rng=rng)
        add_note(buf, t0 + 0.025, 4.2 * beat, bass + 7, 0.13, pan=-0.20, timbre="piano", rng=rng)
        # Cushion pad subtly underneath to glue chords softly
        add_note(buf, t0, 4.6 * beat, bass + 12, 0.055, pan=0.0, timbre="pad", rng=rng)
        add_note(buf, t0, 4.6 * beat, notes[2], 0.032, pan=0.10, timbre="pad", rng=rng)

        # Gentle broken-chord felt-piano accompaniment with slight rubato humanization
        arp_pattern = [0, 1, 2, 3, 4, 3, 2, 1]
        for step, ni in enumerate(arp_pattern):
            jit = float(rng.uniform(-0.012, 0.012))
            vel = 0.105 + (0.022 if step in (0, 4) else 0.0) + float(rng.uniform(-0.008, 0.008))
            pan_v = -0.32 + 0.09 * step
            add_note(
                buf,
                t0 + step * 0.5 * beat + jit,
                2.5 * beat,
                notes[ni % len(notes)],
                vel,
                pan=pan_v,
                timbre="piano",
                rng=rng,
            )

        # Singing right-hand Morning Radio melody (soft doubled octave whisper on peak notes)
        for off, m, db, vel in mel:
            jit = float(rng.uniform(-0.008, 0.012))
            add_note(buf, t0 + off * beat + jit, (db + 0.85) * beat, m, vel, pan=0.18, timbre="piano", rng=rng)
            if m >= 76:
                add_note(buf, t0 + off * beat + jit + 0.015, (db + 0.7) * beat, m - 12, vel * 0.30, pan=0.06, timbre="piano", rng=rng)

    out = warm_hall_reverb(buf, mix=0.40, rt60_scale=1.08)
    return _one_pole_lowpass(out, 5800.0)


def render_sunset_guitar() -> np.ndarray:
    """Gentle acoustic nylon guitar fingerpicking (Dm9 - G13 - Cmaj7 - Am9, 58 BPM -> 33.1s)."""
    rng = np.random.default_rng(202)
    beat = 60.0 / 58.0
    total_beats = 32
    buf = np.zeros((int(round(total_beats * beat * SR)), 2), dtype=np.float32)

    chords = [
        (50, [57, 60, 64, 69], [(0.5, 72, 1.8), (2.5, 69, 1.7)]),
        (43, [55, 59, 64, 65], [(0.0, 71, 2.2), (2.5, 67, 1.6)]),
        (48, [55, 59, 64, 67], [(0.5, 72, 2.0), (2.5, 71, 1.6)]),
        (45, [52, 57, 62, 64], [(0.0, 69, 2.3), (2.5, 67, 1.6)]),
        (50, [57, 60, 64, 69], [(0.0, 74, 1.7), (2.0, 72, 1.9)]),
        (43, [55, 59, 64, 67], [(0.0, 71, 1.9), (2.0, 69, 1.9)]),
        (48, [55, 59, 64, 67], [(0.0, 67, 2.1), (2.5, 72, 1.6)]),
        (48, [55, 60, 64, 67], [(0.0, 71, 2.4), (2.5, 67, 1.9)]),
    ]
    for bar, (bass, notes, mel) in enumerate(chords):
        t0 = bar * 4.0 * beat
        add_note(buf, t0, 4.1 * beat, bass, 0.23, pan=-0.25, timbre="guitar", rng=rng)
        add_note(buf, t0 + 2.0 * beat, 2.4 * beat, bass + 7, 0.14, pan=-0.12, timbre="guitar", rng=rng)
        add_note(buf, t0, 4.4 * beat, bass + 12, 0.042, pan=0.0, timbre="pad", rng=rng)
        seq = [0, 1, 2, 3, 2, 1, 3, 2]
        for s, idx in enumerate(seq):
            jit = float(rng.uniform(-0.01, 0.01))
            add_note(
                buf,
                t0 + s * 0.5 * beat + jit,
                2.2 * beat,
                notes[idx],
                0.135 + float(rng.uniform(-0.01, 0.01)),
                pan=-0.20 + 0.08 * s,
                timbre="guitar",
                rng=rng,
            )
        for off, m, db in mel:
            add_note(buf, t0 + off * beat, (db + 0.6) * beat, m, 0.18, pan=0.22, timbre="guitar", rng=rng)
            # Soft harmonic shimmer octave
            add_note(buf, t0 + off * beat + 0.012, db * 0.6 * beat, m + 12, 0.045, pan=-0.18, timbre="celesta", rng=rng)

    out = warm_hall_reverb(buf, mix=0.35, rt60_scale=0.98)
    return _one_pole_lowpass(out, 5400.0)


def render_rain_lofi() -> np.ndarray:
    """Soft rainy window drizzle + warm vintage Rhodes lo-fi chords (56 BPM -> 34.29s)."""
    beat = 60.0 / 56.0
    total_beats = 32
    n = int(round(total_beats * beat * SR))
    buf = np.zeros((n, 2), dtype=np.float32)

    rng = np.random.default_rng(303)
    # Cozy pink-ish stereo rain bed (filtered smoothly in frequency domain for seamless loop)
    white = rng.normal(0.0, 1.0, (n, 2)).astype(np.float32)
    freqs = np.fft.rfftfreq(n, d=1.0 / SR).astype(np.float32)
    # Pink tilt + gentle window glass band-shaping (soft hiss, warm body)
    pink_h = (1.0 / np.sqrt(np.maximum(freqs, 40.0) / 120.0)) * (1.0 / (1.0 + (freqs / 2900.0) ** 2))
    rain_spec = np.fft.rfft(white, axis=0) * pink_h[:, None]
    rain = np.fft.irfft(rain_spec, n=n, axis=0).astype(np.float32)
    rain_rms = float(np.sqrt(np.mean(rain * rain) + 1e-12))
    rain *= 0.022 / max(rain_rms, 1e-6)
    # Gentle breathing rain swell (exact 2 cycles over loop = seamless!)
    t_all = np.arange(n, dtype=np.float32) / n
    swell_l = 0.85 + 0.15 * np.sin(2 * math.pi * 2.0 * t_all)
    swell_r = 0.85 + 0.15 * np.cos(2 * math.pi * 2.0 * t_all)
    buf[:, 0] += rain[:, 0] * swell_l
    buf[:, 1] += rain[:, 1] * swell_r

    # Subtle distant window droplet pings
    for _ in range(42):
        pos = int(rng.integers(0, n - 4000))
        d_len = int(rng.integers(600, 1800))
        td = np.arange(d_len, dtype=np.float32) / SR
        df = float(rng.uniform(900, 2600))
        drop = np.sin(2 * math.pi * df * td) * np.exp(-td * 48.0) * float(rng.uniform(0.008, 0.020))
        pan = float(rng.uniform(-0.8, 0.8))
        buf[pos : pos + d_len, 0] += drop * math.cos((pan + 1.0) * math.pi / 4.0)
        buf[pos : pos + d_len, 1] += drop * math.sin((pan + 1.0) * math.pi / 4.0)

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
        add_note(buf, t0, 4.2 * beat, bass + 12, 0.16, pan=-0.12, timbre="rhodes", rng=rng)
        add_note(buf, t0, 4.4 * beat, bass, 0.085, pan=0.0, timbre="pad", rng=rng)
        for i, m in enumerate(notes):
            add_note(buf, t0 + i * 0.085, 4.0 * beat, m, 0.105, pan=-0.32 + 0.16 * i, timbre="rhodes", rng=rng)
        # Gentle tender upper Rhodes melody
        add_note(buf, t0 + 2.0 * beat, 2.0 * beat, notes[-1] + 12, 0.075, pan=0.25, timbre="rhodes", rng=rng)
        add_note(buf, t0 + 3.0 * beat, 1.5 * beat, notes[-2] + 12, 0.062, pan=-0.22, timbre="rhodes", rng=rng)

    out = warm_hall_reverb(buf, mix=0.38, rt60_scale=1.05)
    return _one_pole_lowpass(out, 4600.0)


def render_night_musicbox() -> np.ndarray:
    """Delicate midnight celesta/music-box lullaby over warm air pad (55 BPM -> 34.91s)."""
    rng = np.random.default_rng(404)
    beat = 60.0 / 55.0
    total_beats = 32
    buf = np.zeros((int(round(total_beats * beat * SR)), 2), dtype=np.float32)

    chords = [
        (43, [67, 71, 74, 78], [(0.0, 78, 1.8), (1.5, 76, 1.2), (2.5, 74, 1.8)]),
        (40, [64, 67, 71, 74], [(0.0, 74, 2.0), (2.0, 71, 1.5), (3.0, 74, 1.3)]),
        (48, [64, 67, 71, 76], [(0.0, 76, 1.8), (1.5, 74, 1.3), (2.5, 71, 1.8)]),
        (50, [66, 69, 71, 74], [(0.0, 71, 2.4), (2.5, 69, 1.8)]),
        (43, [67, 71, 74, 78], [(0.0, 79, 1.8), (1.5, 78, 1.3), (2.5, 74, 1.8)]),
        (40, [64, 67, 71, 74], [(0.0, 76, 2.0), (2.0, 74, 1.5), (3.0, 71, 1.3)]),
        (48, [64, 67, 71, 76], [(0.0, 74, 2.0), (2.0, 71, 1.8)]),
        (43, [67, 71, 74, 79], [(0.0, 74, 2.9), (2.5, 71, 1.9)]),
    ]
    for bar, (bass, notes, mel) in enumerate(chords):
        t0 = bar * 4.0 * beat
        add_note(buf, t0, 4.6 * beat, bass + 12, 0.115, pan=0.0, timbre="pad", rng=rng)
        add_note(buf, t0, 4.6 * beat, bass + 19, 0.068, pan=0.14, timbre="pad", rng=rng)
        add_note(buf, t0, 4.4 * beat, bass, 0.09, pan=-0.12, timbre="piano", rng=rng)
        for s in range(4):
            add_note(buf, t0 + s * beat, 2.3 * beat, notes[s % len(notes)], 0.11, pan=-0.26 + 0.17 * s, timbre="celesta", rng=rng)
        for off, m, db in mel:
            add_note(buf, t0 + off * beat, (db + 0.9) * beat, m, 0.15, pan=0.14, timbre="celesta", rng=rng)

    out = warm_hall_reverb(buf, mix=0.45, rt60_scale=1.18)
    return _one_pole_lowpass(out, 5200.0)


def save_m4a(sig: np.ndarray, out_path: Path, ffmpeg_exe: str) -> None:
    sig = _soft_highpass(sig, 36.0)
    # Gentle warm soft-clip saturation for cohesive analog warmth before peak normalization
    peak = float(np.max(np.abs(sig))) + 1e-9
    warm = np.tanh(sig / peak * 1.18) / np.tanh(1.18)
    # Normalize softly for voice ducking (~-2.8 dBFS peak)
    norm = np.clip(warm * 0.725, -0.98, 0.98)
    rms_db = 20.0 * math.log10(float(np.sqrt(np.mean(norm * norm) + 1e-12)))
    peak_db = 20.0 * math.log10(float(np.max(np.abs(norm)) + 1e-12))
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
                ffmpeg_exe, "-y", "-v", "error",
                "-i", str(wav_path),
                "-c:a", "aac", "-b:a", "128k", "-ar", "44100", "-ac", "2",
                "-movflags", "+faststart",
                str(out_path),
            ]
        )
        print(
            f"Generated {out_path.name}: {len(sig)/SR:.2f}s, "
            f"{out_path.stat().st_size/1024:.1f} KB | peak={peak_db:.1f} dBFS, rms={rms_db:.1f} dBFS"
        )
    finally:
        wav_path.unlink(missing_ok=True)


def main() -> None:
    ffmpeg_exe = _get_ffmpeg()
    save_m4a(render_morning_piano(), OUT_DIR / "morning_piano.m4a", ffmpeg_exe)
    save_m4a(render_sunset_guitar(), OUT_DIR / "sunset_guitar.m4a", ffmpeg_exe)
    save_m4a(render_rain_lofi(), OUT_DIR / "rain_lofi.m4a", ffmpeg_exe)
    save_m4a(render_night_musicbox(), OUT_DIR / "night_musicbox.m4a", ffmpeg_exe)


if __name__ == "__main__":
    main()
