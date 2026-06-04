import 'package:hive_flutter/hive_flutter.dart';

import '../models/user_profile.dart';

class ProfileRepository {
  const ProfileRepository(this._box);

  final Box<dynamic> _box;

  static const _profileKey = 'active_profile';

  UserProfile load() {
    final raw = _box.get(_profileKey);
    if (raw is Map) {
      return UserProfile.fromJson(Map<dynamic, dynamic>.from(raw));
    }
    return const UserProfile();
  }

  Future<void> save(UserProfile profile) async {
    await _box.put(_profileKey, profile.toJson());
  }
}
