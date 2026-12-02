import 'package:flutter/foundation.dart';
import 'local_store_adapter.dart';
import 'seed_loader.dart';
import 'sqlite_local_store.dart';
import 'web_local_store.dart';

class GameDatabase {
  final LocalStoreAdapter adapter;

  GameDatabase._(this.adapter);

  factory GameDatabase.createDefault({SeedLoader? seedLoader}) {
    final loader = seedLoader ?? SeedLoader();
    if (kIsWeb) {
      return GameDatabase._(WebLocalStore(seedLoader: loader));
    }
    return GameDatabase._(SqliteLocalStore(seedLoader: loader));
  }

  factory GameDatabase.withAdapter(LocalStoreAdapter adapter) {
    return GameDatabase._(adapter);
  }

  Future<void> init() => adapter.ensureInitialized();
}
