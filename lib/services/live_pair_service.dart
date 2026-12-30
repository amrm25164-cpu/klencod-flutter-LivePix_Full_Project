import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';

class LivePairService {
  /// Creates a local paired-file bundle. This is a starter format, not Apple's
  /// proprietary/metadata-complete Live Photo format.
  Future<String> createPair({required File photo, required File motion}) async {
    final docs = await getApplicationDocumentsDirectory();
    final root = Directory('${docs.path}/LivePix');
    await root.create(recursive: true);
    final id = DateTime.now().microsecondsSinceEpoch.toString();
    final bundle = Directory('${root.path}/$id');
    await bundle.create();
    final photoExt = _extension(photo.path, 'jpg');
    final motionExt = _extension(motion.path, 'mp4');
    final imageName = 'still.$photoExt';
    final videoName = 'motion.$motionExt';
    await photo.copy('${bundle.path}/$imageName');
    await motion.copy('${bundle.path}/$videoName');
    final manifest = {
      'format': 'livepix-pair-v1',
      'id': id,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'stillImage': imageName,
      'motionVideo': videoName,
      'appleLivePhotoCompatible': false,
    };
    await File('${bundle.path}/livepix.json').writeAsString(
      const JsonEncoder.withIndent('  ').convert(manifest),
    );
    return bundle.path;
  }

  String _extension(String path, String fallback) {
    final name = path.split(Platform.pathSeparator).last;
    final dot = name.lastIndexOf('.');
    if (dot < 0 || dot == name.length - 1) return fallback;
    return name.substring(dot + 1).toLowerCase();
  }
}
