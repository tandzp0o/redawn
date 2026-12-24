import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:isolate';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/core/services/offline_ai_voice_service.dart';
import 'package:redawn/core/services/voice_catalog.dart';
import 'package:redawn/core/services/voice_clip_registry.dart';
import 'package:redawn/features/empathy/empathy_engine_service.dart';

class _ServiceWithUnsendableFields {
  String status = 'idle';
  ReceivePort? port;
  final Map<int, Completer<void>> pending = {};

  void _report(void Function() cb) => cb();

  Future<void> runExtractLikeDownload(String archivePath, String outDir) async {
    port = ReceivePort();
    pending[1] = Completer<void>();
    final archiveFile = File(archivePath);
    final destDir = Directory(outDir);
    try {
      // Mirrors downloadAndInstall(), where an inner closure captures `this`.
      _report(() {
        status = 'downloading';
      });
      await OfflineAiVoiceService.extractArchiveInBackground(
        archiveFile.path,
        destDir.path,
      );
    } finally {
      port?.close();
    }
  }
}

void main() {
  group('OfflineAiVoiceService', () {
    test('extractArchiveInBackground works when called from instance with unsendable fields',
        () async {
      final tmp = await Directory.systemTemp.createTemp('redawn_voice_test_');
      try {
        final tarArchive = Archive();
        final payload = 'xin chao redawn'.codeUnits;
        tarArchive.addFile(
          ArchiveFile('sample_dir/hello.txt', payload.length, payload),
        );
        final tarBytes = TarEncoder().encode(tarArchive);
        final bz2Bytes = BZip2Encoder().encode(tarBytes);

        final archivePath = p.join(tmp.path, 'sample.tar.bz2');
        final outDir = p.join(tmp.path, 'out');
        await Directory(outDir).create(recursive: true);
        await File(archivePath).writeAsBytes(bz2Bytes);

        final holder = _ServiceWithUnsendableFields();
        await holder.runExtractLikeDownload(archivePath, outDir);

        final extracted = File(p.join(outDir, 'sample_dir', 'hello.txt'));
        expect(await extracted.exists(), isTrue);
        expect(await extracted.readAsString(), 'xin chao redawn');
      } finally {
        if (await tmp.exists()) {
          await tmp.delete(recursive: true);
        }
      }
    });

    test('selectPackForPersona maps distinct voices and falls back cleanly', () {
      const allPacks = {'vais1000_int8', 'altotram', 'diemdam', 'tramvang'};
      expect(
        OfflineAiVoiceService.selectPackForPersona('cold_ceo_male', allPacks),
        'tramvang',
      );
      expect(
        OfflineAiVoiceService.selectPackForPersona('attentive_butler', allPacks),
        'diemdam',
      );
      expect(
        OfflineAiVoiceService.selectPackForPersona('gentle_female', allPacks),
        'altotram',
      );
      expect(
        OfflineAiVoiceService.selectPackForPersona('cheerful_female', allPacks),
        'vais1000_int8',
      );
      expect(
        OfflineAiVoiceService.selectPackForPersona('mochi_cat', allPacks),
        'vais1000_int8',
      );
      // Single installed fallback
      expect(
        OfflineAiVoiceService.selectPackForPersona(
          'cold_ceo_male',
          const {'vais1000_int8'},
        ),
        'vais1000_int8',
      );
      expect(
        OfflineAiVoiceService.selectPackForPersona('cold_ceo_male', const {}),
        isNull,
      );
    });

    test('prepareVietnameseProsodyChunks expands loanwords and adds pauses', () {
      final chunks = OfflineAiVoiceService.prepareVietnameseProsodyChunks(
        'Chào em... Mochi nghỉ 5p nhé — đừng tụt mood! ReDawn VIP 100%.',
        personaId: 'cold_ceo_male',
      );
      expect(chunks.length, greaterThanOrEqualTo(3));
      final joined = chunks.map((c) => c.text).join(' ');
      expect(joined.contains('mô chi'), isTrue);
      expect(joined.contains('5 phút'), isTrue);
      expect(joined.contains('mút'), isTrue);
      expect(joined.contains('ri đon'), isTrue);
      expect(joined.contains('vi ai pi'), isTrue);
      expect(joined.contains('phần trăm'), isTrue);
      expect(chunks.first.pauseAfterMs, greaterThan(150));
      expect(chunks.last.pauseAfterMs, 0);
    });
  });

  group('VoiceClipRegistry', () {
    test('normalizes keys and resolves exact studio clips + Mochi SFX cues', () {
      final registry = VoiceClipRegistry();
      registry.loadFromDecodedManifest({
        'clips': [
          {
            'personaId': 'cold_ceo_male',
            'trigger': 'morning_greeting',
            'variant': 'anh_em',
            'voiceName': 'Đức Trí',
            'matchKey': VoiceClipRegistry.normalizeKey(
              'Chào em. Cà phê anh để sẵn trên bàn rồi, xem qua lịch hôm nay rồi bắt đầu đi.',
            ),
            'asset': 'assets/audio/voices/cold_ceo_male/morning_greeting_anh_em_1.m4a',
            'durationMs': 4200,
          },
          {
            'personaId': 'mochi_cat',
            'trigger': 'tap_random',
            'variant': 'mochi_sen',
            'voiceName': 'Mỹ Duyên',
            'matchKey': VoiceClipRegistry.normalizeKey('Rừ rừ... sen uống nước chưa?'),
            'asset': 'assets/audio/voices/mochi_cat/tap_random_mochi_sen_1.m4a',
            'durationMs': 2400,
          },
        ],
      });

      expect(
        registry.findClipAsset(
          personaId: 'cold_ceo_male',
          text: 'Chào em. Cà phê anh để sẵn trên bàn rồi, xem qua lịch hôm nay rồi bắt đầu đi.',
        ),
        'assets/audio/voices/cold_ceo_male/morning_greeting_anh_em_1.m4a',
      );
      expect(
        registry.findClipAsset(
          personaId: 'gentle_female',
          text: 'Chào em. Cà phê anh để sẵn trên bàn rồi, xem qua lịch hôm nay rồi bắt đầu đi.',
        ),
        isNull,
      );
      expect(
        VoiceClipRegistry.catSfxCueForText(
          personaId: 'mochi_cat',
          text: 'Meo~ Chào buổi sáng sen!',
        ),
        'assets/audio/sfx/cat_meow.wav',
      );
      expect(
        VoiceClipRegistry.catSfxCueForText(
          personaId: 'mochi_cat',
          text: 'Rừ rừ... sen uống nước chưa?',
        ),
        'assets/audio/sfx/cat_purr.wav',
      );
      expect(
        VoiceClipRegistry.catSfxCueForText(
          personaId: 'gentle_female',
          text: 'Meo~ Chào cậu!',
        ),
        isNull,
      );
    });

    test('bundled manifest covers all 5 personas and matches seed_data templates', () async {
      final manifestFile = File('assets/audio/voices/manifest.json');
      expect(await manifestFile.exists(), isTrue);
      final decoded =
          jsonDecode(await manifestFile.readAsString()) as Map<String, dynamic>;
      final registry = VoiceClipRegistry();
      registry.loadFromDecodedManifest(decoded);

      expect(registry.clipCount, greaterThanOrEqualTo(90));
      for (final persona in builtinPersonas) {
        final sample = registry.sampleClipForPersona(persona.id);
        expect(sample, isNotNull, reason: 'Missing sample for ${persona.id}');
        expect(await File(sample!.asset).exists(), isTrue);
      }

      // Verify exact lookup matches EmpathyEngineService.interpolateTokens
      final ceoLine = EmpathyEngineService.interpolateTokens(
        builtinPersonas
            .firstWhere((p) => p.id == 'cold_ceo_male')
            .scripts['morning_greeting']![1],
        nickname: 'An',
        userPronoun: 'em',
        companionPronoun: 'anh',
        greetingCall: 'em',
        pendingCount: 2,
        completedCount: 0,
      );
      expect(
        registry.findClipAsset(personaId: 'cold_ceo_male', text: ceoLine),
        isNotNull,
      );

      final butlerCoChu = EmpathyEngineService.interpolateTokens(
        builtinPersonas
            .firstWhere((p) => p.id == 'attentive_butler')
            .scripts['morning_greeting']![1],
        nickname: 'Lan',
        userPronoun: 'Cô chủ',
        companionPronoun: 'tôi',
        greetingCall: 'Cô chủ',
        pendingCount: 0,
        completedCount: 0,
      );
      expect(
        registry.findClipAsset(
          personaId: 'attentive_butler',
          text: butlerCoChu,
        ),
        isNotNull,
      );
    });

    test('all 12 VoxCPM2 preview samples exist on disk', () async {
      expect(kVoxCpmPreviewSamples.length, 12);
      for (final entry in kVoxCpmPreviewSamples) {
        final f = File(entry.asset);
        expect(await f.exists(), isTrue, reason: 'Missing ${entry.asset}');
        expect(await f.length(), greaterThan(10000));
      }
    });

    test('Strict Voice Sync enforces exact ONNX pack and Pet customization persistence', () {
      final maleVoice = voiceProfileById('vn_duc_tri');
      final femaleVoice = voiceProfileById('vn_ngoc_huyen');

      // When strictLock == true, NEVER fall back to a different pack/gender
      expect(
        OfflineAiVoiceService.selectPackForVoice(
          maleVoice,
          const {'vais1000_int8', 'altotram'},
          strictLock: true,
        ),
        isNull,
      );
      expect(
        OfflineAiVoiceService.selectPackForVoice(
          maleVoice,
          const {'tramvang', 'vais1000_int8'},
          strictLock: true,
        ),
        'tramvang',
      );
      // Even when relaxed, still never mixes male voice with female pack
      expect(
        OfflineAiVoiceService.selectPackForVoice(
          maleVoice,
          const {'vais1000_int8'},
          strictLock: false,
        ),
        isNull,
      );
      expect(
        OfflineAiVoiceService.selectPackForVoice(
          femaleVoice,
          const {'vais1000_int8'},
          strictLock: false,
        ),
        'vais1000_int8',
      );

      final map = {
        'gentle_female': const PetCustomization(
          petId: 'gentle_female',
          voiceId: 'vn_truc_ly',
          personaId: 'gentle_female',
          animationStyle: 'bouncy',
          customDisplayName: 'Linh Bé',
          strictVoiceLock: true,
        ),
      };
      final roundTrip = PetCustomization.decodeMap(
        PetCustomization.encodeMap(map),
      );
      expect(
        resolveEffectiveVoice(
          petId: 'gentle_female',
          personaId: 'gentle_female',
          customizations: roundTrip,
        ).id,
        'vn_truc_ly',
      );
      expect(roundTrip['gentle_female']?.customDisplayName, 'Linh Bé');
      expect(roundTrip['gentle_female']?.strictVoiceLock, isTrue);
    });

    test('all 15 built-in pets have full Google Flow Veo 3.1 Lite expressions and lip_sync.json covers all 108 clips', () async {
      expect(builtinPets.length, 15);
      const requiredKeys = [
        'idle',
        'talk_small',
        'talk_mid',
        'talk',
        'blink',
        'wave',
        'wink',
        'avatar',
      ];
      for (final pet in builtinPets) {
        for (final key in requiredKeys) {
          final path = pet.sprites[key];
          expect(path, isNotNull, reason: 'Missing $key sprite for ${pet.id}');
          expect(
            await File(path!).exists(),
            isTrue,
            reason: 'Missing asset file $path for ${pet.id}',
          );
        }
      }

      final lipFile = File('assets/audio/voices/lip_sync.json');
      expect(await lipFile.exists(), isTrue);
      final lipDecoded =
          jsonDecode(await lipFile.readAsString()) as Map<String, dynamic>;
      final registry = VoiceClipRegistry();
      registry.loadLipSyncFromDecoded(lipDecoded);
      expect(registry.lipSyncFrameMs, 33);
      expect(registry.lipSyncCount, greaterThanOrEqualTo(1200));

      // Verify 100% coverage across every .m4a file under assets/audio/voices/
      final allM4a = Directory('assets/audio/voices')
          .listSync(recursive: true)
          .whereType<File>()
          .where((f) => f.path.toLowerCase().endsWith('.m4a'))
          .toList();
      final missing = <String>[];
      for (final f in allM4a) {
        final norm = f.path.replaceAll('\\', '/');
        if (registry.envelopeForAsset(norm).isEmpty) {
          missing.add(norm);
        }
      }
      expect(
        missing,
        isEmpty,
        reason: 'Missing lip_sync.json envelopes for: ${missing.take(5).toList()}',
      );
      final env = registry.envelopeForAsset(
        'assets/audio/voices/gentle_female/morning_greeting_default_0.m4a',
      );
      expect(env.length, greaterThan(40));
      expect(RegExp(r'^[0-3]+$').hasMatch(env), isTrue);
    });

    test('all 9 builtinPersonas have rich expanded everyday scripts', () {
      expect(builtinPersonas.length, 9);
      for (final p in builtinPersonas) {
        expect(
          p.scripts['tap_random']?.length ?? 0,
          greaterThanOrEqualTo(6),
          reason: '${p.id} needs >= 6 tap_random lines',
        );
        expect(
          p.scripts['morning_greeting']?.length ?? 0,
          greaterThanOrEqualTo(4),
          reason: '${p.id} needs >= 4 morning_greeting lines',
        );
        expect(
          p.scripts['closing']?.length ?? 0,
          greaterThanOrEqualTo(3),
          reason: '${p.id} needs >= 3 closing lines',
        );
      }
    });

    test('OfflineAiVoiceService supports Desktop Windows downloads and all 4 new Studio voices exist', () {
      expect(OfflineAiVoiceService().isSupported, isTrue);
      for (final vid in const ['vn_hai_dang', 'vn_quang_son', 'vn_ngoc_tran', 'vn_thuc_doan']) {
        final vp = voiceProfileById(vid);
        expect(vp.id, vid);
        expect(vp.supportsFullOfflineClips, isTrue);
        expect(vp.studioPersonaId, isNotNull);
      }
      expect(defaultVoiceIdForPet('cozy_senior'), 'vn_hai_dang');
      expect(defaultVoiceIdForPet('sunny_junior'), 'vn_quang_son');
      expect(defaultVoiceIdForPet('book_girl'), 'vn_ngoc_tran');
      expect(defaultVoiceIdForPet('tea_maid'), 'vn_thuc_doan');
    });

    test('findClipForVoice locks strictly to one Studio speaker and respects variant', () async {
      final manifestFile = File('assets/audio/voices/manifest.json');
      final decoded =
          jsonDecode(await manifestFile.readAsString()) as Map<String, dynamic>;
      final registry = VoiceClipRegistry();
      registry.loadFromDecodedManifest(decoded);

      final butler = voiceProfileById('vn_thien_minh');
      final femaleVariant = VoiceClipRegistry.preferredVariantFor(
        studioPersonaId: butler.studioPersonaId,
        userGender: 'female',
      );
      expect(femaleVariant, 'co_chu');

      // Dynamic unmatched text (e.g. custom user name) MUST still stay inside attentive_butler!
      final asset = registry.findClipForVoice(
        butler,
        text: 'Chào Cô chủ Lan, hôm nay có 5 việc rất đặc biệt!',
        triggerReason: 'morning_greeting',
        preferredVariant: femaleVariant,
      );
      expect(asset, isNotNull);
      expect(asset!.contains('attentive_butler/'), isTrue);
      expect(asset.contains('co_chu'), isTrue);

      // Morning Briefing dynamic To-do line with allowTriggerFallback: false returns null
      // so Studio voices never play a wrong line or switch speaker mid-briefing.
      final todoSkip = registry.findClipForVoice(
        butler,
        text: 'Hôm nay là Thứ Năm, các việc gồm: họp team, gửi báo cáo.',
        triggerReason: 'morning_briefing_todo',
        preferredVariant: femaleVariant,
        allowTriggerFallback: false,
      );
      expect(todoSkip, isNull);

      // Pure ONNX voice never returns a Studio clip asset.
      final pureOnnx = voiceProfileById('onnx_diemdam');
      expect(
        registry.findClipForVoice(
          pureOnnx,
          text: 'Chào buổi sáng',
          triggerReason: 'morning_greeting',
        ),
        isNull,
      );
    });
  });
}
