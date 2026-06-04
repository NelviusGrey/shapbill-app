import 'package:hive_flutter/hive_flutter.dart';

import '../models/chat_message.dart';

class ChatRepository {
  const ChatRepository(this._box);

  final Box<dynamic> _box;

  List<ChatMessage> load() {
    return _box.values
        .map((value) => ChatMessage.fromJson(Map<dynamic, dynamic>.from(value as Map)))
        .toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  }

  Future<void> saveAll(List<ChatMessage> messages) async {
    await _box.clear();
    for (final message in messages) {
      await _box.put(message.id, message.toJson());
    }
  }
}
