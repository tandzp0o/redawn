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

/// Đài phát thanh ReDawn — Continuous Cinema Editorial Radio (16 episodes × 9 voices = 144 broadcasts):
/// - Warm atmospheric mood gradients (`morning` / `sunset` / `healing` / `midnight`).
/// - Continuous Auto-Next station mode (`Đài liên tục`), Previous/Next controls,
///   4 Channel Filter Chips, and Sleep Timer (`Tắt` / `10p` / `20p` / `3 số Đài`).
/// - Live 30fps `lipSyncNotifier` + Three-Kingdoms 2.5D parallax & ambient motes.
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
  bool _autoAdvanceEnabled = true;
  int _sleepMode = 0; // 0 = off, 1 = 10 min, 2 = 20 min, 3 = 3 episodes
  int _episodesPlayedInSession = 0;
  Timer? _sleepTimer;
  Timer? _autoNextDelayTimer;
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
    _sleepTimer?.cancel();
    _autoNextDelayTimer?.cancel();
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

  Future<void> _startEpisode({bool manual = false}) async {
    _autoNextDelayTimer?.cancel();
    if (manual) _episodesPlayedInSession = 0;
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
        if (!mounted) return;
        _handleEpisodeCompleted();
      },
    );
  }

  void _handleEpisodeCompleted() {
    _episodesPlayedInSession++;
    if (_sleepMode == 3 && _episodesPlayedInSession >= 3) {
      setState(() {
        _isPlaying = false;
        _sleepMode = 0;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Đã hết 3 số Đài hẹn giờ — chúc bạn bình an!')),
      );
      return;
    }

    if (_autoAdvanceEnabled && _isPlaying) {
      final nextId = adjacentRadioEpisodeId(_selectedEpisodeId, step: 1);
      _autoNextDelayTimer?.cancel();
      _autoNextDelayTimer = Timer(const Duration(milliseconds: 1100), () {
        if (!mounted || !_autoAdvanceEnabled) return;
        setState(() => _selectedEpisodeId = nextId);
        unawaited(_startEpisode());
      });
      return;
    }

    if (mounted) setState(() => _isPlaying = false);
  }

  Future<void> _skipEpisode(int step) async {
    _autoNextDelayTimer?.cancel();
    final nextId = adjacentRadioEpisodeId(_selectedEpisodeId, step: step);
    setState(() => _selectedEpisodeId = nextId);
    await _startEpisode(manual: true);
  }

  Future<void> _stopEpisode() async {
    _autoNextDelayTimer?.cancel();
    setState(() => _isPlaying = false);
    await _audio.stopAll();
  }

  void _cycleSleepTimer() {
    _sleepTimer?.cancel();
    final nextMode = (_sleepMode + 1) % 4;
    setState(() {
      _sleepMode = nextMode;
      _episodesPlayedInSession = 0;
    });
    if (nextMode == 1 || nextMode == 2) {
      final minutes = nextMode == 1 ? 10 : 20;
      _sleepTimer = Timer(Duration(minutes: minutes), () {
        if (!mounted) return;
        unawaited(_stopEpisode());
        setState(() => _sleepMode = 0);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Đã tự tắt Đài sau $minutes phút hẹn giờ ngủ.')),
        );
      });
    }
    final label = switch (nextMode) {
      1 => 'Hẹn tắt sau 10 phút',
      2 => 'Hẹn tắt sau 20 phút',
      3 => 'Hẹn tắt sau 3 số Đài',
      _ => 'Đã tắt hẹn giờ ngủ',
    };
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(label), duration: const Duration(seconds: 2)),
    );
  }

  String get _sleepLabel => switch (_sleepMode) {
        1 => '10p',
        2 => '20p',
        3 => '3 số',
        _ => 'Hẹn giờ',
      };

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
    var activeChannel = 'all';
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      backgroundColor: const Color(0xFF1E1B18),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (ctx) {
        return StatefulBuilder(
          builder: (ctx, setSheetState) {
            final channel = kRadioChannels.firstWhere(
              (c) => c.id == activeChannel,
              orElse: () => kRadioChannels.first,
            );
            final filtered = channel.categories.isEmpty
                ? kRadioEpisodeSpecs
                : kRadioEpisodeSpecs
                    .where((e) => channel.categories.contains(e.category))
                    .toList();

            return SafeArea(
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  maxHeight: MediaQuery.of(ctx).size.height * 0.72,
                ),
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 18),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const Expanded(
                            child: Text(
                              'Chuyên đề Đài phát thanh',
                              style: TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: Color(0xFFFBF6EE),
                              ),
                            ),
                          ),
                          FilterChip(
                            selected: _autoAdvanceEnabled,
                            label: const Text(
                              'Liên tục',
                              style: TextStyle(fontSize: 11.5),
                            ),
                            onSelected: (v) {
                              setState(() => _autoAdvanceEnabled = v);
                              setSheetState(() {});
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SizedBox(
                        height: 36,
                        child: ListView.separated(
                          scrollDirection: Axis.horizontal,
                          itemCount: kRadioChannels.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (_, idx) {
                            final ch = kRadioChannels[idx];
                            final selected = ch.id == activeChannel;
                            return ChoiceChip(
                              selected: selected,
                              label: Text(
                                ch.label,
                                style: const TextStyle(fontSize: 12),
                              ),
                              onSelected: (_) {
                                setSheetState(() => activeChannel = ch.id);
                              },
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Flexible(
                        child: ListView.separated(
                          shrinkWrap: true,
                          itemCount: filtered.length,
                          separatorBuilder: (_, _) => const SizedBox(height: 6),
                          itemBuilder: (_, idx) {
                            final spec = filtered[idx];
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
                                unawaited(_startEpisode(manual: true));
                              },
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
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
    final epIdx =
        kRadioEpisodeSpecs.indexWhere((e) => e.id == episode.id) + 1;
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
                      const SizedBox(width: 4),
                      GlassPillBadge(
                        tintColor: Colors.white.withValues(alpha: 0.12),
                        child: Text(
                          'Số $epIdx/${kRadioEpisodeSpecs.length}',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            color: Color(0xFFFBF6EE),
                          ),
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
                            const SizedBox(height: 16),

                            // Modular 6-Clip + Three-Kingdoms 2.5D Pet Stage with Live Lip-Sync!
                            ValueListenableBuilder<LipSyncSnapshot>(
                              valueListenable: _audio.lipSyncNotifier,
                              builder: (context, lipSync, _) {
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
                                  lipSyncEnvelope: lipSync.envelope,
                                  lipSyncFrameMs: lipSync.frameMs,
                                  lipSyncStartedAtMs: lipSync.startedAtEpochMs,
                                  isCustomFile: activePet?.isCustom ?? false,
                                  size: 204,
                                  isSpeaking: lipSync.isSpeaking,
                                  emotionTag: episode.emotionTag,
                                  enableThreeKingdoms3dEffect: true,
                                  showAmbientAura: true,
                                  animationStyle: activeCustom.animationStyle ??
                                      defaultAnimationStyleForPet(
                                        profile.activePetId,
                                      ),
                                );
                              },
                            ),
                            const SizedBox(height: 20),

                            // Cinema Glowing Subtitle Stage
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
                                                fontSize: 20.0,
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
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 18),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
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
                        const SizedBox(height: 12),
                        // Main transport controls: Prev / Play-Pause / Next
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            IconButton(
                              tooltip: 'Số trước',
                              onPressed: () => _skipEpisode(-1),
                              icon: const Icon(
                                Icons.skip_previous_rounded,
                                color: Color(0xFFFBF6EE),
                                size: 30,
                              ),
                            ),
                            const SizedBox(width: 18),
                            GestureDetector(
                              onTap: _isPlaying ? _stopEpisode : () => _startEpisode(manual: true),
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
                            const SizedBox(width: 18),
                            IconButton(
                              tooltip: 'Số tiếp theo',
                              onPressed: () => _skipEpisode(1),
                              icon: const Icon(
                                Icons.skip_next_rounded,
                                color: Color(0xFFFBF6EE),
                                size: 30,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        // Secondary Radio controls
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            _DockIconBtn(
                              icon: Icons.queue_music_rounded,
                              label: '16 số Đài',
                              onTap: _openEpisodeSheet,
                            ),
                            _DockIconBtn(
                              icon: _autoAdvanceEnabled
                                  ? Icons.all_inclusive_rounded
                                  : Icons.looks_one_rounded,
                              label: _autoAdvanceEnabled ? 'Liên tục' : '1 số',
                              highlighted: _autoAdvanceEnabled,
                              accentColor: palette.accent,
                              onTap: () {
                                setState(() {
                                  _autoAdvanceEnabled = !_autoAdvanceEnabled;
                                });
                              },
                            ),
                            _DockIconBtn(
                              icon: Icons.bedtime_rounded,
                              label: _sleepLabel,
                              highlighted: _sleepMode != 0,
                              accentColor: palette.accent,
                              onTap: _cycleSleepTimer,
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
    this.highlighted = false,
    this.accentColor = const Color(0xFFF4C598),
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final bool highlighted;
  final Color accentColor;

  @override
  Widget build(BuildContext context) {
    final fg = highlighted
        ? accentColor
        : const Color(0xFFFBF6EE).withValues(alpha: 0.78);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(14),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, color: fg, size: 20),
            const SizedBox(height: 3),
            Text(
              label,
              style: TextStyle(
                fontSize: 10.5,
                fontWeight: FontWeight.w600,
                color: fg,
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
