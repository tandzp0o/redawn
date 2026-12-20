import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/media_storage.dart';
import 'package:redawn/core/services/voice_clip_registry.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';
import 'package:redawn/features/routine/routine_editor_screen.dart';

class CompanionScreen extends ConsumerStatefulWidget {
  const CompanionScreen({super.key});

  @override
  ConsumerState<CompanionScreen> createState() => _CompanionScreenState();
}

class _CompanionScreenState extends ConsumerState<CompanionScreen> {
  bool _syncPetAndPersona = true;

  String _genderLabel(String code) {
    return switch (code) {
      'male' => 'Nam',
      'female' => 'Nữ',
      'other' => 'Khác',
      _ => 'Chưa chọn',
    };
  }

  Future<void> _selectPersona(
    InstalledPersona persona,
    UserProfile profile,
  ) async {
    final db = ref.read(appDatabaseProvider);
    final orchestrator = ref.read(companionOrchestratorProvider);

    final addressing = profile.useCustomPronouns
        ? PersonaAddressing(
            userPronoun: profile.userPronoun,
            companionPronoun: profile.companionPronoun,
            greetingCall: profile.nickname,
            shortTag: '${profile.companionPronoun} – ${profile.userPronoun}',
          )
        : resolvePersonaAddressing(
            personaId: persona.id,
            userGender: profile.userGender,
            userAge: profile.userAge,
            nickname: profile.nickname,
          );

    await db.updateProfile(
      UserProfilesCompanion(
        activePersonaId: Value(persona.id),
        activePetId: _syncPetAndPersona
            ? Value(linkedPetIdForPersona(persona.id))
            : const Value.absent(),
        userPronoun: Value(addressing.userPronoun),
        companionPronoun: Value(addressing.companionPronoun),
      ),
    );
    await orchestrator.syncIdleOverlay();
    await orchestrator.triggerCompanion(
      triggerReason: 'tap_random',
      explanation: 'Bạn vừa chuyển sang ${persona.name}',
      expression: 'happy',
      bypassGuardrails: true,
    );
  }

  Future<void> _selectPet(
    InstalledPet pet,
    UserProfile profile,
  ) async {
    final db = ref.read(appDatabaseProvider);
    final orchestrator = ref.read(companionOrchestratorProvider);
    final linkedPersonaId = _syncPetAndPersona ? linkedPersonaIdForPet(pet.id) : null;

    if (linkedPersonaId != null) {
      final addressing = profile.useCustomPronouns
          ? PersonaAddressing(
              userPronoun: profile.userPronoun,
              companionPronoun: profile.companionPronoun,
              greetingCall: profile.nickname,
              shortTag: '${profile.companionPronoun} – ${profile.userPronoun}',
            )
          : resolvePersonaAddressing(
              personaId: linkedPersonaId,
              userGender: profile.userGender,
              userAge: profile.userAge,
              nickname: profile.nickname,
            );
      await db.updateProfile(
        UserProfilesCompanion(
          activePetId: Value(pet.id),
          activePersonaId: Value(linkedPersonaId),
          userPronoun: Value(addressing.userPronoun),
          companionPronoun: Value(addressing.companionPronoun),
        ),
      );
    } else {
      await db.updateProfile(
        UserProfilesCompanion(activePetId: Value(pet.id)),
      );
    }

    await orchestrator.syncIdleOverlay();
    await orchestrator.triggerCompanion(
      triggerReason: 'tap_random',
      explanation: 'Bạn vừa chọn ${pet.name}',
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
    final interactions =
        ref.watch(recentInteractionsProvider).asData?.value ?? const [];

    if (profile == null) {
      return const Center(child: CircularProgressIndicator());
    }

    final db = ref.read(appDatabaseProvider);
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
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 92),
          children: [
            Text(
              'Bạn đồng hành & Lịch trình',
              style: TextStyle(
                fontFamily: t.displayFontFamily,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                color: t.textPrimary,
              ),
            ),
            const SizedBox(height: 12),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Hồ sơ & Cách xưng hô',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () => _editPronouns(context, profile),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Chỉnh sửa'),
                        ),
                      ],
                    ),
                    Text(
                      'Tên: ${profile.nickname}  ·  ${_genderLabel(profile.userGender)}, ${profile.userAge} tuổi',
                      style: TextStyle(color: t.textPrimary, fontWeight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Xưng hô hiện tại: ${effectiveAddr.shortTag} (gọi: "${effectiveAddr.greetingCall}") · ${profile.useCustomPronouns ? 'Tùy chỉnh tay' : 'Tự động theo từng Pet'}',
                      style: TextStyle(fontSize: 13, color: t.textSecondary),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                const Text(
                  'Cá tính Bạn đồng hành / Quản gia',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton(
                  onPressed: () {
                    final active = personas
                        .where((p) => p.id == profile.activePersonaId)
                        .firstOrNull;
                    if (active != null) {
                      _editCustomLine(context, active);
                    }
                  },
                  child: const Text('+ Thêm câu thoại'),
                ),
              ],
            ),
            const SizedBox(height: 8),
            ...personas.map((persona) {
              final selected = profile.activePersonaId == persona.id;
              Map<String, dynamic> cfg = const {};
              try {
                cfg = jsonDecode(persona.configJson) as Map<String, dynamic>;
              } catch (_) {}
              final tagline = (cfg['tagline'] as String?) ?? '';
              final previewAddr = resolvePersonaAddressing(
                personaId: persona.id,
                userGender: profile.userGender,
                userAge: profile.userAge,
                nickname: profile.nickname,
              );

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () => _selectPersona(persona, profile),
                  borderRadius: BorderRadius.circular(t.cardRadius),
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: selected
                          ? t.primary.withValues(alpha: 0.12)
                          : t.surface,
                      borderRadius: BorderRadius.circular(t.cardRadius),
                      border: Border.all(
                        color: selected
                            ? t.primary
                            : t.textSecondary.withValues(alpha: 0.15),
                        width: selected ? 2 : 1,
                      ),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Flexible(
                                    child: Text(
                                      persona.name,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15.5,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 7,
                                      vertical: 2,
                                    ),
                                    decoration: BoxDecoration(
                                      color: t.primary.withValues(alpha: 0.10),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Text(
                                      previewAddr.shortTag,
                                      style: TextStyle(
                                        fontSize: 11,
                                        fontWeight: FontWeight.w700,
                                        color: t.primary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              if (tagline.isNotEmpty) ...[
                                const SizedBox(height: 3),
                                Text(
                                  tagline,
                                  style: TextStyle(
                                    fontSize: 12.5,
                                    color: t.textSecondary,
                                  ),
                                ),
                              ],
                              const SizedBox(height: 5),
                              Row(
                                children: [
                                  Icon(
                                    Icons.graphic_eq_rounded,
                                    size: 13.5,
                                    color: t.secondary,
                                  ),
                                  const SizedBox(width: 4),
                                  Expanded(
                                    child: Text(
                                      VoiceClipRegistry.metaForPersona(
                                        persona.id,
                                      ).shortLabel,
                                      style: TextStyle(
                                        fontSize: 11.3,
                                        fontWeight: FontWeight.w600,
                                        color: t.secondary,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          tooltip: 'Nghe thử giọng ${persona.name}',
                          visualDensity: VisualDensity.compact,
                          onPressed: () {
                            ref
                                .read(audioAgentProvider)
                                .playStudioSample(persona.id);
                          },
                          icon: Icon(
                            Icons.volume_up_rounded,
                            color: t.primary,
                            size: 20,
                          ),
                        ),
                        if (selected)
                          Icon(Icons.check_circle_rounded, color: t.primary),
                      ],
                    ),
                  ),
                ),
              );
            }),
            const SizedBox(height: 6),
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(
                color: t.primary.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: t.primary.withValues(alpha: 0.22)),
              ),
              child: Row(
                children: [
                  Icon(Icons.hearing_rounded, size: 16, color: t.primary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Mới: có sẵn 12 mẫu giọng nữ nhỏ nhắn VoxCPM2 (48 kHz) để nghe thử trong tab Giao diện → Âm thanh.',
                      style: TextStyle(fontSize: 11.8, color: t.textSecondary),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            Row(
              children: [
                const Expanded(
                  child: Text(
                    'Hình ảnh Pet (Logo thông báo theo Pet)',
                    style: TextStyle(fontSize: 15.5, fontWeight: FontWeight.w700),
                  ),
                ),
                TextButton.icon(
                  onPressed: () => _pickCustomPet(context),
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: const Text('Ảnh từ máy'),
                ),
              ],
            ),
            SwitchListTile(
              dense: true,
              contentPadding: EdgeInsets.zero,
              title: const Text('Đổi tính cách & giọng nói đi kèm Pet'),
              subtitle: const Text(
                'Tắt nếu muốn phối tự do hình Pet này với tính cách khác',
                style: TextStyle(fontSize: 12),
              ),
              value: _syncPetAndPersona,
              onChanged: (v) => setState(() => _syncPetAndPersona = v),
            ),
            const SizedBox(height: 6),
            SizedBox(
              height: 132,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: pets.length,
                separatorBuilder: (_, _) => const SizedBox(width: 10),
                itemBuilder: (context, idx) {
                  final pet = pets[idx];
                  final selected = profile.activePetId == pet.id;
                  String imgPath = 'assets/pets/gentle_female/idle.png';
                  try {
                    final m = jsonDecode(pet.configJson) as Map<String, dynamic>;
                    final sprites =
                        (m['sprites'] as Map<String, dynamic>?) ?? const {};
                    imgPath = (sprites['idle'] as String?) ?? imgPath;
                  } catch (_) {}

                  return InkWell(
                    onTap: () => _selectPet(pet, profile),
                    borderRadius: BorderRadius.circular(t.cardRadius),
                    child: Container(
                      width: 108,
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: selected
                            ? t.primary.withValues(alpha: 0.14)
                            : t.surface,
                        borderRadius: BorderRadius.circular(t.cardRadius),
                        border: Border.all(
                          color: selected
                              ? t.primary
                              : t.textSecondary.withValues(alpha: 0.15),
                          width: selected ? 2 : 1,
                        ),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          PetCharacterView(
                            imagePath: imgPath,
                            isCustomFile: pet.isCustom,
                            size: 74,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            pet.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: ListTile(
                leading: CircleAvatar(
                  backgroundColor: t.secondary.withValues(alpha: 0.18),
                  foregroundColor: t.textPrimary,
                  child: const Icon(Icons.schedule_rounded),
                ),
                title: const Text(
                  'Lịch trình hằng ngày',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: const Text(
                  'Cài giờ ngủ, giờ tập trung để app hiểu đúng nhịp sống của bạn',
                ),
                trailing: const Icon(Icons.chevron_right_rounded),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => const RoutineEditorScreen(),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Text(
                          'Nhật ký thấu hiểu & Quyền tín hiệu',
                          style: TextStyle(
                            fontSize: 15.5,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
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
                          child: const Text('Đặt lại học'),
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
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
    final persistedPath = await persistPickedImage(
      file.path,
      subfolder: 'pets',
    );
    final id = 'custom_pet_${DateTime.now().millisecondsSinceEpoch}';
    final db = ref.read(appDatabaseProvider);
    await db.into(db.installedPets).insert(
          InstalledPetsCompanion.insert(
            id: id,
            name: 'Pet của tôi',
            isBuiltin: const Value(false),
            isCustom: const Value(true),
            configJson: jsonEncode({
              'id': id,
              'name': 'Pet của tôi',
              'sprites': {'idle': persistedPath},
            }),
          ),
        );
    await db.updateProfile(UserProfilesCompanion(activePetId: Value(id)));
    await ref.read(companionOrchestratorProvider).syncIdleOverlay();
  }
}
