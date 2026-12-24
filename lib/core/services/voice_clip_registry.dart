import 'dart:convert';
import 'package:flutter/services.dart';
import 'package:redawn/core/services/voice_catalog.dart';

class VoiceClipEntry {
  const VoiceClipEntry({
    required this.personaId,
    required this.trigger,
    required this.variant,
    required this.voiceName,
    required this.matchKey,
    required this.asset,
    required this.durationMs,
  });

  final String personaId;
  final String trigger;
  final String variant;
  final String voiceName;
  final String matchKey;
  final String asset;
  final int durationMs;

  factory VoiceClipEntry.fromJson(Map<String, dynamic> json) {
    return VoiceClipEntry(
      personaId: json['personaId'] as String? ?? '',
      trigger: json['trigger'] as String? ?? '',
      variant: json['variant'] as String? ?? 'default',
      voiceName: json['voiceName'] as String? ?? '',
      matchKey: json['matchKey'] as String? ?? '',
      asset: json['asset'] as String? ?? '',
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
    );
  }
}

class PersonaVoiceMeta {
  const PersonaVoiceMeta({
    required this.personaId,
    required this.studioVoiceName,
    required this.studioAccent,
    required this.onnxPackId,
    required this.shortLabel,
  });

  final String personaId;
  final String studioVoiceName;
  final String studioAccent;
  final String onnxPackId;
  final String shortLabel;
}

const Map<String, PersonaVoiceMeta> kPersonaVoiceMetadata = {
  'gentle_female': PersonaVoiceMeta(
    personaId: 'gentle_female',
    studioVoiceName: 'Ngọc Huyền',
    studioAccent: 'Nữ · Bắc · Ấm áp',
    onnxPackId: 'altotram',
    shortLabel: 'Ngọc Huyền (ấm) + Altotram',
  ),
  'cheerful_female': PersonaVoiceMeta(
    personaId: 'cheerful_female',
    studioVoiceName: 'Trúc Ly',
    studioAccent: 'Nữ · Bắc · Tươi sáng',
    onnxPackId: 'vais1000_int8',
    shortLabel: 'Trúc Ly (sáng) + VAIS',
  ),
  'attentive_butler': PersonaVoiceMeta(
    personaId: 'attentive_butler',
    studioVoiceName: 'Thiện Minh',
    studioAccent: 'Nam · Bắc · Điềm đạm',
    onnxPackId: 'diemdam',
    shortLabel: 'Thiện Minh (nam) + Điềm Đạm',
  ),
  'cold_ceo_male': PersonaVoiceMeta(
    personaId: 'cold_ceo_male',
    studioVoiceName: 'Đức Trí',
    studioAccent: 'Nam · Nam · Trầm sâu',
    onnxPackId: 'tramvang',
    shortLabel: 'Đức Trí (trầm) + Trầm Vang',
  ),
  'mochi_cat': PersonaVoiceMeta(
    personaId: 'mochi_cat',
    studioVoiceName: 'Mỹ Duyên',
    studioAccent: 'Nữ · Nam · Dễ thương + Meow SFX',
    onnxPackId: 'vais1000_int8',
    shortLabel: 'Mỹ Duyên + Meow SFX',
  ),
  'cozy_senior': PersonaVoiceMeta(
    personaId: 'cozy_senior',
    studioVoiceName: 'Hải Đăng',
    studioAccent: 'Nam · Bắc · Ôn nhu ấm áp',
    onnxPackId: 'diemdam',
    shortLabel: 'Hải Đăng (nam) + Điềm Đạm',
  ),
  'sunny_junior': PersonaVoiceMeta(
    personaId: 'sunny_junior',
    studioVoiceName: 'Quang Sơn',
    studioAccent: 'Nam · Trung · Năng động gần gũi',
    onnxPackId: 'diemdam',
    shortLabel: 'Quang Sơn (trung) + Điềm Đạm',
  ),
  'book_girl': PersonaVoiceMeta(
    personaId: 'book_girl',
    studioVoiceName: 'Ngọc Trân',
    studioAccent: 'Nữ · Trung · Dịu dàng sâu lắng',
    onnxPackId: 'altotram',
    shortLabel: 'Ngọc Trân (dịu) + Altotram',
  ),
  'tea_maid': PersonaVoiceMeta(
    personaId: 'tea_maid',
    studioVoiceName: 'Thục Đoan',
    studioAccent: 'Nữ · Nam · Kể chuyện êm ái',
    onnxPackId: 'vais1000_int8',
    shortLabel: 'Thục Đoan (nam) + VAIS',
  ),
};

class VoxCpmPreviewEntry {
  const VoxCpmPreviewEntry({
    required this.id,
    required this.label,
    required this.description,
    required this.asset,
    required this.durationSec,
  });

  final String id;
  final String label;
  final String description;
  final String asset;
  final double durationSec;
}

/// 12 audition clips designed with `openbmb/VoxCPM2` (Apache-2.0, 48 kHz,
/// native Vietnamese Voice Design) so users can compare directly in-app and
/// pick a favorite cute/petite empathetic voice to turn into a full persona pack.
const List<VoxCpmPreviewEntry> kVoxCpmPreviewSamples = [
  VoxCpmPreviewEntry(
    id: '01_t1',
    label: '01 · Nhỏ nhắn #1',
    description: 'Nữ nhỏ nhắn, dịu ngọt, chậm rãi (11.0s)',
    asset: 'assets/audio/voices/voxcpm2_samples/01_soft_cute_neutral_take1.m4a',
    durationSec: 11.04,
  ),
  VoxCpmPreviewEntry(
    id: '01_t2',
    label: '01 · Nhỏ nhắn #2',
    description: 'Nữ nhỏ nhắn, dịu ngọt, gọn nhịp (8.8s)',
    asset: 'assets/audio/voices/voxcpm2_samples/01_soft_cute_neutral_take2.m4a',
    durationSec: 8.80,
  ),
  VoxCpmPreviewEntry(
    id: '02_t1',
    label: '02 · Ngọt Đông Á #1',
    description: 'Nhỏ nhắn ngọt ngào, hơi airy (9.0s)',
    asset: 'assets/audio/voices/voxcpm2_samples/02_sweet_bright_douyin_take1.m4a',
    durationSec: 8.96,
  ),
  VoxCpmPreviewEntry(
    id: '02_t2',
    label: '02 · Ngọt Đông Á #2',
    description: 'Nhỏ nhắn ngọt ngào, hơi airy (9.0s)',
    asset: 'assets/audio/voices/voxcpm2_samples/02_sweet_bright_douyin_take2.m4a',
    durationSec: 8.96,
  ),
  VoxCpmPreviewEntry(
    id: '03_t1',
    label: '03 · Nam ngọt #1',
    description: 'Miền Nam nhẹ nhàng, chậm & thấu cảm (12.5s)',
    asset: 'assets/audio/voices/voxcpm2_samples/03_gentle_southern_sweet_take1.m4a',
    durationSec: 12.48,
  ),
  VoxCpmPreviewEntry(
    id: '03_t2',
    label: '03 · Nam ngọt #2',
    description: 'Miền Nam nhẹ nhàng, nhịp vừa (8.3s)',
    asset: 'assets/audio/voices/voxcpm2_samples/03_gentle_southern_sweet_take2.m4a',
    durationSec: 8.32,
  ),
  VoxCpmPreviewEntry(
    id: '04_t1',
    label: '04 · Bắc dịu #1',
    description: 'Miền Bắc chuẩn, nhỏ nhắn chậm rãi (10.6s)',
    asset: 'assets/audio/voices/voxcpm2_samples/04_gentle_northern_cute_take1.m4a',
    durationSec: 10.56,
  ),
  VoxCpmPreviewEntry(
    id: '04_t2',
    label: '04 · Bắc dịu #2',
    description: 'Miền Bắc chuẩn, dịu ngọt tự nhiên (9.0s)',
    asset: 'assets/audio/voices/voxcpm2_samples/04_gentle_northern_cute_take2.m4a',
    durationSec: 8.96,
  ),
  VoxCpmPreviewEntry(
    id: '05_t1',
    label: '05 · Ấm gần gũi #1',
    description: 'Êm dịu buổi sáng, mềm mại (9.1s)',
    asset: 'assets/audio/voices/voxcpm2_samples/05_cozy_intimate_slow_take1.m4a',
    durationSec: 9.12,
  ),
  VoxCpmPreviewEntry(
    id: '05_t2',
    label: '05 · Ấm gần gũi #2',
    description: 'Êm dịu buổi sáng, chậm & sâu lắng (12.0s)',
    asset: 'assets/audio/voices/voxcpm2_samples/05_cozy_intimate_slow_take2.m4a',
    durationSec: 12.00,
  ),
  VoxCpmPreviewEntry(
    id: '06_t1',
    label: '06 · Tinh nghịch #1',
    description: 'Dễ thương hoạt bát, biểu cảm (8.5s)',
    asset: 'assets/audio/voices/voxcpm2_samples/06_playful_adorable_take1.m4a',
    durationSec: 8.48,
  ),
  VoxCpmPreviewEntry(
    id: '06_t2',
    label: '06 · Tinh nghịch #2',
    description: 'Dễ thương hoạt bát, nhịp dịu (9.0s)',
    asset: 'assets/audio/voices/voxcpm2_samples/06_playful_adorable_take2.m4a',
    durationSec: 8.96,
  ),
];

/// Registry mapping `(personaId, normalized exact text)` to bundled studio-quality
/// offline voice clips generated with VieNeu-TTS v3 Turbo (Apache-2.0).
class VoiceClipRegistry {
  static const String manifestAssetPath = 'assets/audio/voices/manifest.json';
  static const String lipSyncAssetPath = 'assets/audio/voices/lip_sync.json';

  final Map<String, VoiceClipEntry> _exactIndex = {};
  final Map<String, List<VoiceClipEntry>> _byPersona = {};
  final Map<String, String> _lipSyncEnvelopes = {};
  final Map<String, int> _rotationCursor = {};
  int _lipSyncFrameMs = 33;
  Future<void>? _loadFuture;
  bool _loaded = false;

  bool get isLoaded => _loaded;
  int get clipCount => _exactIndex.length;
  int get lipSyncFrameMs => _lipSyncFrameMs;
  int get lipSyncCount => _lipSyncEnvelopes.length;

  /// Returns compact `'0123...'` 30fps viseme envelope string for a bundled `.m4a` asset.
  String envelopeForAsset(String assetPath) =>
      _lipSyncEnvelopes[assetPath] ?? '';

  /// Must stay 1:1 with `normalize_match_key` in `tools/generate_voices/generate_redawn_voices.py`.
  static String normalizeKey(String text) {
    return text
        .toLowerCase()
        .trim()
        .replaceAll(RegExp('[~`*_#<>\\[\\]{}|\\\\…"“”\'‘’]'), ' ')
        .replaceAll(RegExp(r'[.,!?;:—\-–]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
  }

  /// Subtle cat SFX cue paired with Mèo Mochi Hoàng Thượng lines.
  static String? catSfxCueForText({
    required String personaId,
    required String text,
  }) {
    if (personaId != 'mochi_cat') return null;
    final lower = text.toLowerCase().trimLeft();
    if (lower.startsWith('meo')) {
      return 'assets/audio/sfx/cat_meow.wav';
    }
    if (lower.startsWith('grừ') || lower.contains('rừ rừ')) {
      return 'assets/audio/sfx/cat_purr.wav';
    }
    return null;
  }

  static PersonaVoiceMeta metaForPersona(String personaId) {
    return kPersonaVoiceMetadata[personaId] ??
        kPersonaVoiceMetadata['gentle_female']!;
  }

  Future<void> ensureLoaded() {
    if (_loaded) return Future.value();
    return _loadFuture ??= _loadManifest();
  }

  Future<void> _loadManifest() async {
    try {
      final raw = await rootBundle.loadString(manifestAssetPath);
      final decoded = jsonDecode(raw) as Map<String, dynamic>;
      loadFromDecodedManifest(decoded);
    } catch (_) {
      _loaded = true;
    }
    try {
      final lipRaw = await rootBundle.loadString(lipSyncAssetPath);
      final lipDecoded = jsonDecode(lipRaw) as Map<String, dynamic>;
      loadLipSyncFromDecoded(lipDecoded);
    } catch (_) {}
    _loadFuture = null;
  }

  void loadLipSyncFromDecoded(Map<String, dynamic> decoded) {
    _lipSyncEnvelopes.clear();
    _lipSyncFrameMs = (decoded['frameMs'] as num?)?.toInt() ?? 33;
    final map = decoded['envelopes'];
    if (map is Map) {
      map.forEach((k, v) {
        if (k is String && v is String && v.isNotEmpty) {
          _lipSyncEnvelopes[k] = v;
        }
      });
    }
  }

  void loadFromDecodedManifest(Map<String, dynamic> decoded) {
    _exactIndex.clear();
    _byPersona.clear();
    final clips = decoded['clips'] as List<dynamic>? ?? const [];
    for (final item in clips) {
      if (item is! Map) continue;
      final entry = VoiceClipEntry.fromJson(Map<String, dynamic>.from(item));
      if (entry.personaId.isEmpty || entry.matchKey.isEmpty || entry.asset.isEmpty) {
        continue;
      }
      final key = '${entry.personaId}::${entry.matchKey}';
      _exactIndex[key] = entry;
      _byPersona.putIfAbsent(entry.personaId, () => []).add(entry);
    }
    _loaded = true;
  }

  /// Finds an exact matching studio voice clip for the spoken text & persona.
  /// Returns null when the line has dynamic numbers/custom pronouns so Layer 2
  /// (`sherpa_onnx` / system TTS) reads it accurately instead.
  String? findClipAsset({
    required String personaId,
    required String text,
  }) {
    final key = '$personaId::${normalizeKey(text)}';
    return _exactIndex[key]?.asset;
  }

  /// Returns a signature sample clip (morning greeting or tap line) for 1-tap preview.
  VoiceClipEntry? sampleClipForPersona(String personaId) {
    final list = _byPersona[personaId];
    if (list == null || list.isEmpty) return null;
    for (final pref in const ['morning_greeting', 'tap_random', 'closing']) {
      for (final e in list) {
        if (e.trigger == pref && e.variant != 'co_chu') return e;
      }
    }
    return list.first;
  }

  /// Resolves a trigger-matched Studio clip strictly for [studioPersonaId]
  /// so a locked voice can speak in the exact same timbre even when the exact
  /// line text was dynamic or originally phrased for another persona.
  VoiceClipEntry? findTriggerClipForStudioPersona({
    required String studioPersonaId,
    required String triggerReason,
    String? preferredVariant,
  }) {
    final list = _byPersona[studioPersonaId];
    if (list == null || list.isEmpty) return null;
    final candidates = list.where((e) => e.trigger == triggerReason).toList();
    if (candidates.isNotEmpty) {
      List<VoiceClipEntry> pool = const [];
      if (preferredVariant != null) {
        pool = candidates.where((e) => e.variant == preferredVariant).toList();
      }
      if (pool.isEmpty) {
        pool = candidates.where((e) => e.variant != 'co_chu').toList();
      }
      if (pool.isEmpty) {
        pool = candidates;
      }
      final cursorKey =
          '$studioPersonaId::$triggerReason::${preferredVariant ?? "default"}';
      final idx = _rotationCursor[cursorKey] ?? 0;
      _rotationCursor[cursorKey] = (idx + 1) % pool.length;
      return pool[idx % pool.length];
    }
    return sampleClipForPersona(studioPersonaId);
  }

  /// Resolves the preview audio asset path for any [VoiceProfile] in the catalog.
  String? sampleAssetForVoice(VoiceProfile voice) {
    if (voice.previewAssetPath != null && voice.previewAssetPath!.isNotEmpty) {
      return voice.previewAssetPath;
    }
    if (voice.studioPersonaId != null) {
      return sampleClipForPersona(voice.studioPersonaId!)?.asset;
    }
    return null;
  }

  /// Deterministically resolves a single bundled `.m4a` asset strictly matching
  /// [voice] so a character locked to a Studio/VoxCPM2 voice NEVER switches to
  /// a second speaker or robotic TTS.
  String? findClipForVoice(
    VoiceProfile voice, {
    required String text,
    required String triggerReason,
    String? preferredVariant,
    bool allowTriggerFallback = true,
  }) {
    if (voice.studioPersonaId != null) {
      final exact = findClipAsset(
        personaId: voice.studioPersonaId!,
        text: text,
      );
      if (exact != null) return exact;
      if (allowTriggerFallback) {
        return findTriggerClipForStudioPersona(
          studioPersonaId: voice.studioPersonaId!,
          triggerReason: triggerReason,
          preferredVariant: preferredVariant,
        )?.asset;
      }
      return null;
    }
    if (voice.isAuditionSampleOnly &&
        voice.previewAssetPath != null &&
        voice.previewAssetPath!.isNotEmpty &&
        allowTriggerFallback) {
      return voice.previewAssetPath;
    }
    return null;
  }

  /// Maps user gender/persona to the preferred pre-rendered Studio clip variant.
  static String preferredVariantFor({
    required String? studioPersonaId,
    required String userGender,
  }) {
    return switch (studioPersonaId) {
      'attentive_butler' =>
        userGender.toLowerCase() == 'female' ? 'co_chu' : 'cau_chu',
      'cold_ceo_male' => 'anh_em',
      'mochi_cat' => 'mochi_sen',
      _ => 'default',
    };
  }

  /// Subtle cat SFX cue when the selected voice enables meow/purr cues.
  static String? catSfxCueForVoice({
    required VoiceProfile voice,
    required String text,
  }) {
    if (!voice.sfxCueOnMeow) return null;
    final lower = text.toLowerCase().trimLeft();
    if (lower.startsWith('meo')) {
      return 'assets/audio/sfx/cat_meow.wav';
    }
    if (lower.startsWith('grừ') || lower.contains('rừ rừ')) {
      return 'assets/audio/sfx/cat_purr.wav';
    }
    return null;
  }
}
