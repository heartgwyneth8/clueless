import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;

class ImageService {
  static Future<String> saveImagePermanently(String tempPath) async {
    try {
      final File tempFile = File(tempPath);
      if (!tempFile.existsSync()) return tempPath;

      final Directory appDir = await getApplicationDocumentsDirectory();
      final String imagesDirPath = p.join(appDir.path, 'closet_images');
      final Directory imagesDir = Directory(imagesDirPath);

      if (!imagesDir.existsSync()) {
        imagesDir.createSync(recursive: true);
      }

      final String fileName =
          '${DateTime.now().millisecondsSinceEpoch}${p.extension(tempPath)}';
      final String newPath = p.join(imagesDirPath, fileName);

      await tempFile.copy(newPath);
      return newPath;
    } catch (e) {
      return tempPath;
    }
  }
}