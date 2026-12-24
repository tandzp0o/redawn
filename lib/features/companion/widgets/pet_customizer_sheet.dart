import 'dart:async';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/services/offline_ai_voice_service.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';

/// Unified Pet / Character Customization Sheet.
///
/// Opens when tapping ANY Pet card so users configure Character + Voice +
/// Strict Voice Sync + Personality + Living Animation together in one place.
class PetCustomizerSheet extends ConsumerStatefulWidget {
  const PetCustomizerSheet({
    super.key,
    required this.pet,
    required this.initialCustomization,
    required this.personas,
    required this.isCurrentlyActive,
  });

  final InstalledPet pet;
  final PetCustomization initialCustomization;
  final List<InstalledPersona> personas;
  final bool isCurrentlyActive;

  static Future<void> show(
    BuildContext context, {
    required InstalledPet pet,
    required PetCustomization initialCustomization,
    required List<InstalledPersona> personas,
    required bool isCurrentlyActive,
  }) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Colors.transparent,
      builder: (_) => PetCustomizerSheet(
        pet: pet,
        initialCustomization: initialCustomization,
        personas: personas,
        isCurrentlyActive: isCurrentlyActive,
      ),
    );
  }

  @override
  ConsumerState<PetCustomizerSheet> createState() => _PetCustomizerSheetState();
}

class _PetCustomizerSheetState extends ConsumerState<PetCustomizerSheet> {
  late String _selectedVoiceId;
  late String _selectedPersonaId;
  late String _selectedAnimStyle;
  late bool _strictVoiceLock;
  late final TextEditingController _nameCtrl;
  VoiceCategory _voiceTab = VoiceCategory.female;
  bool _isSaving = false;

  static const _animOptions = [
    ('gentle', 'Dịu dàng'),
    ('bouncy', 'Năng động'),
    ('poised', 'Điềm đạm'),
    ('cool', 'Lạnh lùng'),
    ('cat_playful', 'Tinh nghịch'),
  ];

  @override
  void initState() {
    super.initState();
    _selectedVoiceId = widget.initialCustomization.voiceId ??
        defaultVoiceIdForPet(widget.pet.id);
    _selectedPersonaId = widget.initialCustomization.personaId ??
        _defaultPersonaForPet(widget.pet.id);
    _selectedAnimStyle = widget.initialCustomization.animationStyle ??
        defaultAnimationStyleForPet(widget.pet.id);
    _strictVoiceLock = widget.initialCustomization.strictVoiceLock;
    _nameCtrl = TextEditingController(
      text: widget.initialCustomization.customDisplayName ?? '',
    );
    _voiceTab = voiceProfileById(_selectedVoiceId).category;
  }

  String _defaultPersonaForPet(String petId) {
    return switch (petId) {
      'gentle_female' => 'gentle_female',
      'cheerful_female' => 'cheerful_female',
      'attentive_butler' => 'attentive_butler',
      'cold_ceo' => 'cold_ceo_male',
      'mochi_cat' => 'mochi_cat',
      _ => widget.personas.isNotEmpty ? widget.personas.first.id : 'gentle_female',
    };
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final audio = ref.read(audioAgentProvider);
    final offlineVoice = ref.read(offlineAiVoiceProvider);
    final sprites = CompanionOrchestrator.resolvePetSpritesSync(widget.pet);
    final selectedVoice = voiceProfileById(_selectedVoiceId);
    final categoryVoices = voicesForCategory(_voiceTab);

    return FractionallySizedBox(
      heightFactor: 0.90,
      child: GlassBubbleSurface(
        enableBlur: true,
        blurSigma: 22,
        borderRadius: 32,
        tintColor: t.surface,
        opacity: Theme.of(context).brightness == Brightness.dark ? 0.88 : 0.92,
        padding: EdgeInsets.zero,
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: t.textSecondary.withValues(alpha: 0.32),
                borderRadius: BorderRadius.circular(99),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 12, 12, 6),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Tuỳ biến ${widget.pet.name}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontFamily: t.displayFontFamily,
                            fontSize: 19,
                            fontWeight: FontWeight.w800,
                            color: t.textPrimary,
                          ),
                        ),
                        Text(
                          'Chọn giọng, biểu cảm & khóa đồng bộ riêng cho nhân vật này',
                          style: TextStyle(fontSize: 12, color: t.textSecondary),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () {
                      unawaited(audio.stopVoicePreview());
                      Navigator.pop(context);
                    },
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(16, 4, 16, 16),
                children: [
                  // Live Animated Preview + Lip-Sync Test
                  GlassBubbleSurface(
                    borderRadius: 24,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 12,
                    ),
                    child: ValueListenableBuilder<LipSyncSnapshot>(
                      valueListenable: audio.lipSyncNotifier,
                      builder: (context, lipSync, _) {
                        final speaking = lipSync.isSpeaking;
                        return Row(
                          children: [
                            PetCharacterView(
                              imagePath: CompanionOrchestrator
                                  .resolvePetImagePathSync(
                                petRow: widget.pet,
                                expression: 'idle',
                              ),
                              talkSmallImagePath: widget.pet.isCustom
                                  ? null
                                  : sprites['talk_small'],
                              talkMidImagePath: widget.pet.isCustom
                                  ? null
                                  : sprites['talk_mid'],
                              talkImagePath:
                                  widget.pet.isCustom ? null : sprites['talk'],
                              blinkImagePath:
                                  widget.pet.isCustom ? null : sprites['blink'],
                              waveImagePath:
                                  widget.pet.isCustom ? null : sprites['wave'],
                              winkImagePath:
                                  widget.pet.isCustom ? null : sprites['wink'],
                              lipSyncEnvelope: lipSync.envelope,
                              lipSyncFrameMs: lipSync.frameMs,
                              lipSyncStartedAtMs: lipSync.startedAtEpochMs,
                              isCustomFile: widget.pet.isCustom,
                              size: 112,
                              isSpeaking: speaking,
                              animationStyle: _selectedAnimStyle,
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  GlassPillBadge(
                                    tintColor: t.primary.withValues(alpha: 0.14),
                                    child: Text(
                                      speaking
                                          ? 'Đang nói & nhép miệng...'
                                          : 'Giọng: ${selectedVoice.shortName}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 11.5,
                                        fontWeight: FontWeight.w700,
                                        color: t.primary,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    selectedVoice.description,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: t.textSecondary,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  FilledButton.tonalIcon(
                                    onPressed: () {
                                      if (speaking) {
                                        unawaited(audio.stopVoicePreview());
                                      } else {
                                        unawaited(
                                          audio.previewVoice(selectedVoice),
                                        );
                                      }
                                    },
                                    style: FilledButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    icon: Icon(
                                      speaking
                                          ? Icons.stop_rounded
                                          : Icons.record_voice_over_rounded,
                                      size: 17,
                                    ),
                                    label: Text(
                                      speaking ? 'Dừng thử' : 'Nghe thử & nhép miệng',
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Voice Picker Section (Grouped!)
                  Text(
                    'Chọn giọng đọc cho nhân vật',
                    style: TextStyle(
                      fontFamily: t.displayFontFamily,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: t.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: VoiceCategory.values.map((cat) {
                      final active = _voiceTab == cat;
                      return Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: GlassBubbleSurface(
                            borderRadius: 99,
                            highlighted: active,
                            padding: const EdgeInsets.symmetric(
                              vertical: 8,
                              horizontal: 6,
                            ),
                            onTap: () => setState(() => _voiceTab = cat),
                            child: Text(
                              cat.label,
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                                color: active ? t.primary : t.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 10),
                  ValueListenableBuilder<Map<String, OfflineVoiceStatus>>(
                    valueListenable: offlineVoice.packStatusesNotifier,
                    builder: (context, packMap, _) {
                      return ValueListenableBuilder<String?>(
                        valueListenable: audio.activePreviewVoiceIdNotifier,
                        builder: (context, previewId, _) {
                          return Column(
                            children: categoryVoices.map((v) {
                              final selected = _selectedVoiceId == v.id;
                              final isPlayingThis = previewId == v.id;
                              final packStatus = packMap[v.onnxPackId];
                              final packReady = packStatus?.isReady ?? false;
                              final packBusy = packStatus?.isBusy ?? false;
                              final packMeta =
                                  OfflineAiVoiceService.packById(v.onnxPackId);

                              return Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: GlassBubbleSurface(
                                  borderRadius: 20,
                                  highlighted: selected,
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  onTap: () {
                                    setState(() => _selectedVoiceId = v.id);
                                  },
                                  child: Row(
                                    children: [
                                      Icon(
                                        selected
                                            ? Icons.check_circle_rounded
                                            : Icons.radio_button_unchecked_rounded,
                                        color:
                                            selected ? t.primary : t.textSecondary,
                                        size: 21,
                                      ),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              v.displayName,
                                              style: TextStyle(
                                                fontSize: 13.5,
                                                fontWeight: FontWeight.w700,
                                                color: t.textPrimary,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Wrap(
                                              spacing: 6,
                                              runSpacing: 4,
                                              children: [
                                                Text(
                                                  v.accentTag,
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: t.textSecondary,
                                                  ),
                                                ),
                                                if (v.supportsFullOfflineClips)
                                                  Text(
                                                    '• Sẵn sàng offline',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w600,
                                                      color: t.secondary,
                                                    ),
                                                  )
                                                else if (packReady)
                                                  Text(
                                                    '• Đã tải ONNX',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w600,
                                                      color: t.secondary,
                                                    ),
                                                  )
                                                else if (packBusy)
                                                  Text(
                                                    '• Đang tải ${(packStatus!.progress * 100).round()}%',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      fontWeight: FontWeight.w600,
                                                      color: t.primary,
                                                    ),
                                                  )
                                                else
                                                  Text(
                                                    '• Cần tải ${packMeta.approxSizeMb} MB để đọc động',
                                                    style: TextStyle(
                                                      fontSize: 11,
                                                      color: t.textSecondary,
                                                    ),
                                                  ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                      if (!v.supportsFullOfflineClips &&
                                          !v.isAuditionSampleOnly &&
                                          !packReady &&
                                          !packBusy)
                                        IconButton(
                                          tooltip:
                                              'Tải gói ${packMeta.displayName}',
                                          visualDensity: VisualDensity.compact,
                                          icon: Icon(
                                            Icons.download_for_offline_outlined,
                                            color: t.primary,
                                          ),
                                          onPressed: () {
                                            unawaited(
                                              offlineVoice.downloadAndInstallPack(
                                                v.onnxPackId,
                                              ),
                                            );
                                          },
                                        ),
                                      IconButton(
                                        tooltip: isPlayingThis
                                            ? 'Dừng'
                                            : 'Nghe thử giọng',
                                        visualDensity: VisualDensity.compact,
                                        icon: Icon(
                                          isPlayingThis
                                              ? Icons.stop_circle_rounded
                                              : Icons.play_circle_fill_rounded,
                                          color: isPlayingThis
                                              ? t.primary
                                              : t.secondary,
                                          size: 28,
                                        ),
                                        onPressed: () {
                                          if (isPlayingThis) {
                                            unawaited(audio.stopVoicePreview());
                                          } else {
                                            setState(
                                              () => _selectedVoiceId = v.id,
                                            );
                                            unawaited(audio.previewVoice(v));
                                          }
                                        },
                                      ),
                                    ],
                                  ),
                                ),
                              );
                            }).toList(),
                          );
                        },
                      );
                    },
                  ),
                  const SizedBox(height: 8),

                  // Strict Voice Lock card
                  GlassBubbleSurface(
                    borderRadius: 22,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                    child: SwitchListTile(
                      contentPadding: EdgeInsets.zero,
                      title: const Text(
                        'Khóa đồng bộ giọng tuyệt đối',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      subtitle: Text(
                        'Bật: nhân vật này CHỈ nói đúng giọng đã chọn, không bao giờ tự đổi sang giọng khác hay giọng máy.',
                        style: TextStyle(fontSize: 11.5, color: t.textSecondary),
                      ),
                      value: _strictVoiceLock,
                      onChanged: (v) => setState(() => _strictVoiceLock = v),
                    ),
                  ),
                  const SizedBox(height: 14),

                  // Motion Style
                  Text(
                    'Chuyển động biểu cảm',
                    style: TextStyle(
                      fontFamily: t.displayFontFamily,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: t.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: _animOptions.map((opt) {
                      final active = _selectedAnimStyle == opt.$1;
                      return ChoiceChip(
                        label: Text(opt.$2),
                        selected: active,
                        onSelected: (_) =>
                            setState(() => _selectedAnimStyle = opt.$1),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Personality Scripts
                  Text(
                    'Tính cách & kịch bản lời thoại',
                    style: TextStyle(
                      fontFamily: t.displayFontFamily,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w700,
                      color: t.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: widget.personas.map((persona) {
                      final active = _selectedPersonaId == persona.id;
                      return ChoiceChip(
                        label: Text(persona.name.split('—').first.trim()),
                        selected: active,
                        onSelected: (_) =>
                            setState(() => _selectedPersonaId = persona.id),
                      );
                    }).toList(),
                  ),
                  const SizedBox(height: 14),

                  // Custom Nickname
                  TextField(
                    controller: _nameCtrl,
                    decoration: InputDecoration(
                      labelText: 'Tên gọi riêng cho nhân vật (tuỳ chọn)',
                      hintText: widget.pet.name,
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: _isSaving
                          ? null
                          : () => _save(setActive: widget.isCurrentlyActive),
                      child: const Text('Lưu cấu hình'),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 2,
                    child: FilledButton.icon(
                      onPressed: _isSaving ? null : () => _save(setActive: true),
                      icon: const Icon(Icons.check_rounded, size: 18),
                      label: Text(
                        widget.isCurrentlyActive
                            ? 'Lưu & Đồng bộ'
                            : 'Lưu & Dùng ngay',
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _save({required bool setActive}) async {
    setState(() => _isSaving = true);
    final customName = _nameCtrl.text.trim();
    final next = PetCustomization(
      petId: widget.pet.id,
      voiceId: _selectedVoiceId,
      personaId: _selectedPersonaId,
      animationStyle: _selectedAnimStyle,
      customDisplayName: customName.isEmpty ? null : customName,
      strictVoiceLock: _strictVoiceLock,
    );
    await ref
        .read(companionOrchestratorProvider)
        .savePetCustomization(next, setActive: setActive);
    unawaited(ref.read(audioAgentProvider).stopVoicePreview());
    if (mounted) {
      Navigator.pop(context);
      final v = voiceProfileById(_selectedVoiceId);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Đã khóa ${customName.isEmpty ? widget.pet.name : customName} · giọng ${v.shortName}',
          ),
          duration: const Duration(seconds: 2),
        ),
      );
    }
  }
}
