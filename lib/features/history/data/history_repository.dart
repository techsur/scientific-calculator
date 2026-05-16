import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../domain/history_item.dart';

const historyBoxName = 'calculation_history';

abstract interface class HistoryRepository {
  Future<void> add(HistoryItem item);
  Future<List<HistoryItem>> getAll();
  Future<void> delete(String id);
  Future<void> clear();
  Future<void> trimToMostRecent(int maxItems);
}

class InMemoryHistoryRepository implements HistoryRepository {
  final List<HistoryItem> _items = [];

  @override
  Future<void> add(HistoryItem item) async {
    _items.insert(0, item);
  }

  @override
  Future<List<HistoryItem>> getAll() async {
    return List.unmodifiable(_items);
  }

  @override
  Future<void> delete(String id) async {
    _items.removeWhere((item) => item.id == id);
  }

  @override
  Future<void> clear() async {
    _items.clear();
  }

  @override
  Future<void> trimToMostRecent(int maxItems) async {
    if (_items.length <= maxItems) {
      return;
    }
    _items.removeRange(maxItems, _items.length);
  }
}

class HiveHistoryRepository implements HistoryRepository {
  HiveHistoryRepository(this._box);

  final Box<dynamic> _box;

  @override
  Future<void> add(HistoryItem item) async {
    await _box.put(item.id, item.toMap());
  }

  @override
  Future<List<HistoryItem>> getAll() async {
    final items =
        _box.values
            .whereType<Map<dynamic, dynamic>>()
            .map(HistoryItem.fromMap)
            .toList()
          ..sort((a, b) => b.timestamp.compareTo(a.timestamp));
    return items;
  }

  @override
  Future<void> delete(String id) async {
    await _box.delete(id);
  }

  @override
  Future<void> clear() async {
    await _box.clear();
  }

  @override
  Future<void> trimToMostRecent(int maxItems) async {
    final items = await getAll();
    for (final item in items.skip(maxItems)) {
      await _box.delete(item.id);
    }
  }
}

final historyRepositoryProvider = Provider<HistoryRepository>((ref) {
  if (Hive.isBoxOpen(historyBoxName)) {
    return HiveHistoryRepository(Hive.box<dynamic>(historyBoxName));
  }
  return InMemoryHistoryRepository();
});

final historyItemsProvider = FutureProvider.autoDispose<List<HistoryItem>>((
  ref,
) {
  return ref.watch(historyRepositoryProvider).getAll();
});
