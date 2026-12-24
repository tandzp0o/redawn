import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/features/chat/chat_engine_service.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';
import 'package:redawn/features/radio/radio_audio_registry.dart';
import 'package:redawn/features/radio/radio_catalog.dart';

void main() {
  group('Motivational Mini-Radio Catalog', () {
    test('all 4 built-in cozy stereo BGM .m4a tracks exist on disk', () {
      expect(kBuiltinRadioBgmTracks.length, 4);
      for (final track in kBuiltinRadioBgmTracks) {
        final f = File(track.assetPath);
        expect(
          f.existsSync(),
          isTrue,
          reason: 'Missing BGM asset ${track.assetPath}',
        );
        expect(f.lengthSync(), greaterThan(50 * 1024));
      }
    });

    test('renders personalized 3-4 beat episodes for every persona', () {
      const addr = PersonaAddressing(
        userPronoun: 'cậu',
        companionPronoun: 'mình',
        greetingCall: 'Tấn',
        shortTag: 'mình – cậu',
      );
      final sampleDate = DateTime(2026, 12, 24, 8, 30);
      for (final personaId in const [
        'gentle_female',
        'cheerful_female',
        'attentive_butler',
        'cold_ceo_male',
        'mochi_cat',
      ]) {
        final ep = renderRadioEpisode(
          episodeId: 'morning_peace',
          personaId: personaId,
          addr: addr,
          now: sampleDate,
          pendingCount: 3,
        );
        expect(ep.lines.length, greaterThanOrEqualTo(3));
        expect(ep.dateTag, 'T5 · 24/12');
        expect(ep.fullTranscript.length, greaterThan(120));
        expect(ep.approxSeconds, inInclusiveRange(15, 30));
      }
    });

    test('buildVietnameseDateAnchor highlights Christmas Eve & weekends', () {
      final eve = buildVietnameseDateAnchor(DateTime(2026, 12, 24));
      expect(eve.contains('Giáng Sinh'), isTrue);
      final sat = buildVietnameseDateAnchor(DateTime(2026, 12, 26));
      expect(sat.contains('cuối tuần'), isTrue);
    });
  });

  group('Offline Multi-turn Empathetic Chat Engine', () {
    test('detects Vietnamese emotional intents accurately', () {
      expect(LocalChatEngineService.detectIntent('Hôm nay áp lực deadline quá'), 'stress');
      expect(LocalChatEngineService.detectIntent('Mình thấy buồn và cô đơn'), 'sad');
      expect(LocalChatEngineService.detectIntent('Cạn pin mệt mỏi quá rồi'), 'tired');
      expect(LocalChatEngineService.detectIntent('Khuya rồi mà khó ngủ quá'), 'insomnia');
      expect(LocalChatEngineService.detectIntent('Vừa hoàn thành xong việc lớn!'), 'proud');
      expect(LocalChatEngineService.detectIntent('Bật đài động viên mình đi'), 'radio_request');
    });

    test('generates multi-sentence replies with contextual micro-actions and avoids immediate repeats', () {
      const addr = PersonaAddressing(
        userPronoun: 'bạn',
        companionPronoun: 'mình',
        greetingCall: 'Tấn',
        shortTag: 'mình – bạn',
      );
      final first = LocalChatEngineService.generateReply(
        userText: 'Hôm nay mình áp lực và ngợp công việc quá',
        personaId: 'gentle_female',
        addr: addr,
        pendingCount: 4,
      );
      expect(first.text.length, greaterThan(80));
      expect(first.suggestedActionType, isNotNull);
      expect(first.suggestedActionLabel, isNotNull);

      final second = LocalChatEngineService.generateReply(
        userText: 'Vẫn còn hơi áp lực với đống việc này',
        personaId: 'gentle_female',
        addr: addr,
        pendingCount: 4,
        recentCompanionReplies: [first.text],
      );
      expect(second.text, isNot(equals(first.text)));
      expect(first.triggerReason, 'chat_stress');
    });
  });

  group('v0.9.0 Smooth 24fps WebP Loops & Continuous Radio Broadcasts', () {
    test('all 15 pets have idle_loop.webp and talk_loop.webp on disk', () {
      for (final pet in builtinPets) {
        final idle = File('assets/pets/${pet.id}/idle_loop.webp');
        final talk = File('assets/pets/${pet.id}/talk_loop.webp');
        expect(idle.existsSync(), isTrue, reason: 'Missing ${idle.path}');
        expect(talk.existsSync(), isTrue, reason: 'Missing ${talk.path}');
        expect(idle.lengthSync(), greaterThan(50 * 1024));
        expect(talk.lengthSync(), greaterThan(50 * 1024));
      }
    });

    test('radio_manifest.json covers all 9 Studio voices x 8 continuous episodes with monotonic cues', () {
      final f = File('assets/audio/voices/radio/radio_manifest.json');
      expect(f.existsSync(), isTrue);
      final reg = RadioAudioRegistry();
      reg.loadFromJsonString(f.readAsStringSync());
      expect(reg.availablePersonaIds.length, 9);
      expect(reg.totalEpisodes, 72);
      for (final pid in reg.availablePersonaIds) {
        for (final spec in kRadioEpisodeSpecs) {
          final entry = reg.findEpisode(studioPersonaId: pid, episodeId: spec.id);
          expect(entry, isNotNull, reason: 'Missing radio $pid/${spec.id}');
          expect(File(entry!.asset).existsSync(), isTrue);
          expect(entry.durationMs, greaterThan(15000));
          expect(entry.cues.length, greaterThanOrEqualTo(4));
          var prevEnd = 0;
          for (final cue in entry.cues) {
            expect(cue.endMs, greaterThan(cue.startMs));
            expect(cue.startMs, greaterThanOrEqualTo(prevEnd - 10));
            prevEnd = cue.endMs;
          }
        }
      }
    });
  });
}
