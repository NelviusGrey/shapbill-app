import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'core/services/app_seed_service.dart';
import 'core/storage/local_storage_service.dart';
import 'data/repositories/documents_repository.dart';
import 'data/repositories/profile_repository.dart';
import 'data/repositories/settings_repository.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await LocalStorageService.init();

  final seedService = AppSeedService(
    documentsRepository: DocumentsRepository(LocalStorageService.documentsBox),
    profileRepository: ProfileRepository(LocalStorageService.profileBox),
    settingsRepository: SettingsRepository(LocalStorageService.settingsBox),
  );
  await seedService.seedIfNeeded();

  runApp(const ProviderScope(child: ShapBillApp()));
}
