import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

/// Copies a picked image out of the volatile OS cache directory into the app's
/// persistent documents folder so custom Pets & theme backgrounds survive cache clears.
Future<String> persistPickedImage(
  String sourcePath, {
  required String subfolder,
}) async {
  try {
    final src = File(sourcePath);
    if (!await src.exists()) return sourcePath;

    final docsDir = await getApplicationDocumentsDirectory();
    final targetDir = Directory(p.join(docsDir.path, 'redawn_media', subfolder));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final rawExt = p.extension(sourcePath).toLowerCase();
    final safeExt = rawExt.isNotEmpty && rawExt.length <= 6 ? rawExt : '.png';
    final fileName = '${subfolder}_${DateTime.now().millisecondsSinceEpoch}$safeExt';
    final dstPath = p.join(targetDir.path, fileName);
    final copied = await src.copy(dstPath);
    return copied.path;
  } catch (_) {
    return sourcePath;
  }
}

/// Copies a picked user audio file (`.mp3`/`.wav`/`.m4a`/`.ogg`) out of volatile
/// cache into persistent app documents storage for custom Radio BGM.
Future<String> persistPickedAudio(
  String sourcePath, {
  String subfolder = 'radio_bgm',
}) async {
  try {
    final src = File(sourcePath);
    if (!await src.exists()) return sourcePath;

    final docsDir = await getApplicationDocumentsDirectory();
    final targetDir = Directory(p.join(docsDir.path, 'redawn_media', subfolder));
    if (!await targetDir.exists()) {
      await targetDir.create(recursive: true);
    }

    final rawExt = p.extension(sourcePath).toLowerCase();
    final safeExt = rawExt.isNotEmpty && rawExt.length <= 6 ? rawExt : '.mp3';
    final fileName = '${subfolder}_${DateTime.now().millisecondsSinceEpoch}$safeExt';
    final dstPath = p.join(targetDir.path, fileName);
    final copied = await src.copy(dstPath);
    return copied.path;
  } catch (_) {
    return sourcePath;
  }
}
