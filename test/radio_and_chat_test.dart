import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/core/services/voice_clip_registry.dart';
import 'package:redawn/features/chat/chat_engine_service.dart';
import 'package:redawn/features/empathy/persona_addressing.dart';
import 'package:redawn/features/radio/radio_audio_registry.dart';
import 'package:redawn/features/radio/radio_catalog.dart';

void main() {
  group('Motivational Mini-Radio Catalog (16 Episodes)', () {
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

    test('renders personalized episodes for all 9 personas across 16 episodes', () {
      expect(kRadioEpisodeSpecs.length, 16);
      const addr = PersonaAddressing(
        userPronoun: 'cậu',
        companionPronoun: 'mình',
        greetingCall: 'Tấn',
        shortTag: 'mình – cậu',
      );
      final sampleDate = DateTime(2026, 12, 24, 8, 30);
      for (final persona in builtinPersonas) {
        final ep = renderRadioEpisode(
          episodeId: 'morning_peace',
          personaId: persona.id,
          addr: addr,
          now: sampleDate,
          pendingCount: 3,
        );
        expect(ep.lines.length, greaterThanOrEqualTo(3));
        expect(ep.dateTag, 'T5 · 24/12');
        expect(ep.fullTranscript.length, greaterThan(100));
        expect(ep.approxSeconds, inInclusiveRange(15, 30));
      }
      expect(adjacentRadioEpisodeId('morning_peace', step: 1), 'midday_breathe');
      expect(
        adjacentRadioEpisodeId('morning_peace', step: -1),
        'midnight_overthink',
      );
    });

    test('buildVietnameseDateAnchor highlights Christmas Eve & weekends', () {
      final eve = buildVietnameseDateAnchor(DateTime(2026, 12, 24));
      expect(eve.contains('Giáng Sinh'), isTrue);
      final sat = buildVietnameseDateAnchor(DateTime(2026, 12, 26));
      expect(sat.contains('cuối tuần'), isTrue);
    });
  });

  group('Offline 19-Intent Multi-Turn Chat Engine (100% Audio Synced)', () {
    test('detects all 19 Vietnamese emotional & conversational intents accurately', () {
      expect(LocalChatEngineService.allIntents.length, 19);
      expect(LocalChatEngineService.detectIntent('Hôm nay áp lực deadline quá'), 'stress');
      expect(LocalChatEngineService.detectIntent('Mình kiệt sức và trống rỗng muốn bỏ cuộc'), 'burnout');
      expect(LocalChatEngineService.detectIntent('Mình thấy buồn và cô đơn'), 'sad');
      expect(LocalChatEngineService.detectIntent('Thấy lẻ loi chẳng có ai hiểu cả'), 'loneliness');
      expect(LocalChatEngineService.detectIntent('Mình thấy tự ti và kém cỏi quá'), 'self_doubt');
      expect(LocalChatEngineService.detectIntent('Đầu óc cứ suy nghĩ quá nhiều quẩn quanh'), 'overthinking');
      expect(LocalChatEngineService.detectIntent('Chuyện tình cảm với người yêu làm tổn thương'), 'relationship');
      expect(LocalChatEngineService.detectIntent('Hoang mang tương lai sợ thất bại quá'), 'anxiety_future');
      expect(LocalChatEngineService.detectIntent('Cạn pin mệt mỏi quá rồi'), 'tired');
      expect(LocalChatEngineService.detectIntent('Cứ trì hoãn lười chưa muốn làm'), 'procrastinate');
      expect(LocalChatEngineService.detectIntent('Nhắc mình nghiêm khắc để kỷ luật hơn'), 'need_discipline');
      expect(LocalChatEngineService.detectIntent('Khuya rồi mà khó ngủ quá'), 'insomnia');
      expect(LocalChatEngineService.detectIntent('Vừa hoàn thành xong việc lớn!'), 'proud');
      expect(LocalChatEngineService.detectIntent('Hôm nay gặp niềm vui nhỏ trời đẹp quá'), 'small_joy');
      expect(LocalChatEngineService.detectIntent('Chào buổi sáng bắt đầu ngày mới nhé'), 'morning_checkin');
      expect(LocalChatEngineService.detectIntent('Cuối ngày rồi cùng tổng kết nhìn lại nhé'), 'night_reflection');
      expect(LocalChatEngineService.detectIntent('Cảm ơn cậu nhiều lắm thấy ấm lòng'), 'gratitude');
      expect(LocalChatEngineService.detectIntent('Bật đài động viên mình đi'), 'radio_request');
      // Continuation inherits previous intent
      expect(
        LocalChatEngineService.detectIntent('ừ đúng rồi', previousIntent: 'burnout'),
        'burnout',
      );
    });

    test('chat_catalog.json covers 570 entries matching disk .m4a and manifest.json 100%', () {
      final catFile = File('assets/audio/voices/chat_catalog.json');
      expect(catFile.existsSync(), isTrue);
      final rawCat = catFile.readAsStringSync();
      final decodedCat = jsonDecode(rawCat) as Map<String, dynamic>;
      final entries = decodedCat['entries'] as List<dynamic>;
      expect(entries.length, 570);

      LocalChatEngineService.loadCatalogFromJsonString(rawCat);
      expect(LocalChatEngineService.catalogEntryCount, 570);

      final manifestDecoded = jsonDecode(
        File('assets/audio/voices/manifest.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      final registry = VoiceClipRegistry()..loadFromDecodedManifest(manifestDecoded);

      for (final raw in entries) {
        final e = raw as Map<String, dynamic>;
        final asset = e['asset'] as String;
        final text = e['text'] as String;
        final pid = e['personaId'] as String;
        final f = File(asset);
        expect(f.existsSync(), isTrue, reason: 'Missing chat audio $asset');
        expect(f.lengthSync(), greaterThan(2048));
        final resolved = registry.findClipAsset(personaId: pid, text: text);
        final allowedSibling = asset.contains('_cau_chu_')
            ? asset.replaceFirst('_cau_chu_', '_co_chu_')
            : asset.replaceFirst('_co_chu_', '_cau_chu_');
        expect(
          resolved == asset || (pid == 'attentive_butler' && resolved == allowedSibling),
          isTrue,
          reason: 'manifest.json text mismatch for $pid -> expected $asset, got $resolved',
        );
      }
    });

    test('generates 3 progressive non-repeating synced multi-turn replies', () {
      const addr = PersonaAddressing(
        userPronoun: 'cậu',
        companionPronoun: 'mình',
        greetingCall: 'Tấn',
        shortTag: 'mình – cậu',
      );
      final t0 = LocalChatEngineService.generateReply(
        userText: 'Hôm nay mình áp lực và ngợp công việc quá',
        personaId: 'gentle_female',
        studioPersonaId: 'gentle_female',
        preferredVariant: 'default',
        addr: addr,
        pendingCount: 4,
      );
      final t1 = LocalChatEngineService.generateReply(
        userText: 'ừ đúng vậy',
        personaId: 'gentle_female',
        studioPersonaId: 'gentle_female',
        preferredVariant: 'default',
        addr: addr,
        pendingCount: 4,
        previousIntent: t0.moodTag,
        recentCompanionReplies: [t0.text],
      );
      final t2 = LocalChatEngineService.generateReply(
        userText: 'vẫn thế lắm',
        personaId: 'gentle_female',
        studioPersonaId: 'gentle_female',
        preferredVariant: 'default',
        addr: addr,
        pendingCount: 4,
        previousIntent: t1.moodTag,
        recentCompanionReplies: [t1.text, t0.text],
      );
      expect(t0.text.length, greaterThan(60));
      expect(t0.audioAssetPath, isNotNull);
      expect(t1.audioAssetPath, isNotNull);
      expect(t2.audioAssetPath, isNotNull);
      expect({t0.text, t1.text, t2.text}.length, 3);
      expect({t0.audioAssetPath, t1.audioAssetPath, t2.audioAssetPath}.length, 3);
      expect(t0.triggerReason, 'chat_stress');
    });
  });

  group('v0.9.5 Modular 6-Clip Segments & 144 Continuous Radio Broadcasts', () {
    test('all 15 pets have 6 modular segment WebPs on disk', () {
      const names = [
        'seg_idle_breath.webp',
        'seg_blink.webp',
        'seg_smile.webp',
        'seg_head_tilt.webp',
        'seg_hand_action.webp',
        'seg_talk_loop.webp',
      ];
      for (final pet in builtinPets) {
        for (final name in names) {
          final f = File('assets/pets/${pet.id}/segments/$name');
          expect(f.existsSync(), isTrue, reason: 'Missing ${f.path}');
          expect(f.lengthSync(), greaterThan(4 * 1024));
        }
      }
    });

    test('radio_manifest.json covers all 9 Studio voices x 16 episodes (144 broadcasts) with monotonic cues', () {
      final f = File('assets/audio/voices/radio/radio_manifest.json');
      expect(f.existsSync(), isTrue);
      final reg = RadioAudioRegistry();
      reg.loadFromJsonString(f.readAsStringSync());
      expect(reg.availablePersonaIds.length, 9);
      expect(reg.totalEpisodes, 144);
      for (final pid in reg.availablePersonaIds) {
        for (final spec in kRadioEpisodeSpecs) {
          final entry = reg.findEpisode(studioPersonaId: pid, episodeId: spec.id);
          expect(entry, isNotNull, reason: 'Missing radio $pid/${spec.id}');
          expect(File(entry!.asset).existsSync(), isTrue);
          expect(entry.durationMs, greaterThanOrEqualTo(16000));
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
