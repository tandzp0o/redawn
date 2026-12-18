"""Generate warm cozy offline WAV audio assets for ReDawn v0.1."""
import os
import wave
import numpy as np

SAMPLE_RATE = 22050  # Clean, lightweight, ~44 KB/sec mono or ~88 KB/sec stereo


def save_wav(path: str, samples: np.ndarray, sample_rate: int = SAMPLE_RATE) -> None:
    os.makedirs(os.path.dirname(path), exist_ok=True)
    clipped = np.clip(samples, -0.95, 0.95)
    pcm = (clipped * 32767.0).astype(np.int16)
    with wave.open(path, "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sample_rate)
        wf.writeframes(pcm.tobytes())


def warm_note(freq: float, dur: float, amp: float = 0.28, sr: int = SAMPLE_RATE) -> np.ndarray:
    t = np.linspace(0, dur, int(sr * dur), endpoint=False)
    # Soft Rhodes/kalimba harmonic blend
    sig = (
        1.00 * np.sin(2 * np.pi * freq * t)
        + 0.32 * np.sin(2 * np.pi * 2 * freq * t) * np.exp(-3.5 * t)
        + 0.12 * np.sin(2 * np.pi * 3 * freq * t) * np.exp(-6.0 * t)
    )
    attack = np.minimum(1.0, t / 0.025)
    decay = np.exp(-2.1 * t)
    fade_end = np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.08))
    return (sig / 1.35) * attack * decay * fade_end * amp


def soft_pad_chord(freqs: list[float], dur: float, amp: float = 0.14, sr: int = SAMPLE_RATE) -> np.ndarray:
    t = np.linspace(0, dur, int(sr * dur), endpoint=False)
    sig = np.zeros_like(t)
    for f in freqs:
        # Slight detuned warmth
        sig += 0.55 * np.sin(2 * np.pi * f * t)
        sig += 0.45 * np.sin(2 * np.pi * (f * 1.0018) * t)
        sig += 0.12 * np.sin(2 * np.pi * (2 * f) * t)
    sig /= max(1, len(freqs))
    env = np.minimum(1.0, t / 0.45) * np.minimum(1.0, np.maximum(0.0, (dur - t) / 0.65))
    return sig * env * amp


def mix_into(buf: np.ndarray, note: np.ndarray, start_sec: float, sr: int = SAMPLE_RATE) -> None:
    idx = int(start_sec * sr)
    if idx >= len(buf):
        return
    end = min(len(buf), idx + len(note))
    buf[idx:end] += note[: end - idx]


def main() -> None:
    # 1. Morning Chime (12s gentle pentatonic kalimba loop)
    dur_chime = 12.0
    chime = np.zeros(int(SAMPLE_RATE * dur_chime), dtype=np.float64)
    # C major 9 / F major 7 warm pentatonic notes
    melody = [
        (0.0, 523.25, 1.8),  # C5
        (0.55, 659.25, 1.8),  # E5
        (1.10, 783.99, 2.0),  # G5
        (1.75, 587.33, 2.2),  # D5
        (3.00, 440.00, 1.8),  # A4
        (3.55, 523.25, 1.8),  # C5
        (4.10, 659.25, 2.2),  # E5
        (4.80, 587.33, 2.4),  # D5
        (6.00, 349.23, 2.2),  # F4
        (6.55, 440.00, 1.9),  # A4
        (7.10, 523.25, 2.0),  # C5
        (7.75, 659.25, 2.4),  # E5
        (9.00, 392.00, 2.2),  # G4
        (9.60, 493.88, 2.0),  # B4
        (10.2, 587.33, 1.7),  # D5
    ]
    for s, f, d in melody:
        mix_into(chime, warm_note(f, d, amp=0.28), s)
    mix_into(chime, soft_pad_chord([261.63, 329.63, 392.0, 493.88], 6.0, amp=0.10), 0.0)
    mix_into(chime, soft_pad_chord([174.61, 261.63, 329.63, 440.0], 6.0, amp=0.10), 6.0)
    save_wav("d:/redawn/assets/audio/rings/morning_chime.wav", chime)

    # 2. Soft Piano Ring (12s Rhodes major7th chord progression)
    piano = np.zeros(int(SAMPLE_RATE * 12.0), dtype=np.float64)
    chords = [
        (0.0, [261.63, 329.63, 392.00, 493.88], 3.2),
        (3.0, [220.00, 261.63, 329.63, 392.00], 3.2),
        (6.0, [174.61, 220.00, 261.63, 329.63], 3.2),
        (9.0, [196.00, 246.94, 293.66, 349.23], 3.0),
    ]
    for start, notes, d in chords:
        for i, f in enumerate(notes):
            mix_into(piano, warm_note(f, d, amp=0.17), start + i * 0.14)
    save_wav("d:/redawn/assets/audio/rings/soft_piano.wav", piano)

    # 3. Cozy Lo-fi Pad BGM (16s gentle background bed for Morning Briefing ducking)
    bgm = np.zeros(int(SAMPLE_RATE * 16.0), dtype=np.float64)
    bgm_chords = [
        (0.0, [261.63, 329.63, 392.00, 493.88], 4.2),
        (4.0, [220.00, 261.63, 329.63, 392.00], 4.2),
        (8.0, [174.61, 220.00, 261.63, 329.63], 4.2),
        (12.0, [196.00, 246.94, 293.66, 392.00], 4.0),
    ]
    for start, notes, d in bgm_chords:
        mix_into(bgm, soft_pad_chord(notes, d, amp=0.20), start)
        mix_into(bgm, warm_note(notes[2] * 2, 1.8, amp=0.06), start + 0.8)
    save_wav("d:/redawn/assets/audio/bgm/cozy_lofi_pad.wav", bgm)

    # 4. Bubble Pop SFX (0.28s soft cozy pop)
    pop = np.zeros(int(SAMPLE_RATE * 0.28), dtype=np.float64)
    mix_into(pop, warm_note(587.33, 0.14, amp=0.22), 0.0)
    mix_into(pop, warm_note(880.00, 0.18, amp=0.20), 0.06)
    save_wav("d:/redawn/assets/audio/sfx/bubble_pop.wav", pop)

    # 5. Task Done SFX (0.55s gentle celebratory 2-note chime)
    done = np.zeros(int(SAMPLE_RATE * 0.55), dtype=np.float64)
    mix_into(done, warm_note(523.25, 0.25, amp=0.24), 0.0)
    mix_into(done, warm_note(783.99, 0.42, amp=0.26), 0.11)
    save_wav("d:/redawn/assets/audio/sfx/task_done.wav", done)
    print("Generated all 5 cozy WAV assets successfully.")


if __name__ == "__main__":
    main()
