import 'dart:async';
import 'dart:io';
import 'dart:isolate';
import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:redawn/core/services/offline_ai_voice_service.dart';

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
  });
}
