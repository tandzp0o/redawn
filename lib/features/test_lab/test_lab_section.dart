import 'package:drift/drift.dart' hide Column;
import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/theme/redawn_theme_tokens.dart';
import 'package:redawn/features/alarm/morning_briefing_screen.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';

class TestLabSection extends ConsumerWidget {
  const TestLabSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = context.redawn;
    final orchestrator = ref.read(companionOrchestratorProvider);
    final display = ref.read(companionDisplayProvider);
    final alarmEngine = ref.read(alarmEngineProvider);
    final db = ref.read(appDatabaseProvider);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.science_outlined, color: t.primary),
                const SizedBox(width: 8),
                const Expanded(
                  child: Text(
                    'Phòng Thử Nghiệm (Test Lab)',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Kiểm tra nhanh Pet Overlay ngoài màn hình, giả lập phản hồi tâm lý và test chuông báo thức ngay mà không cần đợi.',
              style: TextStyle(fontSize: 12.5, color: t.textSecondary),
            ),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: () async {
                    final hasPerm = await display.hasOverlayPermission();
                    if (!hasPerm) {
                      final granted = await display.requestOverlayPermission();
                      if (!granted && context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Hãy bật quyền "Hiển thị trên ứng dụng khác" để xem Pet nổi ngoài màn hình chính.',
                            ),
                          ),
                        );
                        return;
                      }
                    }
                    await db.updateProfile(
                      const UserProfilesCompanion(overlayEnabled: Value(true)),
                    );
                    await orchestrator.syncIdleOverlay();
                    await orchestrator.triggerCompanion(
                      triggerReason: 'tap_random',
                      explanation: 'Thử nghiệm bong bóng truyện tranh từ Test Lab',
                      expression: 'happy',
                      bypassGuardrails: true,
                      sendToOverlay: true,
                    );
                  },
                  icon: const Icon(Icons.bubble_chart_outlined, size: 18),
                  label: const Text('Bật & Thử Bong bóng Pet'),
                ),
                OutlinedButton(
                  onPressed: () => orchestrator.triggerCompanion(
                    triggerReason: 'late_night_overtime',
                    explanation: 'Test Lab: Giả lập thức khuya quá giờ ngủ',
                    expression: 'strict',
                    fatigueScore: 70,
                    microActionLabel: 'Dời 2 việc nhẹ sang mai',
                    microActionType: 'reschedule_light',
                    bypassGuardrails: true,
                  ),
                  child: const Text('Giả lập Thức khuya'),
                ),
                OutlinedButton(
                  onPressed: () => orchestrator.triggerCompanion(
                    triggerReason: 'morning_snooze_drift',
                    explanation: 'Test Lab: Giả lập Snooze 3 lần buổi sáng',
                    expression: 'comforting',
                    fatigueScore: 60,
                    bypassGuardrails: true,
                  ),
                  child: const Text('Giả lập Snooze 3 lần'),
                ),
                OutlinedButton(
                  onPressed: () => orchestrator.triggerCompanion(
                    triggerReason: 'heavy_task_completed',
                    explanation: 'Test Lab: Giả lập hoàn thành việc nặng',
                    expression: 'cheering',
                    fatigueScore: 10,
                    bypassGuardrails: true,
                  ),
                  child: const Text('Giả lập Xong việc nặng'),
                ),
                OutlinedButton(
                  onPressed: () => orchestrator.triggerCompanion(
                    triggerReason: 'comeback_after_absence',
                    explanation: 'Test Lab: Giả lập quay lại sau 3 ngày nghỉ',
                    expression: 'comforting',
                    fatigueScore: 40,
                    bypassGuardrails: true,
                  ),
                  child: const Text('Giả lập Quay lại'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    final profile = await db.getProfile();
                    await alarmEngine.scheduleQuickTestAlarm(
                      delay: const Duration(seconds: 10),
                      notificationIcon:
                          notificationSmallIconForPet(profile.activePetId),
                      iconColor: t.primary,
                    );
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Đã đặt báo thức thử nghiệm — sẽ đổ chuông sau 10 giây!',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.alarm_on_rounded, size: 18),
                  label: const Text('Test Chuông sau 10s'),
                ),
                OutlinedButton.icon(
                  onPressed: () async {
                    await orchestrator.sendTestPetNotification();
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Đã gửi thông báo mang Logo Pet đang chọn!',
                          ),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.notifications_active_outlined, size: 18),
                  label: const Text('Thử Thông báo Logo Pet'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const MorningBriefingScreen(),
                      ),
                    );
                  },
                  icon: const Icon(Icons.record_voice_over_outlined, size: 18),
                  label: const Text('Nghe Morning Briefing'),
                ),
                OutlinedButton.icon(
                  onPressed: () {
                    final voice = ref.read(activeVoiceProfileProvider);
                    ref.read(audioAgentProvider).previewVoice(voice);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(
                        content: Text(
                          'Đang thử giọng ${voice.shortName} & đồng bộ nhép miệng!',
                        ),
                        duration: const Duration(seconds: 2),
                      ),
                    );
                  },
                  icon: const Icon(Icons.animation_rounded, size: 18),
                  label: const Text('Thử nhép miệng khi nói'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
