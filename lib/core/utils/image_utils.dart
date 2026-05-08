import 'dart:io';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageUtils {
  static Future<String?> saveImage(File imageFile, String folderName) async {
    try {
      final appDir = await getApplicationSupportDirectory();
      final folderDir = Directory('${appDir.path}${Platform.pathSeparator}$folderName');
      
      if (!await folderDir.exists()) {
        await folderDir.create(recursive: true);
      }

      final fileName = '${DateTime.now().millisecondsSinceEpoch}${p.extension(imageFile.path)}';
      final savedImage = await imageFile.copy('${folderDir.path}${Platform.pathSeparator}$fileName');
      
      return savedImage.path;
    } catch (e) {
      print('Error saving image: $e');
      return null;
    }
  }
}
