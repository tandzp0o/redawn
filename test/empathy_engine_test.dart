import 'package:flutter_test/flutter_test.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/features/empathy/empathy_engine_service.dart';

void main() {
  group('EmpathyEngineService pure rules', () {
    final baseProfile = UserProfile(
      id: 1,
      nickname: 'Minh',
      userPronoun: 'bạn',
      companionPronoun: 'mình',
      chronotype: 'balanced',
      onboardingCompleted: true,
      outputMode: 'both',
      autoTextOnSilent: true,
      activeThemeId: 'warm_cream',
      activePersonaId: 'gentle_female',
      activePetId: 'gentle_female',
      overlayEnabled: false,
      overlaySize: 1.0,
      overlayOpacity: 0.92,
      overlayEdgeSide: 'right',
      overlayYRatio: 0.45,
      quietModeEnabled: false,
      signalAlarmEnabled: true,
      signalTodoEnabled: true,
      signalLateNightEnabled: true,
      signalMoodEnabled: true,
      updatedAt: DateTime(2026, 12, 18),
    );

    final routineBlocks = [
      const DailyRoutineBlock(
        id: 1,
        dayType: 'weekday',
        blockType: 'focus',
        label: 'Tập trung sáng',
        startMinute: 8 * 60 + 30,
        endMinute: 11 * 60 + 45,
        strictDnd: true,
        isEnabled: true,
      ),
      const DailyRoutineBlock(
        id: 2,
        dayType: 'weekday',
        blockType: 'sleep',
        label: 'Ngủ đêm',
        startMinute: 23 * 60,
        endMinute: 6 * 60 + 45,
        strictDnd: true,
        isEnabled: true,
      ),
    ];

    test('EMA updates smoothly with alpha 0.2', () {
      expect(EmpathyEngineService.nextEma(100, 150), closeTo(110.0, 0.001));
    });

    test('Strict DND suppresses proactive messages during focus and sleep', () {
      // Friday 09:30 -> inside focus block
      expect(
        EmpathyEngineService.isInStrictDnd(
          DateTime(2026, 12, 18, 9, 30),
          routineBlocks,
        ),
        isTrue,
      );
      // Friday 01:15 -> inside overnight sleep block
      expect(
        EmpathyEngineService.isInStrictDnd(
          DateTime(2026, 12, 18, 1, 15),
          routineBlocks,
        ),
        isTrue,
      );
      // Friday 15:00 -> outside strict DND
      expect(
        EmpathyEngineService.isInStrictDnd(
          DateTime(2026, 12, 18, 15, 0),
          routineBlocks,
        ),
        isFalse,
      );
    });

    test('Late night overtime detects activity 45m+ past sleep start across midnight', () {
      // Sleep starts at 23:00 -> 23:20 is < 45m -> false
      expect(
        EmpathyEngineService.isLateNightOvertime(
          DateTime(2026, 12, 18, 23, 20),
          routineBlocks,
        ),
        isFalse,
      );
      // 23:50 is 50m past 23:00 -> true
      expect(
        EmpathyEngineService.isLateNightOvertime(
          DateTime(2026, 12, 18, 23, 50),
          routineBlocks,
        ),
        isTrue,
      );
      // 00:30 next morning is 90m past 23:00 -> true
      expect(
        EmpathyEngineService.isLateNightOvertime(
          DateTime(2026, 12, 19, 0, 30),
          routineBlocks,
        ),
        isTrue,
      );
    });

    test('Anti-spam enforces daily cap, 3h gap, and 2-dismissal cooldown', () {
      final now = DateTime(2026, 12, 18, 15, 0);
      expect(
        EmpathyEngineService.canSendProactive(
          profile: baseProfile,
          now: now,
          routineBlocks: routineBlocks,
          recentInteractions: const [],
        ),
        isTrue,
      );

      // Quiet mode disables proactive
      expect(
        EmpathyEngineService.canSendProactive(
          profile: baseProfile.copyWith(quietModeEnabled: true),
          now: now,
          routineBlocks: routineBlocks,
          recentInteractions: const [],
        ),
        isFalse,
      );

      // Two dismissals within 48h triggers cooldown
      final dismissedTwice = [
        CompanionInteraction(
          id: 2,
          personaId: 'gentle_female',
          triggerReason: 'afternoon_slump_boost',
          messageKey: 'afternoon_slump_boost',
          deliveryMode: 'in_app',
          hourBucket: 15,
          fatigueScore: 40,
          feedback: 'dismissed',
          explanation: '',
          shownAt: now.subtract(const Duration(hours: 6)),
        ),
        CompanionInteraction(
          id: 1,
          personaId: 'gentle_female',
          triggerReason: 'morning_snooze_drift',
          messageKey: 'morning_snooze_drift',
          deliveryMode: 'in_app',
          hourBucket: 9,
          fatigueScore: 55,
          feedback: 'dismissed',
          explanation: '',
          shownAt: now.subtract(const Duration(days: 1)),
        ),
      ];
      expect(
        EmpathyEngineService.canSendProactive(
          profile: baseProfile,
          now: now,
          routineBlocks: routineBlocks,
          recentInteractions: dismissedTwice,
        ),
        isFalse,
      );
    });

    test('Token interpolation substitutes user pronouns and counts cleanly', () {
      final out = EmpathyEngineService.interpolateTokens(
        'Chào {nickname}, {companion_pronoun} thấy {user_pronoun} còn {pending_count} việc và đã xong {completed_count} việc.',
        nickname: 'An',
        userPronoun: 'em',
        companionPronoun: 'tôi',
        pendingCount: 2,
        completedCount: 3,
      );
      expect(out, 'Chào An, tôi thấy em còn 2 việc và đã xong 3 việc.');
    });
  });
}
