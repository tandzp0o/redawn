import 'dart:async';
import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/services/media_storage.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/theme/liquid_glass.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/chat/companion_chat_screen.dart';
import 'package:redawn/features/companion/widgets/pet_customizer_sheet.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';
import 'package:redawn/features/radio/radio_player_screen.dart';
import 'package:redawn/features/routine/routine_editor_screen.dart';

class CompanionScreen extends ConsumerStatefulWidget {
  const CompanionScreen({super.key});

  @override
  ConsumerState<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends ConsumerState<CompanionScreen> {
  String _genderLabel(String code) {
    return switch (code) {
      'male' => 'Nam',
      'female' => 'Nữ',
      'other' => 'Khác',
      _ => 'Chưa chọn',
    };
  }

  PetCustomization _customizationFor(
    InstalledPet pet,
    Map<String, PetCustomization> customMap,
    UserProfile profile,
  ) {
    final existing = customMap[pet.id];
    if (existing != null) return existing;
    final defaultPersona = linkedPersonaIdForPet(pet.id) ?? profile.activePersonaId;
    return PetCustomization(
      petId: pet.id,
      voiceId: defaultVoiceIdForPet(pet.id),
      personaId: defaultPersona,
      animationStyle: defaultAnimationStyleForPet(pet.id),
      strictVoiceLock: true,
    );
  }

  Future<void> _activatePet(
    InstalledPet pet,
    PetCustomization custom,
    UserProfile profile,
  ) async {
    final db = ref.read(appDatabaseProvider);
    final orchestrator = ref.read(companionOrchestratorProvider);
    final personaId =
        custom.personaId ?? linkedPersonaIdForPet(pet.id) ?? profile.activePersonaId;
    final addressing = profile.useCustomPronouns
        ? PersonaAddressing(
            userPronoun: profile.userPronoun,
            companionPronoun: profile.companionPronoun,
            greetingCall: profile.nickname,
            shortTag: '${profile.companionPronoun} – ${profile.userPronoun}',
          )
        : resolvePersonaAddressing(
            personaId: personaId,
            userGender: profile.userGender,
            userAge: profile.userAge,
            nickname: profile.nickname,
          );
    await db.updateProfile(
      UserProfilesCompanion(
        activePetId: Value(pet.id),
        activePersonaId: Value(personaId),
        userPronoun: Value(addressing.userPronoun),
        companionPronoun: Value(addressing.companionPronoun),
      ),
    );
    await orchestrator.syncIdleOverlay();
    await orchestrator.triggerCompanion(
      triggerReason: 'tap_random',
      explanation: 'Bạn vừa chuyển sang ${custom.customDisplayName ?? pet.name}',
      expression: 'happy',
      bypassGuardrails: true,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.redawn;
    final profile = ref.watch(userProfileProvider).asData?.value;
    final personas = ref.watch(personasProvider).asData?.value ?? const [];
    final pets = ref.watch(petsProvider).asData?.value ?? const [];
    final customMap = ref.watch(petCustomizationsProvider);
    final activeVoice = ref.watch(activeVoiceProfileProvider);
    final activeCustom = ref.watch(activePetCustomizationProvider);
    final audio = ref.read(audioAgentProvider);
    final interactions =
        ref.watch(recentInteractionsProvider).asData?.value ?? const [];

    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final db = ref.read(appDatabaseProvider);
    final activePet = pets.where((p) => p.id == profile.activePetId).firstOrNull;
    final activePersona =
        personas.where((p) => p.id == profile.activePersonaId).firstOrNull;
    final activeSprites = CompanionOrchestrator.resolvePetSpritesSync(activePet);
    final activePetName = activeCustom.customDisplayName?.trim().isNotEmpty == true
        ? activeCustom.customDisplayName!.trim()
        : (activePet?.name ?? 'Linh');

    final effectiveAddr = profile.useCustomPronouns
        ? PersonaAddressing(
            userPronoun: profile.userPronoun,
            companionPronoun: profile.companionPronoun,
            greetingCall: profile.nickname,
            shortTag: '${profile.companionPronoun} – ${profile.userPronoun}',
          )
        : resolvePersonaAddressing(
            personaId: profile.activePersonaId,
            userGender: profile.userGender,
            userAge: profile.userAge,
            nickname: profile.nickname,
          );

    return Scaffold(
      backgroundColor: Colors.transparent,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: EdgeInsets.fromLTRB(
            16,
            12,
            16,
            GlassFloatingNavBar.clearanceFor(context),
          ),
          children: [
            Text(
              'Bạn đồng hành & Giọng nói',
              style: TextStyle(
                fontFamily: t.displayFontFamily,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: t.textPrimary,
              ),
            ),
            const SizedBox(height: 12),

            // Active Companion Unified Hero Glass Card
            if (activePet != null)
              ValueListenableBuilder<LipSyncSnapshot>(
                valueListenable: audio.lipSyncNotifier,
                builder: (context, lipSync, _) {
                  final speaking = lipSync.isSpeaking;
                  return GlassBubbleSurface(
                    enableBlur: true,
                    blurSigma: 18,
                    borderRadius: 28,
                    highlighted: true,
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        PetCharacterView(
                          imagePath: CompanionOrchestrator.resolvePetImagePathSync(
                            petRow: activePet,
                            expression: 'idle',
                          ),
                          talkSmallImagePath: activePet.isCustom
                              ? null
                              : activeSprites['talk_small'],
                          talkMidImagePath: activePet.isCustom
                              ? null
                              : activeSprites['talk_mid'],
                          talkImagePath:
                              activePet.isCustom ? null : activeSprites['talk'],
                          blinkImagePath:
                              activePet.isCustom ? null : activeSprites['blink'],
                          waveImagePath:
                              activePet.isCustom ? null : activeSprites['wave'],
                          winkImagePath:
                              activePet.isCustom ? null : activeSprites['wink'],
                          lipSyncEnvelope: lipSync.envelope,
                          lipSyncFrameMs: lipSync.frameMs,
                          lipSyncStartedAtMs: lipSync.startedAtEpochMs,
                          isCustomFile: activePet.isCustom,
                          size: 102,
                          isSpeaking: speaking,
                          animationStyle: activeCustom.animationStyle ??
                              defaultAnimationStyleForPet(activePet.id),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                activePetName,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontFamily: t.displayFontFamily,
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: t.textPrimary,
                                ),
                              ),
                              const SizedBox(height: 4),
                              GlassPillBadge(
                                tintColor: t.primary.withValues(alpha: 0.14),
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      activeCustom.strictVoiceLock
                                          ? Icons.lock_rounded
                                          : Icons.lock_open_rounded,
                                      size: 12,
                                      color: t.primary,
                                    ),
                                    const SizedBox(width: 4),
                                    Flexible(
                                      child: Text(
                                        activeVoice.displayName,
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                        style: TextStyle(
                                          fontSize: 11.2,
                                          fontWeight: FontWeight.w700,
                                          color: t.textPrimary,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 4),
                              Text(
                                'Xưng hô: ${effectiveAddr.shortTag} · ${activeCustom.strictVoiceLock ? "Đồng bộ tuyệt đối" : "Linh hoạt"}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 11.5,
                                  color: t.textSecondary,
                                ),
                              ),
                              const SizedBox(height: 8),
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  FilledButton.tonalIcon(
                                    onPressed: () {
                                      PetCustomizerSheet.show(
                                        context,
                                        pet: activePet,
                                        initialCustomization: activeCustom,
                                        personas: personas,
                                        isCurrentlyActive: true,
                                      );
                                    },
                                    style: FilledButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    icon: const Icon(Icons.tune_rounded, size: 16),
                                    label: const Text('Tuỳ biến'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      if (speaking) {
                                        unawaited(audio.stopVoicePreview());
                                      } else {
                                        unawaited(
                                          audio.previewVoice(activeVoice),
                                        );
                                      }
                                    },
                                    style: OutlinedButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    icon: Icon(
                                      speaking
                                          ? Icons.stop_rounded
                                          : Icons.volume_up_rounded,
                                      size: 16,
                                    ),
                                    label: Text(speaking ? 'Dừng' : 'Nghe'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const CompanionChatScreen(),
                                        ),
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    icon: const Icon(
                                      Icons.forum_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Tâm sự'),
                                  ),
                                  OutlinedButton.icon(
                                    onPressed: () {
                                      Navigator.of(context).push(
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              const RadioPlayerScreen(),
                                        ),
                                      );
                                    },
                                    style: OutlinedButton.styleFrom(
                                      visualDensity: VisualDensity.compact,
                                    ),
                                    icon: const Icon(
                                      Icons.radio_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Đài 20s'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            const SizedBox(height: 14),

            // Profile Card
            GlassBubbleSurface(
              borderRadius: 24,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Hồ sơ & Cách xưng hô',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      TextButton.icon(
                        onPressed: () => _editPronouns(context, profile),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Chỉnh sửa'),
                      ),
                    ],
                  ),
                  Text(
                    'Tên: ${profile.nickname}  ·  ${_genderLabel(profile.userGender)}, ${profile.userAge} tuổi',
                    style: TextStyle(
                      color: t.textPrimary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Xưng hô hiện tại: ${effectiveAddr.shortTag} (gọi: "${effectiveAddr.greetingCall}") · ${profile.useCustomPronouns ? 'Tùy chỉnh tay' : 'Tự động theo từng Pet'}',
                    style: TextStyle(fontSize: 12.8, color: t.textSecondary),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Unified Character & Voice Library
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Nhân vật / Pet (chạm để tuỳ biến giọng)',
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                ),
                const SizedBox(width: 8),
                TextButton.icon(
                  onPressed: () => _pickCustomPet(context),
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: const Text('Thêm GIF/Ảnh'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...pets.map((pet) {
              final custom = _customizationFor(pet, customMap, profile);
              final selected = profile.activePetId == pet.id;
              final voice = voiceProfileById(
                custom.voiceId ?? defaultVoiceIdForPet(pet.id),
              );
              final sprites = CompanionOrchestrator.resolvePetSpritesSync(pet);
              final displayName = custom.customDisplayName?.trim().isNotEmpty == true
                  ? custom.customDisplayName!.trim()
                  : pet.name;
              String subtitle = pet.isCustom
                  ? (CompanionOrchestrator.resolvePetImagePathSync(
                            petRow: pet,
                            expression: 'idle',
                          ).toLowerCase().endsWith('.gif')
                      ? 'Ảnh động GIF cá nhân'
                      : 'Ảnh Pet tự tải lên')
                  : 'Có biểu cảm chớp mắt & nhép miệng';
              try {
                final m = jsonDecode(pet.configJson) as Map<String, dynamic>;
                final rawSub = (m['subtitle'] as String?) ?? '';
                if (rawSub.isNotEmpty) subtitle = rawSub;
              } catch (_) {}

              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: GlassBubbleSurface(
                  borderRadius: 24,
                  highlighted: selected,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 10,
                  ),
                  onTap: () {
                    PetCustomizerSheet.show(
                      context,
                      pet: pet,
                      initialCustomization: custom,
                      personas: personas,
                      isCurrentlyActive: selected,
                    );
                  },
                  child: Row(
                    children: [
                      PetCharacterView(
                        imagePath: CompanionOrchestrator.resolvePetImagePathSync(
                          petRow: pet,
                          expression: 'idle',
                        ),
                        talkSmallImagePath:
                            pet.isCustom ? null : sprites['talk_small'],
                        talkMidImagePath:
                            pet.isCustom ? null : sprites['talk_mid'],
                        talkImagePath: pet.isCustom ? null : sprites['talk'],
                        blinkImagePath: pet.isCustom ? null : sprites['blink'],
                        waveImagePath: pet.isCustom ? null : sprites['wave'],
                        winkImagePath: pet.isCustom ? null : sprites['wink'],
                        isCustomFile: pet.isCustom,
                        size: 66,
                        animationStyle: custom.animationStyle ??
                            defaultAnimationStyleForPet(pet.id),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Flexible(
                                  child: Text(
                                    displayName,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                      fontSize: 15,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                                if (selected) ...[
                                  const SizedBox(width: 6),
                                  Icon(
                                    Icons.check_circle_rounded,
                                    size: 16,
                                    color: t.primary,
                                  ),
                                ],
                              ],
                            ),
                            const SizedBox(height: 2),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                fontSize: 12,
                                color: t.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 5),
                            GlassPillBadge(
                              tintColor: t.secondary.withValues(alpha: 0.14),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                                vertical: 2,
                              ),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(
                                    custom.strictVoiceLock
                                        ? Icons.lock_outline_rounded
                                        : Icons.graphic_eq_rounded,
                                    size: 11,
                                    color: t.secondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Flexible(
                                    child: Text(
                                      'Giọng: ${voice.shortName} · ${voice.accentTag}',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                        fontSize: 10.8,
                                        fontWeight: FontWeight.w600,
                                        color: t.textPrimary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 6),
                      Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (!selected)
                            FilledButton.tonal(
                              style: FilledButton.styleFrom(
                                visualDensity: VisualDensity.compact,
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 4,
                                ),
                              ),
                              onPressed: () => _activatePet(pet, custom, profile),
                              child: const Text(
                                'Dùng',
                                style: TextStyle(fontSize: 12),
                              ),
                            ),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              IconButton(
                                tooltip: 'Tuỳ biến giọng & biểu cảm',
                                visualDensity: VisualDensity.compact,
                                icon: Icon(
                                  Icons.tune_rounded,
                                  size: 18,
                                  color: t.primary,
                                ),
                                onPressed: () {
                                  PetCustomizerSheet.show(
                                    context,
                                    pet: pet,
                                    initialCustomization: custom,
                                    personas: personas,
                                    isCurrentlyActive: selected,
                                  );
                                },
                              ),
                              if (pet.isCustom)
                                IconButton(
                                  tooltip: 'Xóa Pet tự thêm',
                                  visualDensity: VisualDensity.compact,
                                  icon: Icon(
                                    Icons.delete_outline_rounded,
                                    size: 18,
                                    color: t.textSecondary,
                                  ),
                                  onPressed: () async {
                                    await (db.delete(db.installedPets)
                                          ..where((r) => r.id.equals(pet.id)))
                                        .go();
                                    if (selected) {
                                      await db.updateProfile(
                                        const UserProfilesCompanion(
                                          activePetId: Value('gentle_female'),
                                          activePersonaId: Value('gentle_female'),
                                        ),
                                      );
                                      await ref
                                          .read(companionOrchestratorProvider)
                                          .syncIdleOverlay();
                                    }
                                  },
                                ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              );
            }),

            const SizedBox(height: 6),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Kịch bản lời thoại riêng',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton(
                  onPressed: activePersona == null
                      ? null
                      : () => _editCustomLine(context, activePersona),
                  child: const Text('+ Thêm câu thoại'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            GlassBubbleSurface(
              borderRadius: 24,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => const RoutineEditorScreen(),
                  ),
                );
              },
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              child: Row(
                children: [
                  CircleAvatar(
                    backgroundColor: t.secondary.withValues(alpha: 0.18),
                    foregroundColor: t.textPrimary,
                    child: const Icon(Icons.schedule_rounded),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Lịch trình hằng ngày',
                          style: TextStyle(fontWeight: FontWeight.w700),
                        ),
                        Text(
                          'Cài giờ ngủ, giờ tập trung để app hiểu đúng nhịp sống của bạn',
                          style: TextStyle(
                            fontSize: 12.5,
                            color: t.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const Icon(Icons.chevron_right_rounded),
                ],
              ),
            ),
            const SizedBox(height: 16),
            GlassBubbleSurface(
              borderRadius: 24,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Expanded(
                        child: Text(
                          'Nhật ký thấu hiểu & Quyền tín hiệu',
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      TextButton(
                        onPressed: () async {
                          await db.resetEmpathyLearning();
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Đã đặt lại dữ liệu học thói quen cá nhân',
                                ),
                              ),
                            );
                          }
                        },
                        child: const Text('Đặt lại'),
                      ),
                    ],
                  ),
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Theo dõi nhịp báo thức'),
                      value: profile.signalAlarmEnabled,
                      onChanged: (v) => db.updateProfile(
                        UserProfilesCompanion(signalAlarmEnabled: Value(v)),
                      ),
                    ),
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Theo dõi áp lực To-do'),
                      value: profile.signalTodoEnabled,
                      onChanged: (v) => db.updateProfile(
                        UserProfilesCompanion(signalTodoEnabled: Value(v)),
                      ),
                    ),
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Phát hiện thức khuya quá giờ ngủ'),
                      value: profile.signalLateNightEnabled,
                      onChanged: (v) => db.updateProfile(
                        UserProfilesCompanion(signalLateNightEnabled: Value(v)),
                      ),
                    ),
                    SwitchListTile(
                      dense: true,
                      contentPadding: EdgeInsets.zero,
                      title: const Text('Phản hồi Mood Check-in'),
                      value: profile.signalMoodEnabled,
                      onChanged: (v) => db.updateProfile(
                        UserProfilesCompanion(signalMoodEnabled: Value(v)),
                      ),
                    ),
                    const Divider(),
                    if (interactions.isEmpty)
                      Text(
                        'Chưa có tương tác chủ động nào được ghi lại.',
                        style: TextStyle(fontSize: 13, color: t.textSecondary),
                      )
                    else
                      ...interactions.take(5).map((item) => Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Text(
                              '• ${item.explanation.isNotEmpty ? item.explanation : item.triggerReason} (${item.feedback})',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: t.textSecondary,
                              ),
                            ),
                          )),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _editPronouns(
    BuildContext context,
    UserProfile profile,
  ) async {
    final nickCtrl = TextEditingController(text: profile.nickname);
    final userCtrl = TextEditingController(text: profile.userPronoun);
    final compCtrl = TextEditingController(text: profile.companionPronoun);
    var gender = profile.userGender;
    var age = profile.userAge.clamp(10, 99);
    var autoMode = !profile.useCustomPronouns;

    try {
      await showDialog<void>(
        context: context,
        builder: (ctx) => StatefulBuilder(
          builder: (ctx, setDialogState) {
          final preview = resolvePersonaAddressing(
            personaId: profile.activePersonaId,
            userGender: gender,
            userAge: age,
            nickname: nickCtrl.text.trim().isEmpty
                ? 'Bạn'
                : nickCtrl.text.trim(),
          );
          return AlertDialog(
            title: const Text('Hồ sơ & Xưng hô'),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextField(
                    controller: nickCtrl,
                    onChanged: (_) => setDialogState(() {}),
                    decoration: const InputDecoration(labelText: 'Tên của bạn'),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'Giới tính',
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 6,
                    children: [
                      ChoiceChip(
                        label: const Text('Nam'),
                        selected: gender == 'male',
                        onSelected: (_) =>
                            setDialogState(() => gender = 'male'),
                      ),
                      ChoiceChip(
                        label: const Text('Nữ'),
                        selected: gender == 'female',
                        onSelected: (_) =>
                            setDialogState(() => gender = 'female'),
                      ),
                      ChoiceChip(
                        label: const Text('Khác'),
                        selected: gender == 'other',
                        onSelected: (_) =>
                            setDialogState(() => gender = 'other'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text(
                        'Tuổi:',
                        style: TextStyle(
                            fontSize: 13, fontWeight: FontWeight.w600),
                      ),
                      const Spacer(),
                      IconButton(
                        icon: const Icon(Icons.remove_circle_outline),
                        onPressed:
                            age > 10 ? () => setDialogState(() => age--) : null,
                      ),
                      Text(
                        '$age',
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      IconButton(
                        icon: const Icon(Icons.add_circle_outline),
                        onPressed:
                            age < 99 ? () => setDialogState(() => age++) : null,
                      ),
                    ],
                  ),
                  SwitchListTile(
                    dense: true,
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Tự động đổi xưng hô theo từng Pet'),
                    subtitle: Text(
                      autoMode
                          ? 'Hiện tại: ${preview.shortTag} (gọi: "${preview.greetingCall}")'
                          : 'Đang dùng xưng hô tự nhập',
                      style: const TextStyle(fontSize: 12),
                    ),
                    value: autoMode,
                    onChanged: (v) => setDialogState(() => autoMode = v),
                  ),
                  if (!autoMode) ...[
                    const SizedBox(height: 8),
                    TextField(
                      controller: compCtrl,
                      decoration: const InputDecoration(
                        labelText: 'AI tự xưng (mình/anh/tôi/Mochi)',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: userCtrl,
                      decoration: const InputDecoration(
                        labelText: 'AI gọi bạn (bạn/em/cậu chủ/cô chủ)',
                      ),
                    ),
                  ],
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text('Hủy'),
              ),
              FilledButton(
                onPressed: () async {
                  final nick = nickCtrl.text.trim().isEmpty
                      ? 'Bạn'
                      : nickCtrl.text.trim();
                  final autoAddr = resolvePersonaAddressing(
                    personaId: profile.activePersonaId,
                    userGender: gender,
                    userAge: age,
                    nickname: nick,
                  );
                  await ref.read(appDatabaseProvider).updateProfile(
                        UserProfilesCompanion(
                          nickname: Value(nick),
                          userGender: Value(gender),
                          userAge: Value(age),
                          useCustomPronouns: Value(!autoMode),
                          companionPronoun: Value(
                            autoMode
                                ? autoAddr.companionPronoun
                                : (compCtrl.text.trim().isEmpty
                                    ? 'mình'
                                    : compCtrl.text.trim()),
                          ),
                          userPronoun: Value(
                            autoMode
                                ? autoAddr.userPronoun
                                : (userCtrl.text.trim().isEmpty
                                    ? 'bạn'
                                    : userCtrl.text.trim()),
                          ),
                        ),
                      );
                  await ref
                      .read(companionOrchestratorProvider)
                      .syncIdleOverlay();
                  if (ctx.mounted) Navigator.pop(ctx);
                },
                child: const Text('Lưu'),
              ),
            ],
          );
        },
      ),
    );
    } finally {
      Future<void>.delayed(const Duration(milliseconds: 350), () {
        nickCtrl.dispose();
        userCtrl.dispose();
        compCtrl.dispose();
      });
    }
  }

  Future<void> _editCustomLine(
    BuildContext context,
    InstalledPersona persona,
  ) async {
    final lineCtrl = TextEditingController();
    try {
      await showDialog<void>(
        context: context,
        builder: (ctx) => AlertDialog(
        title: Text('Thêm câu thoại cho ${persona.name}'),
        content: TextField(
          controller: lineCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText:
                'Ví dụ: Cố lên {greeting_call}, chỉ còn {pending_count} việc thôi!',
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              final txt = lineCtrl.text.trim();
              if (txt.isEmpty) return;
              final cfg =
                  jsonDecode(persona.configJson) as Map<String, dynamic>;
              final scripts =
                  (cfg['scripts'] as Map<String, dynamic>?) ?? {};
              final list =
                  List<String>.from((scripts['tap_random'] as List?) ?? []);
              list.insert(0, txt);
              scripts['tap_random'] = list;
              cfg['scripts'] = scripts;

              final db = ref.read(appDatabaseProvider);
              await (db.update(db.installedPersonas)
                    ..where((r) => r.id.equals(persona.id)))
                  .write(
                InstalledPersonasCompanion(
                  configJson: Value(jsonEncode(cfg)),
                ),
              );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Thêm câu'),
          ),
        ],
      ),
    );
    } finally {
      Future<void>.delayed(
        const Duration(milliseconds: 350),
        lineCtrl.dispose,
      );
    }
  }

  Future<void> _pickCustomPet(BuildContext context) async {
    try {
      final files = await FilePicker.pickFiles(
        type: FileType.image,
      );
      if (files.isEmpty || files.first.path == null) return;
      final sourcePath = files.first.path!;
      final persistedPath = await persistPickedImage(
        sourcePath,
        subfolder: 'pets',
      );
      final id = 'custom_pet_${DateTime.now().millisecondsSinceEpoch}';
      final rawName = files.first.name.replaceAll(RegExp(r'\.[^.]+$'), '').trim();
      final petName = rawName.isNotEmpty && rawName.length <= 24 ? rawName : 'Pet của tôi';
      final db = ref.read(appDatabaseProvider);
      await db.into(db.installedPets).insert(
            InstalledPetsCompanion.insert(
              id: id,
              name: petName,
              isBuiltin: const Value(false),
              isCustom: const Value(true),
              configJson: jsonEncode({
                'id': id,
                'name': petName,
                'subtitle': sourcePath.toLowerCase().endsWith('.gif')
                    ? 'Ảnh động GIF cá nhân'
                    : 'Ảnh Pet tự tải lên',
                'sprites': {'idle': persistedPath},
              }),
            ),
          );
      await ref.read(companionOrchestratorProvider).savePetCustomization(
            PetCustomization(
              petId: id,
              voiceId: defaultVoiceIdForPersona(
                (await db.getProfile()).activePersonaId,
              ),
              personaId: (await db.getProfile()).activePersonaId,
              animationStyle: 'gentle',
              strictVoiceLock: true,
            ),
            setActive: true,
          );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Đã thêm "$petName" — chạm vào thẻ nhân vật để chọn giọng riêng!',
            ),
          ),
        );
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Không thêm được ảnh/GIF Pet: $e')),
        );
      }
    }
  }
}
