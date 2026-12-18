"""Generate expressive offline Vietnamese voice clips for all 5 ReDawn personas
using open-source VieNeu-TTS v3 Turbo (Apache-2.0, 48 kHz, torch-free ONNX).

Usage (from repo root, inside the D:\\redawn-voice-lab\\venv environment):
    D:\\redawn-voice-lab\\venv\\Scripts\\python.exe tools/generate_voices/generate_redawn_voices.py

Outputs:
    assets/audio/voices/<persona_id>/<clip_id>.m4a  (24 kHz mono, 40 kbps AAC-LC, -16 LUFS)
    assets/audio/voices/manifest.json
    assets/audio/sfx/cat_meow.wav
    assets/audio/sfx/cat_purr.wav
"""

from __future__ import annotations

import json
import os
import re
import subprocess
import time
import unicodedata
import wave
from pathlib import Path

os.environ.setdefault("HF_HOME", r"D:\redawn-voice-lab\hf_cache")

import imageio_ffmpeg
import numpy as np
from vieneu import Vieneu

REPO_ROOT = Path(__file__).resolve().parents[2]
SEED_DART = REPO_ROOT / "lib" / "core" / "data" / "seed_data.dart"
OUT_ROOT = REPO_ROOT / "assets" / "audio" / "voices"
SFX_ROOT = REPO_ROOT / "assets" / "audio" / "sfx"

# Distinct voice casting verified by F0 + IQR + ASR round-trip tests.
PERSONA_VOICES: dict[str, dict] = {
    "gentle_female": {
        "voice": "Ngọc Huyền",
        "accent": "Nữ · Bắc · Tự nhiên ấm áp",
        "variants": [
            {"key": "default", "user": "cậu", "comp": "mình", "greet": "cậu"},
        ],
    },
    "cheerful_female": {
        "voice": "Trúc Ly",
        "accent": "Nữ · Bắc · Tươi sáng hoạt bát",
        "variants": [
            {"key": "default", "user": "cậu", "comp": "tớ", "greet": "cậu"},
        ],
    },
    "attentive_butler": {
        "voice": "Thiện Minh",
        "accent": "Nam · Bắc · Điềm đạm lịch thiệp",
        "variants": [
            {"key": "cau_chu", "user": "Cậu chủ", "comp": "tôi", "greet": "Cậu chủ"},
            {"key": "co_chu", "user": "Cô chủ", "comp": "tôi", "greet": "Cô chủ"},
        ],
    },
    "cold_ceo_male": {
        "voice": "Đức Trí",
        "accent": "Nam · Nam · Trầm sâu khí chất",
        "variants": [
            {"key": "anh_em", "user": "em", "comp": "anh", "greet": "em"},
        ],
    },
    "mochi_cat": {
        "voice": "Mỹ Duyên",
        "accent": "Nữ · Nam · Dễ thương tinh nghịch",
        "variants": [
            {"key": "mochi_sen", "user": "sen", "comp": "Mochi", "greet": "sen"},
        ],
    },
}


def normalize_match_key(text: str) -> str:
    """Must stay 1:1 with VoiceClipRegistry.normalizeKey in Dart."""
    s = unicodedata.normalize("NFC", text).lower().strip()
    s = re.sub(r"[~`*_#<>\[\]{}|\\…\"“”'‘’]", " ", s)
    s = re.sub(r"[.,!?;:—\-–]+", " ", s)
    s = re.sub(r"\s+", " ", s).strip()
    return s


def prepare_tts_text(text: str) -> str:
    """Clean decorative markers so VieNeu-TTS v3 Turbo reads with natural pauses."""
    s = text.replace("~", ".")
    s = s.replace("...", ", ")
    s = s.replace("—", ", ")
    s = s.replace("?!", "!")
    s = s.replace("Morning ", "Chào buổi sáng ")
    s = re.sub(r"\bVIP\b", "vi ai pi", s)
    s = re.sub(r"\bchill\b", "chiu", s, flags=re.IGNORECASE)
    s = re.sub(r"\bmood\b", "mút", s, flags=re.IGNORECASE)
    s = re.sub(r"\bGrừ rừ\b", "Rừ rừ", s, flags=re.IGNORECASE)
    s = re.sub(r"\bDing dong\b", "Đinh đong", s, flags=re.IGNORECASE)
    s = re.sub(r"\bÊy\b", "Ê", s)
    s = re.sub(r"\s+", " ", s).strip()
    return s


def interpolate_dart_template(
    template: str,
    user_pronoun: str,
    companion_pronoun: str,
    greeting_call: str,
) -> str:
    out = (
        template.replace("{greeting_call}", greeting_call)
        .replace("{nickname}", greeting_call)
        .replace("{user_pronoun}", user_pronoun)
        .replace("{companion_pronoun}", companion_pronoun)
    )
    if out:
        out = out[0].upper() + out[1:]
    return out


def parse_builtin_persona_scripts(dart_path: Path) -> dict[str, dict[str, list[str]]]:
    """Extracts static script templates from builtinPersonas in lib/core/data/seed_data.dart."""
    src = dart_path.read_text(encoding="utf-8")
    start = src.index("const List<SeedPersona> builtinPersonas = [")
    end = src.index("const Map<String, List<RoutinePresetBlock>> routinePresets", start)
    block = src[start:end]

    personas: dict[str, dict[str, list[str]]] = {}
    for p_match in re.finditer(r"id:\s*'([a-z_]+)',.*?scripts:\s*\{(.*?)\n\s*\},\s*\),", block, re.S):
        pid = p_match.group(1)
        scripts_body = p_match.group(2)
        scripts: dict[str, list[str]] = {}
        for s_match in re.finditer(r"'([a-z_]+)':\s*\[(.*?)\],", scripts_body, re.S):
            key = s_match.group(1)
            items = re.findall(r"'((?:\\'|[^'])*)'", s_match.group(2))
            scripts[key] = [i.replace(r"\'", "'") for i in items]
        personas[pid] = scripts
    return personas


def encode_m4a_loudnorm(wav_path: Path, m4a_path: Path, ffmpeg_exe: str) -> None:
    m4a_path.parent.mkdir(parents=True, exist_ok=True)
    cmd = [
        ffmpeg_exe,
        "-y",
        "-i", str(wav_path),
        "-af", "highpass=f=70,loudnorm=I=-16:TP=-1.5:LRA=11",
        "-ac", "1",
        "-ar", "24000",
        "-c:a", "aac",
        "-b:a", "36k",
        "-movflags", "+faststart",
        str(m4a_path),
    ]
    proc = subprocess.run(cmd, capture_output=True, text=True)
    if proc.returncode != 0:
        raise RuntimeError(f"ffmpeg failed for {m4a_path}: {proc.stderr[-500:]}")


def generate_cat_sfx() -> None:
    """Synthesizes cozy, soft acoustic cat meow and gentle purr cues for Mèo Mochi."""
    SFX_ROOT.mkdir(parents=True, exist_ok=True)
    sr = 24000

    # Gentle stylized melodic meow (0.52s) — warm filtered harmonics, no harsh beep.
    dur = 0.52
    t = np.linspace(0, dur, int(sr * dur), endpoint=False)
    f0 = np.interp(t, [0.0, 0.14, 0.34, 0.52], [430.0, 690.0, 610.0, 390.0])
    phase = 2 * np.pi * np.cumsum(f0) / sr
    sig = (
        0.52 * np.sin(phase)
        + 0.26 * np.sin(2 * phase + 0.3)
        + 0.12 * np.sin(3 * phase + 0.7)
        + 0.05 * np.sin(4 * phase)
    )
    # Soft formant-like vowel glide ("m-e-o-w") via smooth amplitude shaping.
    env = np.interp(t, [0.0, 0.06, 0.18, 0.38, 0.52], [0.0, 0.65, 1.0, 0.72, 0.0])
    vibrato = 1.0 + 0.06 * np.sin(2 * np.pi * 6.0 * t)
    meow = (sig * env * vibrato * 0.34).astype(np.float32)
    write_wav_16(SFX_ROOT / "cat_meow.wav", meow, sr)

    # Cozy soft purr (0.85s) — low modulated warm rumble.
    dur_p = 0.85
    tp = np.linspace(0, dur_p, int(sr * dur_p), endpoint=False)
    carrier = 0.6 * np.sin(2 * np.pi * 27.0 * tp) + 0.35 * np.sin(2 * np.pi * 54.0 * tp) + 0.2 * np.sin(2 * np.pi * 81.0 * tp)
    rng = np.random.default_rng(42)
    noise = rng.normal(0, 0.08, size=tp.shape)
    # Simple moving-average lowpass on breathy texture
    kernel = np.ones(45) / 45.0
    soft_noise = np.convolve(noise, kernel, mode="same")
    am = 0.55 + 0.45 * np.sin(2 * np.pi * 24.0 * tp)
    env_p = np.interp(tp, [0.0, 0.16, 0.62, 0.85], [0.0, 1.0, 0.9, 0.0])
    purr = ((carrier * am + soft_noise * am) * env_p * 0.30).astype(np.float32)
    write_wav_16(SFX_ROOT / "cat_purr.wav", purr, sr)


def write_wav_16(path: Path, samples: np.ndarray, sr: int) -> None:
    clipped = np.clip(samples, -0.98, 0.98)
    pcm = (clipped * 32767.0).astype(np.int16)
    with wave.open(str(path), "wb") as wf:
        wf.setnchannels(1)
        wf.setsampwidth(2)
        wf.setframerate(sr)
        wf.writeframes(pcm.tobytes())


def main() -> None:
    ffmpeg_exe = imageio_ffmpeg.get_ffmpeg_exe()
    personas_scripts = parse_builtin_persona_scripts(SEED_DART)
    print(f"Parsed {len(personas_scripts)} personas from seed_data.dart")

    generate_cat_sfx()
    print("Generated assets/audio/sfx/cat_meow.wav & cat_purr.wav")

    print("Loading VieNeu-TTS v3 Turbo...")
    t_start = time.time()
    tts = Vieneu(mode="v3turbo")
    print(f"Loaded in {time.time() - t_start:.1f}s (sr={tts.sample_rate})")

    tmp_wav = Path(r"D:\redawn-voice-lab\tmp_encode.wav")
    tmp_wav.parent.mkdir(parents=True, exist_ok=True)
    OUT_ROOT.mkdir(parents=True, exist_ok=True)

    manifest_entries: list[dict] = []
    total_bytes = 0
    total_dur = 0.0

    for pid, cfg in PERSONA_VOICES.items():
        scripts = personas_scripts.get(pid, {})
        voice_name = cfg["voice"]
        voice = tts.get_preset_voice(voice_name)
        print(f"\n=== Persona: {pid} -> {voice_name} ({cfg['accent']}) ===")

        for variant in cfg["variants"]:
            vkey = variant["key"]
            for trigger_key, lines in scripts.items():
                for idx, raw_tpl in enumerate(lines):
                    # Skip lines containing dynamic numeric counts; Layer 2 handles them accurately.
                    if "{pending_count}" in raw_tpl or "{completed_count}" in raw_tpl:
                        continue
                    # For non-default butler variant (co_chu), keep core triggers to stay super compact.
                    if vkey == "co_chu" and trigger_key not in {
                        "morning_greeting",
                        "closing",
                        "tap_random",
                        "morning_snooze_drift",
                        "late_night_overtime",
                        "heavy_task_completed",
                        "manual_mood_low",
                        "manual_mood_overwhelmed",
                        "manual_mood_energized",
                        "focus_done",
                    }:
                        continue

                    rendered = interpolate_dart_template(
                        raw_tpl,
                        user_pronoun=variant["user"],
                        companion_pronoun=variant["comp"],
                        greeting_call=variant["greet"],
                    )
                    tts_text = prepare_tts_text(rendered)
                    clip_name = f"{trigger_key}_{vkey}_{idx}.m4a"
                    m4a_path = OUT_ROOT / pid / clip_name

                    if not m4a_path.exists():
                        t0 = time.time()
                        audio = tts.infer(tts_text, voice=voice)
                        arr = np.asarray(audio, dtype=np.float32)
                        dur = len(arr) / tts.sample_rate
                        tts.save(audio, str(tmp_wav))
                        encode_m4a_loudnorm(tmp_wav, m4a_path, ffmpeg_exe)
                        sz = m4a_path.stat().st_size
                        total_bytes += sz
                        total_dur += dur
                        print(f"  [{clip_name}] {dur:.2f}s -> {sz/1024:.1f}KB ({time.time()-t0:.1f}s) | {rendered}")
                    else:
                        sz = m4a_path.stat().st_size
                        total_bytes += sz
                        dur = 0.0

                    manifest_entries.append({
                        "personaId": pid,
                        "trigger": trigger_key,
                        "variant": vkey,
                        "voiceName": voice_name,
                        "matchKey": normalize_match_key(rendered),
                        "asset": f"assets/audio/voices/{pid}/{clip_name}",
                        "durationMs": int(round(dur * 1000)) if dur > 0 else 0,
                    })

    if tmp_wav.exists():
        tmp_wav.unlink()

    manifest = {
        "engine": "VieNeu-TTS-v3-Turbo (Apache-2.0)",
        "generatedAt": time.strftime("%Y-%m-%d"),
        "personas": {
            pid: {"voiceName": cfg["voice"], "accent": cfg["accent"]}
            for pid, cfg in PERSONA_VOICES.items()
        },
        "clips": manifest_entries,
    }
    manifest_path = OUT_ROOT / "manifest.json"
    manifest_path.write_text(
        json.dumps(manifest, ensure_ascii=False, indent=2),
        encoding="utf-8",
    )
    print(f"\nDONE! {len(manifest_entries)} clips, total audio={total_dur:.1f}s, total size={total_bytes/1024/1024:.2f} MB")


if __name__ == "__main__":
    main()
