import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:redawn/core/data/seed_data.dart';
import 'package:redawn/features/overlay/widgets/pet_character_view.dart';
import 'package:redawn/features/overlay/widgets/pet_motion_director.dart';

/// Reads the `(width, height)` canvas size from an animated WebP `VP8X` chunk.
(int, int)? readWebpCanvasSize(Uint8List bytes) {
  if (bytes.length < 30) return null;
  final riff = String.fromCharCodes(bytes.sublist(0, 4));
  final webp = String.fromCharCodes(bytes.sublist(8, 12));
  if (riff != 'RIFF' || webp != 'WEBP') return null;

  final fourcc = String.fromCharCodes(bytes.sublist(12, 16));
  if (fourcc == 'VP8X' && bytes.length >= 30) {
    final w = 1 + (bytes[24] | (bytes[25] << 8) | (bytes[26] << 16));
    final h = 1 + (bytes[27] | (bytes[28] << 8) | (bytes[29] << 16));
    return (w, h);
  }
  if (fourcc == 'VP8L' && bytes.length >= 25) {
    final b0 = bytes[21];
    final b1 = bytes[22];
    final b2 = bytes[23];
    final b3 = bytes[24];
    final w = 1 + (((b1 & 0x3F) << 8) | b0);
    final h = 1 + (((b3 & 0x0F) << 10) | (b2 << 2) | ((b1 & 0xC0) >> 6));
    return (w, h);
  }
  if (fourcc == 'VP8 ' && bytes.length >= 30) {
    final w = (bytes[26] | (bytes[27] << 8)) & 0x3FFF;
    final h = (bytes[28] | (bytes[29] << 8)) & 0x3FFF;
    return (w, h);
  }
  return null;
}

void main() {
  group('Modular 6-Clip Pet WebP Segments', () {
    test('all 15 pets have 6 valid pixel-locked segments (< 22 MB total) and obsolete loops are removed', () {
      expect(builtinPets.length, 15);
      var totalBytes = 0;
      var verifiedFiles = 0;

      for (final pet in builtinPets) {
        final petDir = 'assets/pets/${pet.id}';
        // Monolithic legacy loops should be replaced by modular segments.
        expect(
          File('$petDir/idle_loop.webp').existsSync(),
          isFalse,
          reason: 'Obsolete $petDir/idle_loop.webp should be deleted',
        );
        expect(
          File('$petDir/talk_loop.webp').existsSync(),
          isFalse,
          reason: 'Obsolete $petDir/talk_loop.webp should be deleted',
        );

        (int, int)? lockedSize;
        for (final kind in PetClipKind.values) {
          final f = File(kind.assetPathFor(petDir));
          expect(f.existsSync(), isTrue, reason: 'Missing ${f.path}');
          final bytes = f.readAsBytesSync();
          expect(
            bytes.length,
            greaterThan(4 * 1024),
            reason: 'Suspiciously tiny WebP segment: ${f.path}',
          );
          final size = readWebpCanvasSize(bytes);
          expect(size, isNotNull, reason: 'Invalid RIFF/WEBP header: ${f.path}');
          if (lockedSize == null) {
            lockedSize = size;
          } else {
            expect(
              size,
              equals(lockedSize),
              reason:
                  'Canvas mismatch for ${f.path}: $size vs locked $lockedSize',
            );
          }
          totalBytes += bytes.length;
          verifiedFiles++;
        }
      }

      expect(verifiedFiles, 90);
      expect(
        totalBytes,
        lessThan(22 * 1024 * 1024),
        reason:
            'Total modular WebP segments exceeded 22 MB budget: ${(totalBytes / (1024 * 1024)).toStringAsFixed(2)} MB',
      );
    });
  });

  group('PetCharacterView 2.5D Three-Kingdoms Rig Widget', () {
    testWidgets('renders cleanly with 3D effect, ambient aura, emotionTag transitions, and speaking lip-sync', (tester) async {
      await tester.pumpWidget(
        const MaterialApp(
          home: Scaffold(
            body: Center(
              child: PetCharacterView(
                imagePath: 'assets/pets/gentle_female/idle.png',
                talkSmallImagePath: 'assets/pets/gentle_female/talk_small.png',
                talkMidImagePath: 'assets/pets/gentle_female/talk_mid.png',
                talkImagePath: 'assets/pets/gentle_female/talk.png',
                blinkImagePath: 'assets/pets/gentle_female/blink.png',
                waveImagePath: 'assets/pets/gentle_female/wave.png',
                winkImagePath: 'assets/pets/gentle_female/wink.png',
                size: 160,
                emotionTag: 'neutral',
                enableThreeKingdoms3dEffect: true,
                showAmbientAura: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 50));

      // Simulate pointer hover tilt across the 2.5D card stage.
      final center = tester.getCenter(find.byType(PetCharacterView));
      final gesture = await tester.createGesture();
      await gesture.addPointer(location: center);
      await gesture.moveTo(center + const Offset(48, -32));
      await tester.pump(const Duration(milliseconds: 120));

      // Transition emotionTag & speaking state with envelope pause.
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: Center(
              child: PetCharacterView(
                imagePath: 'assets/pets/gentle_female/idle.png',
                talkSmallImagePath: 'assets/pets/gentle_female/talk_small.png',
                talkMidImagePath: 'assets/pets/gentle_female/talk_mid.png',
                talkImagePath: 'assets/pets/gentle_female/talk.png',
                blinkImagePath: 'assets/pets/gentle_female/blink.png',
                waveImagePath: 'assets/pets/gentle_female/wave.png',
                winkImagePath: 'assets/pets/gentle_female/wink.png',
                size: 160,
                isSpeaking: true,
                emotionTag: 'comforting',
                lipSyncEnvelope: '12321000000123',
                lipSyncFrameMs: 33,
                lipSyncStartedAtMs: DateTime.now().millisecondsSinceEpoch,
                enableThreeKingdoms3dEffect: true,
                showAmbientAura: true,
              ),
            ),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      await gesture.removePointer();
      expect(tester.takeException(), isNull);
    });
  });
}
