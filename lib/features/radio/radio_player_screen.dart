import 'dart:async';
import 'dart:io';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path/path.dart' as p;
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/services/media_storage.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/services/voice_clip_registry.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';
import 'package:redawn/features/radio/radio_catalog.dart';

/// Đài phát thanh ReDawn (15–30s): ấm áp, nhạc nền stereo êm dịu (4 bản
/// offline + chọn nhạc riêng từ máy) kết hợp Pet 60fps & phụ đề phát sáng
/// theo nhịp (lấy cảm hứng từ đài phát thanh động lực hằng ngày).
class RadioPlayerScreen extends ConsumerStatefulWidget {
  const RadioPlayerScreen({
    super.key,
    this.initialEpisodeId,
    this.autoPlay = true,
  });

  final String? initialEpisodeId;
  final bool autoPlay;

  @override
  ConsumerState<RadioPlayerScreen> createState() => _RadioPlayerScreenState();
}

class _RadioPlayerScreenState extends ConsumerState<RadioPlayerScreen> {
  late String _selectedEpisodeId;
  int _activeLineIndex = 0;
  double _progress = 0.0;
  bool _isPlaying = false;
  late AudioAgentService _audio;

  @override
  void initState() {
    super.initState();
    _selectedEpisodeId =
        widget.initialEpisodeId ?? recommendedRadioEpisodeId(DateTime.now());
    _audio = ref.read(audioAgentProvider);
    if (widget.autoPlay) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(_startEpisode());
      });
    }
  }

  @override
  void dispose() {
    unawaited(_audio.stopAll());
    super.dispose();
  }

  RadioEpisode _buildCurrentEpisode(UserProfile profile, int pendingCount) {
    final addr = profile.useCustomPronouns
        ? PersonaAddressing(
            userPronoun: profile.userPronoun,
            companionPronoun: profile.companionPronoun,
            greetingCall: profile.nickname,
            shortTag: '',
          )
        : resolvePersonaAddressing(
            personaId: profile.activePersonaId,
            userGender: profile.userGender,
            userAge: profile.userAge,
            nickname: profile.nickname,
          );
    return renderRadioEpisode(
      episodeId: _selectedEpisodeId,
      personaId: profile.activePersonaId,
      addr: addr,
      now: DateTime.now(),
      pendingCount: pendingCount,
    );
  }

  Future<void> _startEpisode() async {
    final profile = ref.read(userProfileProvider).asData?.value;
    if (profile == null) return;
    final todos = ref.read(todosProvider).asData?.value ?? const <Todo>[];
    final pendingCount = todos.where((t) => !t.isCompleted).length;
    final episode = _buildCurrentEpisode(profile, pendingCount);
    final voice = ref.read(activeVoiceProfileProvider);
    final custom = ref.read(activePetCustomizationProvider);
    final bgm = radioBgmById(profile.radioBgmId);
    final variant = VoiceClipRegistry.preferredVariantFor(
      studioPersonaId: voice.studioPersonaId,
      userGender: profile.userGender,
    );
    final soundEnabled = profile.outputMode != 'text_only';

    setState(() {
      _isPlaying = true;
      _activeLineIndex = 0;
      _progress = 0.02;
    });

    await _audio.playRadioEpisode(
      episode: episode,
      personaId: profile.activePersonaId,
      voiceProfile: voice,
      strictVoiceLock: custom.strictVoiceLock,
      soundEnabled: soundEnabled,
      bgmAssetPath: bgm.assetPath,
      customBgmPath: profile.customBgmPath,
      bgmVolume: profile.radioBgmVolume,
      preferredVariant: variant,
      onProgress: (lineIdx, frac) {
        if (!mounted) return;
        setState(() {
          _activeLineIndex = lineIdx;
          _progress = frac;
        });
      },
      onCompleted: () {
        if (!mounted) return;
        setState(() => _isPlaying = false);
      },
    );
  }

  Future<void> _stopEpisode() async {
    await _audio.stopAll();
    if (mounted) {
      setState(() => _isPlaying = false);
    }
  }

  Future<void> _pickCustomBgmFile() async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.audio,
      );
      final rawPath = files.isNotEmpty ? files.first.path : null;
      if (rawPath == null || rawPath.isEmpty) return;

      final savedPath = await persistPickedAudio(rawPath, subfolder: 'radio_bgm');
      await ref
          .read(companionOrchestratorProvider)
          .saveRadioBgmSettings(customBgmPath: savedPath);

      if (_isPlaying) {
        final vol =
            ref.read(userProfileProvider).asData?.value.radioBgmVolume ?? 0.24;
        await _audio.startRadioBgm(
          assetPath: kBuiltinRadioBgmTracks.first.assetPath,
          customFilePath: savedPath,
          volume: vol,
        );
      }

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Đã chọn nhạc nền riêng: ${p.basename(rawPath)}'),
          ),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không chọn được file nhạc: $e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final themeCfg = ref.watch(activeThemeConfigProvider);
    final profile = ref.watch(userProfileProvider).asData?.value;
    final todos = ref.watch(todosProvider).asData?.value ?? const <Todo>[];
    final pets = ref.watch(petsProvider).asData?.value ?? const <InstalledPet>[];
    final voice = ref.watch(activeVoiceProfileProvider);
    final activeCustom = ref.watch(activePetCustomizationProvider);

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pendingCount = todos.where((e) => !e.isCompleted).length;
    final episode = _buildCurrentEpisode(profile, pendingCount);
    final activePet = pets.where((e) => e.id == profile.activePetId).firstOrNull;
    final sprites = CompanionOrchestrator.resolvePetSpritesSync(activePet);
    final activePetName =
        activeCustom.customDisplayName?.trim().isNotEmpty == true
            ? activeCustom.customDisplayName!.trim()
            : (activePet?.name ?? 'Linh');

    final customPath = profile.customBgmPath;
    final hasCustomBgm = customPath != null &&
        customPath.trim().isNotEmpty &&
        File(customPath).existsSync();

    final safeLineIdx = _activeLineIndex.clamp(
      0,
      episode.lines.isEmpty ? 0 : episode.lines.length - 1,
    );
    final activeLineText =
        episode.lines.isNotEmpty ? episode.lines[safeLineIdx] : '';

    return LiquidGlassBackdrop(
      isDark: themeCfg.isDark,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          backgroundColor: Colors.transparent,
          elevation: 0,
          title: Row(
            children: [
              const Icon(Icons.radio_rounded, size: 20),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  'Đài phát thanh ReDawn',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: t.displayFontFamily,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Center(
                child: GlassPillBadge(
                  tintColor: t.primary.withValues(alpha: 0.16),
                  child: Text(
                    episode.dateTag,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w700,
                      color: t.primary,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
        body: SafeArea(
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 740),
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 28),
                children: [
                  // Radio Stage Card (inspired by daily morning radio broadcasts)
                  GlassBubbleSurface(
                    enableBlur: true,
                    blurSigma: 22,
                    borderRadius: 30,
                    highlighted: _isPlaying,
                    padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            GlassPillBadge(
                              tintColor: _isPlaying
                                  ? t.primary.withValues(alpha: 0.18)
                                  : t.surfaceVariant.withValues(alpha: 0.65),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    _isPlaying
                                        ? Icons.graphic_eq_rounded
                                        : Icons.podcasts_rounded,
                                    size: 14,
                                    color: _isPlaying ? t.primary : t.textSecondary,
                                  ),
                                  const SizedBox(width: 5),
                                  Text(
                                    _isPlaying
                                        ? 'Đang phát sóng · ~${episode.approxSeconds}s'
                                        : 'Sẵn sàng · ~${episode.approxSeconds}s',
                                    style: TextStyle(
                                      fontSize: 11.5,
                                      fontWeight: FontWeight.w700,
                                      color: _isPlaying
                                          ? t.primary
                                          : t.textSecondary,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const Spacer(),
                            Flexible(
                              child: Text(
                                '$activePetName · ${voice.shortName}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  fontWeight: FontWeight.w600,
                                  color: t.textSecondary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Text(
                          episode.title,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontFamily: t.displayFontFamily,
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                            color: t.textPrimary,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          episode.subtitle,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 12.2,
                            color: t.textSecondary,
                          ),
                        ),
                        const SizedBox(height: 14),
                        // 60fps Animated Google Flow Pet
                        ValueListenableBuilder<LipSyncSnapshot>(
                          valueListenable: _audio.lipSyncNotifier,
                          builder: (context, lipSync, _) {
                            return PetCharacterView(
                              imagePath: activePet != null
                                  ? CompanionOrchestrator.resolvePetImagePathSync(
                                      petRow: activePet,
                                      expression: 'idle',
                                    )
                                  : 'assets/pets/gentle_female/idle.png',
                              talkSmallImagePath: activePet?.isCustom == true
                                  ? null
                                  : sprites['talk_small'],
                              talkMidImagePath: activePet?.isCustom == true
                                  ? null
                                  : sprites['talk_mid'],
                              talkImagePath: activePet?.isCustom == true
                                  ? null
                                  : sprites['talk'],
                              blinkImagePath: activePet?.isCustom == true
                                  ? null
                                  : sprites['blink'],
                              waveImagePath: activePet?.isCustom == true
                                  ? null
                                  : sprites['wave'],
                              winkImagePath: activePet?.isCustom == true
                                  ? null
                                  : sprites['wink'],
                              lipSyncEnvelope: lipSync.envelope,
                              lipSyncFrameMs: lipSync.frameMs,
                              lipSyncStartedAtMs: lipSync.startedAtEpochMs,
                              isCustomFile: activePet?.isCustom ?? false,
                              size: 158,
                              isSpeaking: lipSync.isSpeaking,
                              animationStyle: activeCustom.animationStyle ??
                                  defaultAnimationStyleForPet(
                                    profile.activePetId,
                                  ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        // Glowing Animated Subtitle Stage (like Download.mp4)
                        Container(
                          width: double.infinity,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                          decoration: BoxDecoration(
                            color: t.primary.withValues(alpha: 0.08),
                            borderRadius: BorderRadius.circular(22),
                            border: Border.all(
                              color: t.primary.withValues(alpha: 0.24),
                            ),
                          ),
                          child: Column(
                            children: [
                              AnimatedSwitcher(
                                duration: const Duration(milliseconds: 360),
                                child: Text(
                                  activeLineText,
                                  key: ValueKey('${episode.id}_$safeLineIdx'),
                                  textAlign: TextAlign.center,
                                  style: TextStyle(
                                    fontFamily: t.bubbleFontFamily,
                                    fontSize: 18.5,
                                    height: 1.45,
                                    fontWeight: FontWeight.w600,
                                    color: t.textPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(height: 10),
                              // Beat indicator dots
                              Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: List.generate(
                                  episode.lines.length,
                                  (i) => AnimatedContainer(
                                    duration: const Duration(milliseconds: 240),
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 3,
                                    ),
                                    height: 6,
                                    width: i == safeLineIdx ? 22 : 6,
                                    decoration: BoxDecoration(
                                      color: i == safeLineIdx
                                          ? t.primary
                                          : t.textSecondary.withValues(
                                              alpha: 0.28,
                                            ),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 14),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(99),
                          child: LinearProgressIndicator(
                            value: _progress.clamp(0.0, 1.0),
                            minHeight: 6,
                            backgroundColor:
                                t.textSecondary.withValues(alpha: 0.14),
                            valueColor: AlwaysStoppedAnimation(t.primary),
                          ),
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FilledButton.icon(
                              onPressed:
                                  _isPlaying ? _stopEpisode : _startEpisode,
                              icon: Icon(
                                _isPlaying
                                    ? Icons.stop_rounded
                                    : Icons.play_arrow_rounded,
                              ),
                              label: Text(
                                _isPlaying ? 'Dừng phát sóng' : 'Phát số Đài này',
                              ),
                            ),
                            const SizedBox(width: 10),
                            OutlinedButton.icon(
                              onPressed: _startEpisode,
                              icon: const Icon(Icons.replay_rounded, size: 18),
                              label: const Text('Nghe lại'),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 18),

                  // 8 Radio Episodes Selector
                  Text(
                    'Chọn chủ đề Đài phát thanh',
                    style: TextStyle(
                      fontFamily: t.displayFontFamily,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                      color: t.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: kRadioEpisodeSpecs.map((spec) {
                      final selected = spec.id == _selectedEpisodeId;
                      return ChoiceChip(
                        selected: selected,
                        label: Text('${spec.title} (${spec.approxSeconds}s)'),
                        onSelected: (_) {
                          setState(() {
                            _selectedEpisodeId = spec.id;
                            _activeLineIndex = 0;
                            _progress = 0.0;
                          });
                          unawaited(_startEpisode());
                        },
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 18),

                  // BGM Track & Custom Audio Picker Card
                  GlassBubbleSurface(
                    borderRadius: 24,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.music_note_rounded,
                                size: 18, color: t.primary),
                            const SizedBox(width: 6),
                            const Expanded(
                              child: Text(
                                'Nhạc nền êm dịu (4 bản sẵn + Nhạc của bạn)',
                                style: TextStyle(
                                  fontSize: 14.5,
                                  fontWeight: FontWeight.w700,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: kBuiltinRadioBgmTracks.map((track) {
                            final active = !hasCustomBgm &&
                                profile.radioBgmId == track.id;
                            return ChoiceChip(
                              selected: active,
                              label: Text('${track.moodIcon} ${track.title}'),
                              onSelected: (_) async {
                                await ref
                                    .read(companionOrchestratorProvider)
                                    .saveRadioBgmSettings(
                                      bgmId: track.id,
                                      clearCustomBgm: true,
                                    );
                                if (_isPlaying) {
                                  await _audio.startRadioBgm(
                                    assetPath: track.assetPath,
                                    volume: profile.radioBgmVolume,
                                  );
                                }
                              },
                            );
                          }).toList(),
                        ),
                        const SizedBox(height: 10),
                        if (hasCustomBgm)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 12,
                              vertical: 8,
                            ),
                            decoration: BoxDecoration(
                              color: t.primary.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(14),
                            ),
                            child: Row(
                              children: [
                                Icon(Icons.audio_file_rounded,
                                    size: 18, color: t.primary),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    'Đang dùng nhạc riêng: ${p.basename(customPath)}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 12.2,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                IconButton(
                                  visualDensity: VisualDensity.compact,
                                  tooltip: 'Gỡ nhạc riêng',
                                  onPressed: () async {
                                    await ref
                                        .read(companionOrchestratorProvider)
                                        .saveRadioBgmSettings(
                                          clearCustomBgm: true,
                                        );
                                    if (_isPlaying) {
                                      final fallback =
                                          radioBgmById(profile.radioBgmId);
                                      await _audio.startRadioBgm(
                                        assetPath: fallback.assetPath,
                                        volume: profile.radioBgmVolume,
                                      );
                                    }
                                  },
                                  icon: const Icon(Icons.close_rounded, size: 18),
                                ),
                              ],
                            ),
                          ),
                        const SizedBox(height: 8),
                        OutlinedButton.icon(
                          onPressed: _pickCustomBgmFile,
                          icon: const Icon(Icons.library_music_rounded, size: 18),
                          label: const Text(
                            'Chọn nhạc nền từ máy (.mp3 / .wav / .m4a)',
                          ),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            Text(
                              'Âm lượng nhạc nền: ${(profile.radioBgmVolume * 100).round()}%',
                              style: TextStyle(
                                fontSize: 12.2,
                                color: t.textSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                        Slider(
                          value: profile.radioBgmVolume.clamp(0.0, 0.65),
                          min: 0.0,
                          max: 0.65,
                          onChanged: (v) {
                            unawaited(_audio.setRadioBgmVolume(v));
                            unawaited(
                              ref
                                  .read(companionOrchestratorProvider)
                                  .saveRadioBgmSettings(volume: v),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
