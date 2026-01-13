import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

class StorageService {
  static Future<String> copyImageToAppDir(File imageFile) async {
    final appDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory('${appDir.path}/car_images');
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final ext = imageFile.path.split('.').last;
    final fileName = const Uuid().v4();
    final newPath = '${imagesDir.path}/$fileName.$ext';

    final copied = await imageFile.copy(newPath);
    return copied.path;
  }

  static Future<void> deleteImages(List<String> paths) async {
    for (final p in paths) {
      try {
        final f = File(p);
        if (await f.exists()) await f.delete();
      } catch (_) {
        // ignora
      }
    }
  }
}
