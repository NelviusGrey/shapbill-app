import 'package:hive_flutter/hive_flutter.dart';

import 'hive_boxes.dart';
import 'local_storage_path.dart';

class LocalStorageService {
  const LocalStorageService._();

  static Future<void> init() async {
    final storagePath = await prepareHiveStoragePath(HiveBoxes.all);
    if (storagePath == null) {
      await Hive.initFlutter('ShapBill');
    } else {
      Hive.init(storagePath);
    }

    await Future.wait([
      Hive.openBox<dynamic>(HiveBoxes.documents),
      Hive.openBox<dynamic>(HiveBoxes.profile),
      Hive.openBox<dynamic>(HiveBoxes.settings),
      Hive.openBox<dynamic>(HiveBoxes.aiChat),
      Hive.openBox<dynamic>(HiveBoxes.supportChat),
    ]);
  }

  static Box<dynamic> get documentsBox =>
      Hive.box<dynamic>(HiveBoxes.documents);
  static Box<dynamic> get profileBox => Hive.box<dynamic>(HiveBoxes.profile);
  static Box<dynamic> get settingsBox => Hive.box<dynamic>(HiveBoxes.settings);
  static Box<dynamic> get aiChatBox => Hive.box<dynamic>(HiveBoxes.aiChat);
  static Box<dynamic> get supportChatBox =>
      Hive.box<dynamic>(HiveBoxes.supportChat);
}
