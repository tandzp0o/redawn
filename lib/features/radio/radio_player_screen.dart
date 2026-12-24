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
import 'package:redawn/features/empathy/persona_addressing.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';
import 'package:redawn/features/radio/radio_catalog.dart';

/// Đài phát thanh ReDawn — Cinema Editorial Experience inspired by Morning Radio:
/// - Warm atmospheric mood gradients (`morning` sunrise / `afternoon` amber /
///   `rain` misty dusk / `night` starry lantern).
/// - Editorial calendar header (`December / 24 · MORNING RADIO`).
/// - Continuous 20-28s Studio `.m4a` voiceover + upgraded stereo BGM ballad.
/// - ZERO full-screen `setState` rebuilds during playback: ONLY the glowing
///   subtitle cue and thin progress bar listen to ValueNotifiers!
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

    if (mounted) setState(() => _isPlaying = true);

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
      onCompleted: () {
        if (mounted) setState(() => _isPlaying = false);
      },
    );
  }

  Future<void> _stopEpisode() async {
    await _audio.stopAll();
    if (mounted) setState(() => _isPlaying = false);
  }

  Future<void> _pickCustomBgmFile() async {
    try {
      final files = await FilePicker.pickFiles(type: FileType.audio);
      final rawPath = files.isNotEmpty ? files.first.path : null;
      if (rawPath == null || rawPath.isEmpty) return;

      final savedPath =
          await persistPickedAudio(rawPath, subfolder: 'radio_bgm');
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
          SnackBar(content: Text('Đã chọn nhạc nền riêng: ${p.basename(rawPath)}')),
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

  void _openEpisodeSheet() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFF1E1B18),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Chọn chuyên đề Đài phát thanh',
                  style: TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFFFBF6EE),
                  ),
                ),
                const SizedBox(height: 12),
                Flexible(
                  child: ListView.separated(
                    shrinkWrap: true,
                    itemCount: kRadioEpisodeSpecs.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 6),
                    itemBuilder: (_, idx) {
                      final spec = kRadioEpisodeSpecs[idx];
                      final selected = spec.id == _selectedEpisodeId;
                      return ListTile(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        tileColor: selected
                            ? const Color(0xFFE7A977).withValues(alpha: 0.22)
                            : Colors.white.withValues(alpha: 0.05),
                        leading: Icon(
                          selected
                              ? Icons.graphic_eq_rounded
                              : Icons.podcasts_rounded,
                          color: selected
                              ? const Color(0xFFF4C598)
                              : Colors.white60,
                        ),
                        title: Text(
                          spec.title,
                          style: const TextStyle(
                            fontSize: 14,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFBF6EE),
                          ),
                        ),
                        subtitle: Text(
                          spec.subtitle,
                          style: TextStyle(
                            fontSize: 11.8,
                            color: Colors.white.withValues(alpha: 0.65),
                          ),
                        ),
                        onTap: () {
                          Navigator.pop(ctx);
                          setState(() => _selectedEpisodeId = spec.id);
                          unawaited(_startEpisode());
                        },
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  void _openBgmSheet(UserProfile profile) {
    final customPath = profile.customBgmPath;
    final hasCustom = customPath != null &&
        customPath.trim().isNotEmpty &&
        File(customPath).existsSync();

    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      backgroundColor: const Color(0xFF1E1B18),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final currentVol =
                ref.read(userProfileProvider).asData?.value.radioBgmVolume ??
                    profile.radioBgmVolume;
            final currentBgmId =
                ref.read(userProfileProvider).asData?.value.radioBgmId ??
                    profile.radioBgmId;
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(18, 0, 18, 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Nhạc nền chữa lành',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                        color: Color(0xFFFBF6EE),
                      ),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: kBuiltinRadioBgmTracks.map((track) {
                        final active = !hasCustom && currentBgmId == track.id;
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
                                volume: currentVol,
                              );
                            }
                            setSheetState(() {});
                          },
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 12),
                    OutlinedButton.icon(
                      style: OutlinedButton.styleFrom(
                        foregroundColor: const Color(0xFFF4C598),
                        side: BorderSide(
                          color: const Color(0xFFF4C598).withValues(alpha: 0.45),
                        ),
                      ),
                      onPressed: () {
                        Navigator.pop(ctx);
                        unawaited(_pickCustomBgmFile());
                      },
                      icon: const Icon(Icons.library_music_rounded, size: 18),
                      label: Text(
                        hasCustom
                            ? 'Đang dùng: ${p.basename(customPath)} (Đổi nhạc)'
                            : 'Chọn nhạc riêng từ máy (.mp3 / .wav / .m4a)',
                      ),
                    ),
                    const SizedBox(height: 14),
                    Text(
                      'Âm lượng nhạc nền: ${(currentVol * 100).round()}%',
                      style: TextStyle(
                        fontSize: 12.5,
                        color: Colors.white.withValues(alpha: 0.78),
                      ),
                    ),
                    Slider(
                      value: currentVol.clamp(0.0, 0.65),
                      min: 0.0,
                      max: 0.65,
                      activeColor: const Color(0xFFF4C598),
                      onChanged: (v) {
                        unawaited(_audio.setRadioBgmVolume(v));
                        unawaited(
                          ref
                              .read(companionOrchestratorProvider)
                              .saveRadioBgmSettings(volume: v),
                        );
                        setSheetState(() {});
                      },
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  _RadioPalette _paletteForCategory(String category) {
    return switch (category) {
      'morning' || 'weekend' => const _RadioPalette(
          top: Color(0xFF2B2118),
          mid: Color(0xFF5A3D2B),
          bottom: Color(0xFF1F1814),
          glowA: Color(0xFFF6B97A),
          glowB: Color(0xFFE78E68),
          accent: Color(0xFFFFD6A5),
          englishTag: 'M O R N I N G   R A D I O',
        ),
      'afternoon' || 'celebrate' => const _RadioPalette(
          top: Color(0xFF2A1C1F),
          mid: Color(0xFF6B3E36),
          bottom: Color(0xFF1D1517),
          glowA: Color(0xFFF3A172),
          glowB: Color(0xFFD96E78),
          accent: Color(0xFFFFD0B0),
          englishTag: 'S U N S E T   R A D I O',
        ),
      'stress' || 'comfort' => const _RadioPalette(
          top: Color(0xFF141D25),
          mid: Color(0xFF243949),
          bottom: Color(0xFF10171E),
          glowA: Color(0xFF7FAEC4),
          glowB: Color(0xFFD4A373),
          accent: Color(0xFFCDE6F5),
          englishTag: 'H E A L I N G   R A D I O',
        ),
      'night' => const _RadioPalette(
          top: Color(0xFF101322),
          mid: Color(0xFF222546),
          bottom: Color(0xFF0C0E18),
          glowA: Color(0xFF8B9BE8),
          glowB: Color(0xFFE4B48C),
          accent: Color(0xFFDCD6FF),
          englishTag: 'M I D N I G H T   R A D I O',
        ),
      _ => const _RadioPalette(
          top: Color(0xFF1F211C),
          mid: Color(0xFF3E4538),
          bottom: Color(0xFF151713),
          glowA: Color(0xFFB5C99A),
          glowB: Color(0xFFE9C496),
          accent: Color(0xFFE3EFD3),
          englishTag: 'D A I L Y   R A D I O',
        ),
    };
  }

  @override
  Widget build(BuildContext context) {
    final profile = ref.watch(userProfileProvider).asData?.value;
    final todos = ref.watch(todosProvider).asData?.value ?? const <Todo>[];
    final pets =
        ref.watch(petsProvider).asData?.value ?? const <InstalledPet>[];
    final voice = ref.watch(activeVoiceProfileProvider);
    final activeCustom = ref.watch(activePetCustomizationProvider);

    if (profile == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final pendingCount = todos.where((e) => !e.isCompleted).length;
    final episode = _buildCurrentEpisode(profile, pendingCount);
    final palette = _paletteForCategory(episode.category);
    final now = DateTime.now();
    const monthsEn = [
      '',
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    const weekdaysVi = [
      '',
      'Thứ Hai',
      'Thứ Ba',
      'Thứ Tư',
      'Thứ Năm',
      'Thứ Sáu',
      'Thứ Bảy',
      'Chủ Nhật',
    ];

    final activePet = pets.where((e) => e.id == profile.activePetId).firstOrNull;
    final sprites = CompanionOrchestrator.resolvePetSpritesSync(activePet);
    final activePetName =
        activeCustom.customDisplayName?.trim().isNotEmpty == true
            ? activeCustom.customDisplayName!.trim()
            : (activePet?.name ?? 'Linh');

    return Scaffold(
      backgroundColor: palette.top,
      body: Stack(
        fit: StackFit.expand,
        children: [
          // Static RepaintBoundary cinematic backdrop (0 repaints during audio!)
          RepaintBoundary(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [palette.top, palette.mid, palette.bottom],
                  stops: const [0.0, 0.52, 1.0],
                ),
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -70,
                    right: -50,
                    child: Container(
                      width: 280,
                      height: 280,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            palette.glowA.withValues(alpha: 0.32),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    bottom: 80,
                    left: -70,
                    child: Container(
                      width: 260,
                      height: 260,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: RadialGradient(
                          colors: [
                            palette.glowB.withValues(alpha: 0.24),
                            Colors.transparent,
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),

          SafeArea(
            child: Column(
              children: [
                // Minimal translucent top bar
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 6, 12, 0),
                  child: Row(
                    children: [
                      IconButton(
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.arrow_back_ios_new_rounded,
                          color: Color(0xFFFBF6EE),
                          size: 20,
                        ),
                      ),
                      const Spacer(),
                      GlassPillBadge(
                        tintColor: Colors.white.withValues(alpha: 0.14),
                        child: Text(
                          '$activePetName · ${voice.shortName}',
                          style: const TextStyle(
                            fontSize: 11.5,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFBF6EE),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 680),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 22),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            // Editorial Calendar Centerpiece (like Download.mp4!)
                            Text(
                              monthsEn[now.month],
                              style: TextStyle(
                                fontFamily: 'PatrickHand',
                                fontSize: 28,
                                letterSpacing: 1.5,
                                color: palette.accent.withValues(alpha: 0.94),
                              ),
                            ),
                            Text(
                              now.day.toString().padLeft(2, '0'),
                              style: const TextStyle(
                                fontSize: 56,
                                height: 0.95,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFFFF8EE),
                                shadows: [
                                  Shadow(
                                    blurRadius: 24,
                                    color: Color(0x66000000),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '${weekdaysVi[now.weekday]} · ${episode.title}',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600,
                                color: const Color(0xFFFBF6EE)
                                    .withValues(alpha: 0.85),
                              ),
                            ),
                            const SizedBox(height: 6),
                            Text(
                              palette.englishTag,
                              style: TextStyle(
                                fontSize: 10.2,
                                fontWeight: FontWeight.w700,
                                letterSpacing: 2.2,
                                color: palette.accent.withValues(alpha: 0.72),
                              ),
                            ),
                            const SizedBox(height: 18),

                            // Smooth 24fps Animated Pet Stage
                            ValueListenableBuilder<bool>(
                              valueListenable: _audio.isSpeakingNotifier,
                              builder: (context, speaking, _) {
                                return PetCharacterView(
                                  imagePath: activePet != null
                                      ? CompanionOrchestrator
                                          .resolvePetImagePathSync(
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
                                  isCustomFile: activePet?.isCustom ?? false,
                                  size: 196,
                                  isSpeaking: speaking,
                                  animationStyle: activeCustom.animationStyle ??
                                      defaultAnimationStyleForPet(
                                        profile.activePetId,
                                      ),
                                );
                              },
                            ),
                            const SizedBox(height: 22),

                            // Cinema Glowing Subtitle Stage (ONLY this rebuilds on cue!)
                            SizedBox(
                              height: 126,
                              child: ValueListenableBuilder<List<String>>(
                                valueListenable:
                                    _audio.radioSubtitleLinesNotifier,
                                builder: (context, cues, _) {
                                  final effectiveCues =
                                      cues.isNotEmpty ? cues : episode.lines;
                                  return ValueListenableBuilder<int>(
                                    valueListenable:
                                        _audio.radioCueIndexNotifier,
                                    builder: (context, cueIdx, _) {
                                      final safeIdx = cueIdx.clamp(
                                        0,
                                        effectiveCues.length - 1,
                                      );
                                      final currentText = effectiveCues[safeIdx];
                                      final nextText =
                                          safeIdx + 1 < effectiveCues.length
                                              ? effectiveCues[safeIdx + 1]
                                              : '';
                                      return Column(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          AnimatedSwitcher(
                                            duration: const Duration(
                                              milliseconds: 380,
                                            ),
                                            switchInCurve: Curves.easeOutCubic,
                                            switchOutCurve: Curves.easeInCubic,
                                            transitionBuilder: (child, anim) {
                                              return FadeTransition(
                                                opacity: anim,
                                                child: SlideTransition(
                                                  position: Tween<Offset>(
                                                    begin: const Offset(0, 0.14),
                                                    end: Offset.zero,
                                                  ).animate(anim),
                                                  child: child,
                                                ),
                                              );
                                            },
                                            child: Text(
                                              currentText,
                                              key: ValueKey(
                                                '${episode.id}_$safeIdx',
                                              ),
                                              textAlign: TextAlign.center,
                                              maxLines: 3,
                                              overflow: TextOverflow.ellipsis,
                                              style: const TextStyle(
                                                fontSize: 20.5,
                                                height: 1.42,
                                                fontWeight: FontWeight.w700,
                                                color: Color(0xFFFFFAF2),
                                                shadows: [
                                                  Shadow(
                                                    blurRadius: 16,
                                                    color: Color(0xAA000000),
                                                    offset: Offset(0, 2),
                                                  ),
                                                ],
                                              ),
                                            ),
                                          ),
                                          if (nextText.isNotEmpty) ...[
                                            const SizedBox(height: 10),
                                            Text(
                                              nextText,
                                              textAlign: TextAlign.center,
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                              style: TextStyle(
                                                fontSize: 12.8,
                                                color: Colors.white
                                                    .withValues(alpha: 0.44),
                                              ),
                                            ),
                                          ],
                                        ],
                                      );
                                    },
                                  );
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),

                // Bottom Cinema Control Dock
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 620),
                    child: Column(
                      children: [
                        ValueListenableBuilder<double>(
                          valueListenable: _audio.radioProgressNotifier,
                          builder: (context, progress, _) {
                            return ClipRRect(
                              borderRadius: BorderRadius.circular(99),
                              child: LinearProgressIndicator(
                                value: progress.clamp(0.0, 1.0),
                                minHeight: 4,
                                backgroundColor:
                                    Colors.white.withValues(alpha: 0.16),
                                valueColor:
                                    AlwaysStoppedAnimation(palette.accent),
                              ),
                            );
                          },
                        ),
                        const SizedBox(height: 14),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _DockIconBtn(
                              icon: Icons.queue_music_rounded,
                              label: 'Chủ đề',
                              onTap: _openEpisodeSheet,
                            ),
                            _DockIconBtn(
                              icon: Icons.replay_rounded,
                              label: 'Nghe lại',
                              onTap: _startEpisode,
                            ),
                            GestureDetector(
                              onTap: _isPlaying ? _stopEpisode : _startEpisode,
                              child: Container(
                                width: 62,
                                height: 62,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  color: palette.accent,
                                  boxShadow: [
                                    BoxShadow(
                                      color: palette.accent
                                          .withValues(alpha: 0.42),
                                      blurRadius: 18,
                                    ),
                                  ],
                                ),
                                child: Icon(
                                  _isPlaying
                                      ? Icons.pause_rounded
                                      : Icons.play_arrow_rounded,
                                  size: 32,
                                  color: const Color(0xFF1F1814),
                                ),
                              ),
                            ),
                            _DockIconBtn(
                              icon: Icons.library_music_rounded,
                              label: 'Nhạc nền',
                              onTap: () => _openBgmSheet(profile),
                            ),
                            _DockIconBtn(
                              icon: Icons.music_note_rounded,
                              label: 'File riêng',
                              onTap: _pickCustomBgmFile,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _DockIconBtn extends StatelessWidget {
  const _DockIconBtn({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: const Color(0xFFFBF6EE), size: 22),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.8,
                fontWeight: FontWeight.w600,
                color: const Color(0xFFFBF6EE).withValues(alpha: 0.78),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RadioPalette {
  const _RadioPalette({
    required this.top,
    required this.mid,
    required this.bottom,
    required this.glowA,
    required this.glowB,
    required this.accent,
    required this.englishTag,
  });

  final Color top;
  final Color mid;
  final Color bottom;
  final Color glowA;
  final Color glowB;
  final Color accent;
  final String englishTag;
}
