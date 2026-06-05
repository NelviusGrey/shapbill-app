import 'dart:io';

import 'package:path/path.dart' as path;
import 'package:path_provider/path_provider.dart';

Future<String?> prepareHiveStoragePath(List<String> boxNames) async {
  final supportDirectory = await getApplicationSupportDirectory();
  final storageDirectory = Directory(
    path.join(supportDirectory.path, 'storage'),
  );
  await storageDirectory.create(recursive: true);
  await _migrateLegacyBoxes(
    boxNames: boxNames,
    storageDirectory: storageDirectory,
  );
  return storageDirectory.path;
}

Future<void> _migrateLegacyBoxes({
  required List<String> boxNames,
  required Directory storageDirectory,
}) async {
  final legacyDirectory = await getApplicationDocumentsDirectory();
  if (!await legacyDirectory.exists()) {
    return;
  }

  for (final boxName in boxNames) {
    for (final extension in const ['.hive', '.hivec']) {
      final legacyFile =
          File(path.join(legacyDirectory.path, '$boxName$extension'));
      if (!await legacyFile.exists()) {
        continue;
      }

      final migratedFile = File(
        path.join(storageDirectory.path, '$boxName$extension'),
      );
      if (await migratedFile.exists()) {
        continue;
      }

      await legacyFile.copy(migratedFile.path);
    }
  }
}
