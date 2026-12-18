import 'dart:convert';
import 'package:drift/drift.dart' hide Column;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';
import 'package:redawn/features/routine/routine_editor_screen.dart';

class CompanionScreen extends ConsumerWidget {
  const CompanionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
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
    final orchestrator = ref.read(companionOrchestratorProvider);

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
                          'Xưng hô & Tên gọi',
                          style: TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        const Spacer(),
                        TextButton.icon(
                          onPressed: () =>
                              _editPronouns(context, ref, profile),
                          icon: const Icon(Icons.edit_outlined, size: 18),
                          label: const Text('Chỉnh sửa'),
                        ),
                      ],
                    ),
                    Text(
                      'Tên bạn: ${profile.nickname}  ·  Xưng hô: ${profile.companionPronoun} – ${profile.userPronoun}',
                      style: TextStyle(color: t.textSecondary),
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
                      _editCustomLine(context, ref, active);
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

              return Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: InkWell(
                  onTap: () async {
                    final userPronoun =
                        (cfg['defaultUserPronoun'] as String?) ?? 'bạn';
                    final compPronoun =
                        (cfg['defaultCompanionPronoun'] as String?) ?? 'mình';
                    await db.updateProfile(
                      UserProfilesCompanion(
                        activePersonaId: Value(persona.id),
                        userPronoun: Value(userPronoun),
                        companionPronoun: Value(compPronoun),
                      ),
                    );
                    await orchestrator.triggerCompanion(
                      triggerReason: 'tap_random',
                      explanation: 'Bạn vừa chuyển sang ${persona.name}',
                      expression: 'happy',
                      bypassGuardrails: true,
                    );
                  },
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
                              Text(
                                persona.name,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15.5,
                                ),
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
                            ],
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
            const SizedBox(height: 14),
            Row(
              children: [
                const Text(
                  'Hình ảnh Pet hiển thị (Phối tự do)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                ),
                const Spacer(),
                TextButton.icon(
                  onPressed: () => _pickCustomPet(context, ref),
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: const Text('Ảnh từ máy'),
                ),
              ],
            ),
            const SizedBox(height: 8),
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
                    onTap: () async {
                      await db.updateProfile(
                        UserProfilesCompanion(activePetId: Value(pet.id)),
                      );
                      await orchestrator.syncIdleOverlay();
                    },
                    borderRadius: BorderRadius.circular(t.cardRadius),
                    child: Container(
                      width: 106,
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
    WidgetRef ref,
    UserProfile profile,
  ) async {
    final nickCtrl = TextEditingController(text: profile.nickname);
    final userCtrl = TextEditingController(text: profile.userPronoun);
    final compCtrl = TextEditingController(text: profile.companionPronoun);

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Tên & Xưng hô'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nickCtrl,
              decoration: const InputDecoration(labelText: 'Tên của bạn'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: compCtrl,
              decoration:
                  const InputDecoration(labelText: 'AI tự xưng (mình/em/tôi)'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: userCtrl,
              decoration: const InputDecoration(
                labelText: 'AI gọi bạn (bạn/anh/cậu chủ)',
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Hủy'),
          ),
          FilledButton(
            onPressed: () async {
              await ref.read(appDatabaseProvider).updateProfile(
                    UserProfilesCompanion(
                      nickname: Value(
                        nickCtrl.text.trim().isEmpty
                            ? 'Bạn'
                            : nickCtrl.text.trim(),
                      ),
                      companionPronoun: Value(
                        compCtrl.text.trim().isEmpty
                            ? 'mình'
                            : compCtrl.text.trim(),
                      ),
                      userPronoun: Value(
                        userCtrl.text.trim().isEmpty
                            ? 'bạn'
                            : userCtrl.text.trim(),
                      ),
                    ),
                  );
              if (ctx.mounted) Navigator.pop(ctx);
            },
            child: const Text('Lưu'),
          ),
        ],
      ),
    );
  }

  Future<void> _editCustomLine(
    BuildContext context,
    WidgetRef ref,
    InstalledPersona persona,
  ) async {
    final lineCtrl = TextEditingController();
    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text('Thêm câu thoại cho ${persona.name}'),
        content: TextField(
          controller: lineCtrl,
          maxLines: 3,
          decoration: const InputDecoration(
            hintText:
                'Ví dụ: Cố lên {nickname}, chỉ còn {pending_count} việc thôi!',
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
  }

  Future<void> _pickCustomPet(BuildContext context, WidgetRef ref) async {
    final picker = ImagePicker();
    final file = await picker.pickImage(source: ImageSource.gallery);
    if (file == null) return;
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
              'sprites': {'idle': file.path},
            }),
          ),
        );
    await db.updateProfile(UserProfilesCompanion(activePetId: Value(id)));
    await ref.read(companionOrchestratorProvider).syncIdleOverlay();
  }
}
