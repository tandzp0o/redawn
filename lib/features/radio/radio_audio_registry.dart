import 'dart:convert';
import 'package:flutter/services.dart';

class RadioSubtitleCue {
  const RadioSubtitleCue({
    required this.startMs,
    required this.endMs,
    required this.text,
  });

  final int startMs;
  final int endMs;
  final String text;

  factory RadioSubtitleCue.fromJson(Map<String, dynamic> json) {
    return RadioSubtitleCue(
      startMs: (json['startMs'] as num?)?.toInt() ?? 0,
      endMs: (json['endMs'] as num?)?.toInt() ?? 0,
      text: json['text']?.toString() ?? '',
    );
  }
}

class RadioEpisodeAudioEntry {
  const RadioEpisodeAudioEntry({
    required this.personaId,
    required this.episodeId,
    required this.asset,
    required this.durationMs,
    required this.voiceName,
    required this.title,
    required this.subtitle,
    required this.cues,
  });

  final String personaId;
  final String episodeId;
  final String asset;
  final int durationMs;
  final String voiceName;
  final String title;
  final String subtitle;
  final List<RadioSubtitleCue> cues;

  int cueIndexAt(int positionMs) {
    if (cues.isEmpty) return 0;
    for (var i = 0; i < cues.length; i++) {
      if (positionMs < cues[i].endMs) return i;
    }
    return cues.length - 1;
  }

  factory RadioEpisodeAudioEntry.fromJson({
    required String personaId,
    required String episodeId,
    required Map<String, dynamic> json,
  }) {
    final rawCues = (json['cues'] as List<dynamic>?) ?? const [];
    return RadioEpisodeAudioEntry(
      personaId: personaId,
      episodeId: episodeId,
      asset: json['asset']?.toString() ?? '',
      durationMs: (json['durationMs'] as num?)?.toInt() ?? 0,
      voiceName: json['voiceName']?.toString() ?? '',
      title: json['title']?.toString() ?? '',
      subtitle: json['subtitle']?.toString() ?? '',
      cues: rawCues
          .whereType<Map>()
          .map((e) => RadioSubtitleCue.fromJson(Map<String, dynamic>.from(e)))
          .toList(),
    );
  }
}

/// Loads `assets/audio/voices/radio/radio_manifest.json` once and resolves
/// continuous 20-28s Studio Radio `.m4a` voiceovers with millisecond-exact
/// subtitle cue timestamps.
class RadioAudioRegistry {
  static const String manifestPath =
      'assets/audio/voices/radio/radio_manifest.json';

  bool _loaded = false;
  final Map<String, Map<String, RadioEpisodeAudioEntry>> _byPersona = {};

  bool get isLoaded => _loaded;
  int get totalEpisodes =>
      _byPersona.values.fold<int>(0, (sum, m) => sum + m.length);

  Future<void> ensureLoaded() async {
    if (_loaded) return;
    try {
      final raw = await rootBundle.loadString(manifestPath);
      loadFromJsonString(raw);
    } catch (_) {
      _loaded = true;
    }
  }

  void loadFromJsonString(String rawJson) {
    _byPersona.clear();
    try {
      final decoded = jsonDecode(rawJson) as Map<String, dynamic>;
      final eps = decoded['episodes'];
      if (eps is Map) {
        eps.forEach((personaId, epMap) {
          if (epMap is Map) {
            final inner = <String, RadioEpisodeAudioEntry>{};
            epMap.forEach((epId, entryJson) {
              if (entryJson is Map) {
                inner[epId.toString()] = RadioEpisodeAudioEntry.fromJson(
                  personaId: personaId.toString(),
                  episodeId: epId.toString(),
                  json: Map<String, dynamic>.from(entryJson),
                );
              }
            });
            _byPersona[personaId.toString()] = inner;
          }
        });
      }
    } catch (_) {}
    _loaded = true;
  }

  /// Resolves the exact pre-rendered continuous Radio broadcast for
  /// `[studioPersonaId, episodeId]`. When [allowPersonaFallback] is `false`
  /// (strict voice lock), returns `null` rather than playing another speaker.
  RadioEpisodeAudioEntry? findEpisode({
    required String? studioPersonaId,
    required String episodeId,
    bool allowPersonaFallback = false,
  }) {
    if (studioPersonaId != null) {
      final entry = _byPersona[studioPersonaId]?[episodeId];
      if (entry != null && entry.asset.isNotEmpty) return entry;
    }
    if (allowPersonaFallback) {
      for (final map in _byPersona.values) {
        final e = map[episodeId];
        if (e != null && e.asset.isNotEmpty) return e;
      }
    }
    return null;
  }

  Set<String> get availablePersonaIds => _byPersona.keys.toSet();
}
