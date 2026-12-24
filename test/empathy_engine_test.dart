import 'package:flutter_test/flutter_test.dart';
import 'package:redawn/core/adapters/companion_display_adapter.dart';
import 'package:redawn/core/database/app_database.dart';
import 'package:redawn/core/providers/app_providers.dart';
import 'package:redawn/core/services/audio_agent_service.dart';
import 'package:redawn/core/services/offline_ai_voice_service.dart';
import 'package:redawn/features/empathy/empathy_engine_service.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';

void main() {
  group('EmpathyEngineService pure rules', () {
    final baseProfile = UserProfile(
      id: 1,
      nickname: 'Minh',
      userPronoun: 'bạn',
      companionPronoun: 'mình',
      userGender: 'male',
      userAge: 22,
      useCustomPronouns: false,
      chronotype: 'balanced',
      onboardingCompleted: true,
      outputMode: 'both',
      autoTextOnSilent: true,
      activeThemeId: 'warm_cream',
      activePersonaId: 'gentle_female',
      activePetId: 'gentle_female',
      petCustomizationsJson: '{}',
      radioBgmId: 'morning_piano',
      radioBgmVolume: 0.24,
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
        'Chào {greeting_call}, {companion_pronoun} thấy {user_pronoun} còn {pending_count} việc và đã xong {completed_count} việc.',
        nickname: 'An',
        userPronoun: 'em',
        companionPronoun: 'anh',
        greetingCall: 'em',
        pendingCount: 2,
        completedCount: 3,
      );
      expect(out, 'Chào em, anh thấy em còn 2 việc và đã xong 3 việc.');
    });

    test('resolvePersonaAddressing adapts naturally to gender, age, and persona', () {
      // Butler
      expect(
        resolvePersonaAddressing(
          personaId: 'attentive_butler',
          userGender: 'male',
          userAge: 26,
          nickname: 'Minh',
        ).userPronoun,
        'Cậu chủ',
      );
      expect(
        resolvePersonaAddressing(
          personaId: 'attentive_butler',
          userGender: 'female',
          userAge: 26,
          nickname: 'Lan',
        ).userPronoun,
        'Cô chủ',
      );
      expect(
        resolvePersonaAddressing(
          personaId: 'attentive_butler',
          userGender: 'male',
          userAge: 45,
          nickname: 'Hùng',
        ).userPronoun,
        'Ngài',
      );
      expect(
        resolvePersonaAddressing(
          personaId: 'attentive_butler',
          userGender: 'female',
          userAge: 45,
          nickname: 'Hương',
        ).userPronoun,
        'Phu nhân',
      );
      expect(
        resolvePersonaAddressing(
          personaId: 'attentive_butler',
          userGender: 'other',
          userAge: 21,
          nickname: 'An',
        ).userPronoun,
        'Chủ nhân',
      );

      // Cold CEO always addresses user as "em" and himself as "anh"
      for (final g in ['male', 'female', 'other']) {
        for (final age in [16, 21, 26, 45]) {
          final ceo = resolvePersonaAddressing(
            personaId: 'cold_ceo_male',
            userGender: g,
            userAge: age,
            nickname: 'Minh',
          );
          expect(ceo.userPronoun, 'em');
          expect(ceo.companionPronoun, 'anh');
          expect(ceo.greetingCall, 'em');
        }
      }

      // Linh & Na adapt by age/gender
      final linhForOlderMan = resolvePersonaAddressing(
        personaId: 'gentle_female',
        userGender: 'male',
        userAge: 26,
        nickname: 'Minh',
      );
      expect(linhForOlderMan.companionPronoun, 'em');
      expect(linhForOlderMan.userPronoun, 'anh');

      final naForTeen = resolvePersonaAddressing(
        personaId: 'cheerful_female',
        userGender: 'female',
        userAge: 16,
        nickname: 'Vy',
      );
      expect(naForTeen.companionPronoun, 'chị Na');
      expect(naForTeen.userPronoun, 'nhóc');

      // Mochi Cat
      final mochi = resolvePersonaAddressing(
        personaId: 'mochi_cat',
        userGender: 'male',
        userAge: 21,
        nickname: 'Minh',
      );
      expect(mochi.companionPronoun, 'Mochi');
      expect(mochi.userPronoun, 'sen');
    });

    test('CompanionBubblePayload round-trips topTodos and fallbackLines', () {
      const payload = CompanionBubblePayload(
        interactionId: 7,
        personaId: 'cold_ceo_male',
        petId: 'cold_ceo',
        petImagePath: 'assets/pets/cold_ceo/idle.png',
        isCustomPetFile: false,
        text: 'Chào em.',
        triggerReason: 'tap_random',
        explanation: 'Test',
        bubbleBgHex: '#FFFFFF',
        bubbleBorderHex: '#2F2621',
        bubbleTextHex: '#2F2621',
        primaryHex: '#D97B59',
        bubbleBorderWidth: 1.8,
        bubbleFontFamily: 'PatrickHand',
        edgeSide: 'right',
        overlaySize: 1.0,
        overlayOpacity: 0.92,
        personaName: 'Tổng tài Minh Triết',
        petName: 'Tổng tài Minh Triết',
        soundEnabled: true,
        speechRate: 0.43,
        speechPitch: 0.78,
        voiceGender: 'male',
        voiceId: 'vn_duc_tri',
        voiceName: 'Đức Trí',
        strictVoiceLock: true,
        animationStyle: 'cool',
        talkImagePath: 'assets/pets/cold_ceo/talk.png',
        blinkImagePath: 'assets/pets/cold_ceo/blink.png',
        isSpeaking: true,
        topTodos: [
          OverlayTodoItem(id: 1, title: 'Gửi báo cáo', effortTag: 'heavy'),
        ],
        fallbackLines: ['Nhìn anh làm gì?'],
      );
      final decoded = CompanionBubblePayload.fromJson(payload.toJson());
      expect(decoded.personaName, 'Tổng tài Minh Triết');
      expect(decoded.voiceId, 'vn_duc_tri');
      expect(decoded.voiceName, 'Đức Trí');
      expect(decoded.strictVoiceLock, isTrue);
      expect(decoded.animationStyle, 'cool');
      expect(decoded.talkImagePath, 'assets/pets/cold_ceo/talk.png');
      expect(decoded.blinkImagePath, 'assets/pets/cold_ceo/blink.png');
      expect(decoded.isSpeaking, isTrue);
      expect(decoded.topTodos.length, 1);
      expect(decoded.topTodos.first.title, 'Gửi báo cáo');
      expect(decoded.fallbackLines, ['Nhìn anh làm gì?']);

      const snap = LipSyncSnapshot(
        isSpeaking: true,
        envelope: '01230',
        frameMs: 33,
        startedAtEpochMs: 1000,
      );
      expect(snap.visemeAt(1000), 0);
      expect(snap.visemeAt(1033), 1);
      expect(snap.visemeAt(1066), 2);
      expect(snap.visemeAt(1099), 3);
      expect(snap.visemeAt(1132), 0);
      expect(snap.visemeAt(2000), 0);
      expect(LipSyncSnapshot.idle.visemeAt(1050), 0);
    });

    test('filterInstalledLocalViVoices keeps only installed local Vietnamese voices', () {
      final raw = [
        {
          'name': 'vi-vn-x-gft-network',
          'locale': 'vi-VN',
          'network_required': '1',
          'features': '',
        },
        {
          'name': 'vi-vn-x-vic-local',
          'locale': 'vi-VN',
          'network_required': '0',
          'features': 'notInstalled',
        },
        {
          'name': 'vi-vn-x-gft-local',
          'locale': 'vi-VN',
          'network_required': '0',
          'features': 'defaultVoice',
        },
        {
          'name': 'vi-vn-x-vid-local',
          'locale': 'vi-VN',
          'network_required': '0',
          'features': '',
        },
        {
          'name': 'en-us-x-sfg-local',
          'locale': 'en-US',
          'network_required': '0',
          'features': '',
        },
      ];

      final filtered = AudioAgentService.filterInstalledLocalViVoices(raw);
      expect(filtered.length, 2);
      expect(filtered.map((e) => e['name']).toList(), [
        'vi-vn-x-gft-local',
        'vi-vn-x-vid-local',
      ]);

      final male = AudioAgentService.pickInstalledLocalViVoice(
        filtered,
        voiceGender: 'male',
      );
      expect(male?['name'], 'vi-vn-x-vid-local');

      final female = AudioAgentService.pickInstalledLocalViVoice(
        filtered,
        voiceGender: 'female',
      );
      expect(female?['name'], 'vi-vn-x-gft-local');

      expect(
        AudioAgentService.pickInstalledLocalViVoice(
          const [],
          voiceGender: 'female',
        ),
        isNull,
      );
    });

    test('buildTodayTodoSpeech respects persona userPronoun and sync_state type', () {
      final speech = AudioAgentService.buildTodayTodoSpeech(
        const [],
        userPronoun: 'em',
      );
      expect(speech.contains('em có thể tận hưởng buổi sáng nhẹ nhàng'), isTrue);

      final path = CompanionOrchestrator.resolvePetImagePathSync(
        petRow: null,
        expression: 'happy',
      );
      expect(path, 'assets/pets/gentle_female/idle.png');

      const payload = CompanionBubblePayload(
        interactionId: 1,
        personaId: 'gentle_female',
        petId: 'gentle_female',
        petImagePath: 'assets/pets/gentle_female/idle.png',
        isCustomPetFile: false,
        text: '',
        triggerReason: 'idle',
        explanation: '',
        bubbleBgHex: '#FFFFFF',
        bubbleBorderHex: '#2F2621',
        bubbleTextHex: '#2F2621',
        primaryHex: '#D97B59',
        bubbleBorderWidth: 1.8,
        bubbleFontFamily: 'PatrickHand',
        edgeSide: 'right',
        overlaySize: 1.0,
        overlayOpacity: 0.92,
      );
      final syncJson = payload.toJson(messageType: 'sync_state');
      expect(syncJson['type'], 'sync_state');
    });

    test('OfflineAiVoiceService maps persona rates and sanitizes text cleanly', () {
      expect(
        OfflineAiVoiceService.mapPersonaRateToSherpaSpeed(0.43),
        closeTo(0.915, 0.01),
      );
      expect(
        OfflineAiVoiceService.mapPersonaRateToSherpaSpeed(0.51),
        closeTo(1.085, 0.01),
      );
      expect(
        OfflineAiVoiceService.sanitizeTextForTts('Chào em~ ☀️ **nghỉ tay** nhé!'),
        'Chào em nghỉ tay nhé!',
      );
    });
  });
}
