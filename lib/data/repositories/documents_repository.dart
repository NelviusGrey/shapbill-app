import 'package:hive_flutter/hive_flutter.dart';

import '../models/bill_document.dart';

class DocumentsRepository {
  const DocumentsRepository(this._box);

  final Box<dynamic> _box;

  List<BillDocument> loadAll() {
    return _box.values
        .map((value) => BillDocument.fromJson(Map<dynamic, dynamic>.from(value as Map)))
        .toList()
      ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
  }

  Future<void> upsert(BillDocument document) async {
    await _box.put(document.id, document.toJson());
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
  }
}
