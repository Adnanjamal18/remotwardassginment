import 'dart:io';
import 'package:media_store_plus/media_store_plus.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class StorageService {
  bool _initialized = false;

  Future<void> _ensureInitialized() async {
    if (_initialized || !Platform.isAndroid) {
      return;
    }
    await MediaStore.ensureInitialized();
    MediaStore.appFolder = 'RemoteWard';
    _initialized = true;
  }

  Future<String> saveMediaToDownloads({
    required String sourceFilePath,
    required String targetFileName,
  }) async {
    final sourceFile = File(sourceFilePath);
    if (!await sourceFile.exists()) {
      throw FileSystemException('Source media file not found', sourceFilePath);
    }

    final tempDir = await getTemporaryDirectory();
    final tempCopy = File(p.join(tempDir.path, targetFileName));
    await sourceFile.copy(tempCopy.path);

    if (Platform.isAndroid) {
      await _ensureInitialized();
      final saveInfo = await MediaStore().saveFile(
        tempFilePath: tempCopy.path,
        dirType: DirType.download,
        dirName: DirName.download,
        relativePath: 'RemoteWard/Media',
      );
      return saveInfo?.uri.toString() ?? 'Downloads/RemoteWard/Media/$targetFileName';
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final destDir = Directory(p.join(docsDir.path, 'RemoteWard', 'Media'));
    if (!await destDir.exists()) {
      await destDir.create(recursive: true);
    }
    final destFile = File(p.join(destDir.path, targetFileName));
    await tempCopy.copy(destFile.path);
    return destFile.path;
  }

  Future<String> saveCsvToDownloads({
    required String csvContent,
    required String fileName,
  }) async {
    final tempDir = await getTemporaryDirectory();
    final tempFile = File(p.join(tempDir.path, fileName));
    await tempFile.writeAsString(csvContent, flush: true);

    if (Platform.isAndroid) {
      await _ensureInitialized();
      final saveInfo = await MediaStore().saveFile(
        tempFilePath: tempFile.path,
        dirType: DirType.download,
        dirName: DirName.download,
        relativePath: 'RemoteWard',
      );
      return saveInfo?.uri.toString() ?? 'Downloads/RemoteWard/$fileName';
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final destDir = Directory(p.join(docsDir.path, 'RemoteWard'));
    if (!await destDir.exists()) {
      await destDir.create(recursive: true);
    }
    final destFile = File(p.join(destDir.path, fileName));
    await tempFile.copy(destFile.path);
    return destFile.path;
  }
}

